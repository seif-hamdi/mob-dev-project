import 'package:dio/dio.dart';

import 'analysis_service.dart';
import 'models.dart';
import 'repository.dart';

/// Talks to Seif's FastAPI backend (branch seif-backend, see its README):
///   1. POST /meetings with the file (field "file")  -> a job id
///   2. GET  /meetings/{id} every second -> status, stage, then the result
///   3. write each update into the repository, so the UI just watches it
/// That backend has no DELETE route: jobs live in its memory only.
class ServerAnalysisService implements AnalysisService {
  ServerAnalysisService(this._repo, this._dio, {this.pollEvery = const Duration(seconds: 1)});
  final MeetingRepository _repo;
  final Dio _dio;
  final Duration pollEvery;

  /// Builds a [Dio] client for a server address such as `http://192.168.1.20:8000`.
  static Dio client(String baseUrl) => Dio(BaseOptions(
        baseUrl: baseUrl.replaceAll(RegExp(r'/+$'), ''),
        connectTimeout: const Duration(seconds: 10),
        sendTimeout: const Duration(minutes: 5), // big audio files
        receiveTimeout: const Duration(seconds: 30),
      ));

  @override
  Future<void> run(String meetingId, ImportRequest req) async {
    try {
      final readFileBytes = req.readFileBytes;
      final form = FormData.fromMap({
        // Audio and .txt transcripts both go in the same field; the server
        // tells them apart by the file extension.
        if (req.text != null)
          'transcript': req.text
        else if (readFileBytes != null)
          'file': MultipartFile.fromBytes(await readFileBytes(), filename: req.fileName)
        else
          'file': await MultipartFile.fromFile(req.path, filename: req.fileName),
        if (req.targetLanguage != null) 'target_language': req.targetLanguage,
      });
      final created = await _dio.post<Map<String, dynamic>>('/meetings', data: form);
      final jobId = created.data!['id'] as String;

      while (true) {
        await Future<void>.delayed(pollEvery);
        final current = await _repo.watch(meetingId).first;
        if (current == null) {
          // The person deleted the meeting while it was processing.
          return;
        }
        final res = await _dio.get<Map<String, dynamic>>('/meetings/$jobId');
        final job = res.data!;
        final status = job['status'] as String;
        final stage = job['stage'] as String?;

        if (status == 'failed') {
          await _repo.save(current.copyWith(
            status: MeetingStatus.failed,
            error: friendlyError(job['error_code'] as String?, job['error'] as String?),
          ));
          return;
        }
        if (status == 'done') {
          await _repo.save(applyResult(current, job['result'] as Map<String, dynamic>, useServerTitle: req.autoTitle));
          return;
        }
        await _repo.save(current.copyWith(
          progress: ((job['progress'] as num?)?.toDouble() ?? _progressFor(stage)).clamp(0.02, 1.0),
          step: _stepFor(stage),
        ));
      }
    } on DioException catch (e) {
      await _fail(meetingId, _describe(e));
    } catch (e) {
      await _fail(meetingId, 'Unexpected problem: $e');
    }
  }

  Future<void> _fail(String id, String message) async {
    final m = await _repo.watch(id).first;
    if (m != null) await _repo.save(m.copyWith(status: MeetingStatus.failed, error: message));
  }

  /// The server only reports a stage name, so the bar moves in steps.
  static double _progressFor(String? stage) => switch (stage) {
        'converting' => 0.10,
        'transcribing' => 0.35,
        'analyzing' => 0.75,
        'translating' => 0.90,
        _ => 0.05, // queued, or not started
      };

  static String _stepFor(String? stage) => switch (stage) {
        'transcribing' => 'Transcription',
        'analyzing' => 'Decisions and tasks',
        'translating' => 'Summary',
        _ => 'Upload',
      };

  String _describe(DioException e) {
    final data = e.response?.data;
    if (data is Map && data['detail'] != null) return data['detail'].toString();
    return switch (e.type) {
      DioExceptionType.connectionError ||
      DioExceptionType.connectionTimeout =>
        'Cannot reach the server at ${_dio.options.baseUrl}. Is it running, and are you on the same Wi-Fi?',
      _ => 'The server answered with an error (${e.response?.statusCode ?? e.type.name}).',
    };
  }
}

/// Server error codes -> sentences a person can act on.
String friendlyError(String? code, String? message) => switch (code) {
      'invalid_audio' when message == 'ffmpeg is not installed on the server' =>
        'The server cannot find ffmpeg. Check its installation and restart the backend.',
      'invalid_audio' when message == 'audio conversion timed out' =>
        'Audio conversion timed out. Try a shorter recording.',
      'invalid_audio' => 'This audio file could not be read.',
      'empty_transcript' => 'Nothing was said in this file.',
      'invalid_llm_output' => 'The AI gave an unreadable answer. Try again.',
      'provider_error' => message != null && message.contains('429')
          ? 'The free plan limit was reached. Wait a few minutes and try again.'
          : 'The AI service refused the request: ${message ?? 'unknown error'}. Check the key in the server .env file.',
      _ => message ?? 'The analysis failed.',
    };

/// Cuts a plain transcript string into readable lines, for an older server
/// that sends no `segments`. Every line starts at 0, so the app shows no clock.
List<Segment> splitTranscript(String text) {
  final blocks = text.split('\n').map((b) => b.trim()).where((b) => b.isNotEmpty);
  final out = <String>[];
  for (final b in blocks) {
    if (b.length <= 280) {
      out.add(b);
      continue;
    }
    // One long block (Whisper joins everything): group sentences by three.
    final sentences = b.split(RegExp(r'(?<=[.!?\u061F])\s+'));
    for (var i = 0; i < sentences.length; i += 3) {
      out.add(sentences.skip(i).take(3).join(' '));
    }
  }
  return [for (final line in out) Segment(0, line)];
}

/// Pure function: server `result` JSON merged into a [Meeting]. Kept separate
/// from the network code so it can be unit-tested with a fixed JSON.
///
/// Reads the backend described in its README: `segments` with times,
/// `decision_details` and `tasks` with `start`, plus the older plain
/// `decisions` / `transcript` when the newer fields are missing.
Meeting applyResult(Meeting m, Map<String, dynamic> result, {bool useServerTitle = false}) {
  double? d(Object? v) => (v as num?)?.toDouble();
  String? clean(Object? v) {
    final s = (v as String?)?.trim();
    return s == null || s.isEmpty || s.toLowerCase() == 'null' ? null : s;
  }

  final segs = (result['segments'] as List? ?? const []).cast<Map<String, dynamic>>();
  final timed = segs.any((s) => s['start'] != null);
  final duration = d(result['duration']) ?? (segs.isEmpty ? 0.0 : (d(segs.last['end']) ?? d(segs.last['start']) ?? 0));
  final details = (result['decision_details'] as List? ?? const []).cast<Map<String, dynamic>>();

  final serverTitle = clean(result['title']);
  return m.copyWith(
    title: useServerTitle ? serverTitle : null,
    participants: [
      for (final p in (result['participants'] as List? ?? const [])) if (clean(p) != null) clean(p)!,
    ],
    status: MeetingStatus.done,
    progress: 1,
    step: '',
    durationSec: timed ? duration.round() : 0,
    summary: result['summary'] as String? ?? '',
    minutes: result['minutes_markdown'] as String?,
    language: result['language'] as String?,
    decisions: details.isNotEmpty
        ? [for (final x in details) Decision((x['text'] as String).trim(), start: d(x['start']), quote: clean(x['quote']))]
        : [for (final x in (result['decisions'] as List? ?? const [])) Decision((x as String).trim())],
    tasks: [
      for (final x in (result['tasks'] as List? ?? const []).cast<Map<String, dynamic>>())
        TaskItem(
          text: (x['description'] as String).trim(),
          owner: clean(x['owner']),
          due: clean(x['due']),
          start: d(x['start']),
        ),
    ],
    transcript: segs.isNotEmpty
        ? [for (final s in segs) Segment(d(s['start']) ?? 0, s['text'] as String)]
        : splitTranscript(result['transcript'] as String? ?? ''),
  );
}
