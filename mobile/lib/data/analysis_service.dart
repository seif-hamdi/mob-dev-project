import 'dart:async';
import 'dart:typed_data';

import 'models.dart';
import 'repository.dart';

enum ImportKind { audio, transcript }

/// What the person picked in the import sheet.
class ImportRequest {
  const ImportRequest({
    required this.kind,
    required this.path,
    required this.fileName,
    required this.name,
    required this.cassette,
    this.sizeBytes,
    this.readFileBytes,
    this.targetLanguage,
    this.text,
    this.autoTitle = false,
  });
  final ImportKind kind;
  final String path;
  final String fileName;
  final String name;
  final Cassette cassette;
  final int? sizeBytes;

  /// Reads a browser-selected file, which has no native path. Can be called
  /// again when retrying the upload.
  final Future<Uint8List> Function()? readFileBytes;

  /// Language code the results should be translated into (ar, en, fr, es, de, it).
  /// Null keeps the language that was spoken.
  final String? targetLanguage;

  /// Text typed or pasted in the app (transcript imports only). When set,
  /// there is no file: [path] is empty and the text itself is sent.
  final String? text;

  /// True when the person kept the suggested name: the server's title (made
  /// from what was said) then replaces it.
  final bool autoTitle;
}

/// Turns a file into a finished [Meeting]. It writes progress into the
/// repository as it goes, so the list and the processing screen just watch.
abstract class AnalysisService {
  Future<void> run(String meetingId, ImportRequest request);
}

/// Pretends to work for ~6 seconds, then fills in a believable result.
/// Used until the real server is connected, and in tests.
class FakeAnalysisService implements AnalysisService {
  FakeAnalysisService(this._repo, {this.tick = const Duration(milliseconds: 90)});
  final MeetingRepository _repo;
  final Duration tick;

  @override
  Future<void> run(String meetingId, ImportRequest request) async {
    var p = 0.02;
    while (p < 1) {
      await Future<void>.delayed(tick);
      p = (p + 0.016).clamp(0, 1);
      final m = await _repo.watch(meetingId).first;
      if (m == null) return; // deleted while processing
      await _repo.save(m.copyWith(
        progress: p,
        step: p < .45 ? 'Transcription' : p < .85 ? 'Decisions and tasks' : 'Summary',
      ));
    }
    final m = await _repo.watch(meetingId).first;
    if (m == null) return;
    await _repo.save(m.copyWith(
      status: MeetingStatus.done,
      progress: 1,
      durationSec: 1112,
      summary:
          'The next sprint covers the payment fixes and the new onboarding. Everything else waits until the beta is out.',
      decisions: const [Decision('The sprint covers payment fixes and onboarding only', start: 96)],
      tasks: const [TaskItem(text: 'Write the sprint goals on the board', owner: 'Amira', due: 'Tomorrow', start: 110)],
      transcript: const [
        Segment(80, 'What do we really need before the beta?'),
        Segment(96, 'Payments and onboarding. Everything else can wait.'),
        Segment(110, 'Agreed. Amira, can you put the goals on the board tomorrow?'),
      ],
    ));
  }
}
