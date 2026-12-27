import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data/analysis_service.dart';
import 'data/models.dart';
import 'data/recording_file.dart' if (dart.library.js_interop) 'data/recording_file_web.dart';
import 'data/repository.dart';
import 'data/sample_data.dart';
import 'data/server_analysis_service.dart';

/// The one place the app gets its storage from. `main.dart` overrides this
/// with the real database; tests override it with an in-memory one.
final repositoryProvider = Provider<MeetingRepository>(
  (ref) => throw UnimplementedError('override repositoryProvider in main()'),
);

/// Small key/value storage (like Android's SharedPreferences). Opened once in
/// `main()` and passed in, so reading a setting is instant afterwards.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('override sharedPreferencesProvider in main()'),
);

/// Address of the FastAPI server, e.g. `http://192.168.1.20:8000`.
/// Empty means demo mode: a fake analysis, no network.
class ServerUrl extends Notifier<String> {
  static const _key = 'server_url';
  @override
  String build() => ref.watch(sharedPreferencesProvider).getString(_key) ?? '';

  Future<void> set(String url) async {
    final clean = url.trim();
    state = clean;
    await ref.read(sharedPreferencesProvider).setString(_key, clean);
  }
}

final serverUrlProvider = NotifierProvider<ServerUrl, String>(ServerUrl.new);

/// Languages the server can translate results into (same codes as its
/// `/languages` route). The empty code means "keep the spoken language".
const targetLanguages = <(String, String)>[
  ('', 'Same as spoken'),
  ('en', 'English'),
  ('fr', 'Français'),
  ('ar', 'العربية'),
  ('es', 'Español'),
  ('de', 'Deutsch'),
  ('it', 'Italiano'),
];

/// Language chosen for the results of the next import, saved on the phone.
class TargetLanguage extends Notifier<String> {
  static const _key = 'target_language';
  @override
  String build() => ref.watch(sharedPreferencesProvider).getString(_key) ?? '';

  Future<void> set(String code) async {
    state = code;
    await ref.read(sharedPreferencesProvider).setString(_key, code);
  }
}

final targetLanguageProvider = NotifierProvider<TargetLanguage, String>(TargetLanguage.new);

/// Real server when an address is set, otherwise the demo fake.
final analysisServiceProvider = Provider<AnalysisService>((ref) {
  final repo = ref.watch(repositoryProvider);
  final url = ref.watch(serverUrlProvider);
  return url.isEmpty
      ? FakeAnalysisService(repo)
      : ServerAnalysisService(repo, ServerAnalysisService.client(url));
});

/// All meetings, newest first, kept live: any change in the database
/// re-emits and every widget watching it rebuilds.
final meetingsProvider = StreamProvider<List<Meeting>>(
  (ref) => ref.watch(repositoryProvider).watchAll(),
);

final meetingProvider = StreamProvider.family<Meeting?, String>(
  (ref, id) => ref.watch(repositoryProvider).watch(id),
);

/// "Everyone" or one person's name, on the Tasks screen.
class TaskFilter extends Notifier<String?> {
  @override
  String? build() => null;
  void pick(String? who) => state = who;
}

final taskFilterProvider = NotifierProvider<TaskFilter, String?>(TaskFilter.new);

/// Actions that change meetings. Screens call these instead of touching the
/// repository, so the rules live in one place.
class MeetingActions {
  MeetingActions(this._ref);
  final Ref _ref;

  MeetingRepository get _repo => _ref.read(repositoryProvider);

  Future<void> toggleTask(String meetingId, int index) async {
    final m = await _repo.watch(meetingId).first;
    if (m == null) return;
    final tasks = [...m.tasks];
    tasks[index] = tasks[index].copyWith(done: !tasks[index].done);
    await _repo.save(m.copyWith(tasks: tasks));
  }

  /// Creates the meeting in "processing" state, starts the analysis in the
  /// background and returns the new id straight away.
  Future<String> startImport(ImportRequest req) async {
    final id = DateTime.now().microsecondsSinceEpoch.toString();
    await _repo.save(Meeting(
      id: id,
      title: req.name,
      date: DateTime.now(),
      durationSec: 0,
      cassette: req.cassette,
      status: MeetingStatus.processing,
      progress: 0.02,
      step: 'Upload',
      audioPath: req.kind == ImportKind.audio && req.path.isNotEmpty ? req.path : null,
    ));
    _requests[id] = req;
    unawaited(_ref.read(analysisServiceProvider).run(id, req));
    return id;
  }

  /// The original request of each import, kept while the app is open so a
  /// failed meeting can be run again ("Try again"). After a restart the
  /// request is gone and only "Remove" is offered.
  final _requests = <String, ImportRequest>{};

  bool canRetry(String id) => _requests.containsKey(id);

  /// Puts a failed meeting back to "processing" and runs the same analysis again.
  Future<void> retry(String id) async {
    final req = _requests[id];
    final m = await _repo.watch(id).first;
    if (req == null || m == null) return;
    await _repo.save(m.copyWith(status: MeetingStatus.processing, progress: 0.02, step: 'Upload'));
    unawaited(_ref.read(analysisServiceProvider).run(id, req));
  }

  Future<void> delete(String id) async {
    final meeting = await _repo.watch(id).first;
    await _repo.delete(id);
    _requests.remove(id);
    final path = meeting?.audioPath;
    if (path != null) await discardRecording(path);
  }

  /// Fills an empty app with the demo meetings (for trying it out).
  Future<void> loadSamples() async {
    for (final m in sampleMeetings(DateTime.now())) {
      await _repo.save(m);
    }
  }
}

final meetingActionsProvider = Provider<MeetingActions>(MeetingActions.new);

// ---------------------------------------------------------------- playback

class PlaybackState {
  const PlaybackState({
    this.meetingId,
    this.position = 0,
    this.duration = 0,
    this.playing = false,
    this.speed = 1,
  });
  final String? meetingId;
  final double position, duration, speed;
  final bool playing;

  PlaybackState copyWith({double? position, double? duration, bool? playing, double? speed}) =>
      PlaybackState(
        meetingId: meetingId,
        position: position ?? this.position,
        duration: duration ?? this.duration,
        playing: playing ?? this.playing,
        speed: speed ?? this.speed,
      );
}

/// Plays the recording of the meeting being read. If the meeting has no audio
/// file (demo data, imported transcripts) it runs a silent clock instead, so
/// the player bar and the highlighted transcript line still behave.
class PlaybackController extends Notifier<PlaybackState> {
  AudioPlayer? _player;
  Timer? _clock;
  final _subs = <StreamSubscription<dynamic>>[];

  @override
  PlaybackState build() {
    ref.onDispose(_release);
    return const PlaybackState();
  }

  void _release() {
    _clock?.cancel();
    for (final s in _subs) {
      s.cancel();
    }
    _subs.clear();
    _player?.dispose();
    _player = null;
  }

  Future<void> load(String id, double duration, String? audioPath, {double start = 0}) async {
    if (state.meetingId == id) return;
    _release();
    state = PlaybackState(meetingId: id, duration: duration, position: start);
    if (audioPath == null) return;
    try {
      final p = AudioPlayer();
      _player = p;
      final d = audioPath.startsWith('blob:') ? await p.setUrl(audioPath) : await p.setFilePath(audioPath);
      if (d != null) state = state.copyWith(duration: d.inMilliseconds / 1000);
      await p.seek(Duration(milliseconds: (start * 1000).round()));
      _subs.add(p.positionStream.listen((pos) {
        state = state.copyWith(position: pos.inMilliseconds / 1000);
      }));
      _subs.add(p.playerStateStream.listen((s) {
        final ended = s.processingState == ProcessingState.completed;
        state = state.copyWith(playing: s.playing && !ended);
      }));
    } catch (_) {
      // File moved or unreadable: fall back to the silent clock.
      _player?.dispose();
      _player = null;
    }
  }

  void toggle() => state.playing ? _pause() : _play();

  void _play() {
    final p = _player;
    if (p != null) {
      p.play();
      return;
    }
    state = state.copyWith(playing: true);
    _clock?.cancel();
    _clock = Timer.periodic(const Duration(milliseconds: 250), (_) {
      final next = state.position + 0.25 * state.speed;
      if (next >= state.duration) {
        _pause();
        state = state.copyWith(position: state.duration);
      } else {
        state = state.copyWith(position: next);
      }
    });
  }

  void _pause() {
    _player?.pause();
    _clock?.cancel();
    state = state.copyWith(playing: false);
  }

  /// Jump to a moment. [play] starts playback from there (tap on a decision).
  void seek(double seconds, {bool play = false}) {
    final s = seconds.clamp(0, state.duration).toDouble();
    state = state.copyWith(position: s);
    _player?.seek(Duration(milliseconds: (s * 1000).round()));
    if (play && !state.playing) _play();
  }

  void cycleSpeed() {
    final next = state.speed == 1 ? 1.5 : state.speed == 1.5 ? 2.0 : 1.0;
    state = state.copyWith(speed: next);
    _player?.setSpeed(next);
  }
}

final playbackProvider =
    NotifierProvider.autoDispose<PlaybackController, PlaybackState>(PlaybackController.new);
