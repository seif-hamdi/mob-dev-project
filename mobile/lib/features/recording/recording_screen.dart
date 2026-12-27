import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';
import 'package:record/record.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../data/recording_file.dart' if (dart.library.js_interop) '../../data/recording_file_web.dart';
import '../../widgets/common.dart';
import 'recording_scene.dart';
import 'transport_keys.dart';

Future<bool> confirmDiscard(BuildContext context) async {
  return await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Discard recording?'),
          content: const Text('This will delete the audio you just recorded.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Keep')),
            TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Discard')),
          ],
        ),
      ) ??
      false;
}

/// A single microphone session. The caller owns the file once Stop succeeds.
class RecordingScreen extends StatefulWidget {
  const RecordingScreen({super.key, this.recorder, this.createPath = recordingPath});
  final AudioRecorder? recorder;
  final Future<String> Function() createPath;

  @override
  State<RecordingScreen> createState() => _RecordingScreenState();
}

class _RecordingScreenState extends State<RecordingScreen> with WidgetsBindingObserver {
  AudioRecorder? _mic;
  AudioRecorder get _recorder => _mic ??= widget.recorder ?? AudioRecorder();
  final _elapsed = Stopwatch();
  StreamSubscription<RecordState>? _states;
  StreamSubscription<RecordStop>? _stops;
  Timer? _timer;
  bool _busy = false;
  bool _hidden = false;
  bool _confirming = false;
  bool _active = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive) return;
    _hidden = state != AppLifecycleState.resumed;
    if (_hidden && _elapsed.isRunning && !_busy) _pause();
  }

  void _running(bool running) {
    _timer?.cancel();
    if (running) {
      _elapsed.start();
      _timer = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
    } else {
      _elapsed.stop();
    }
    setState(() {});
  }

  Future<void> _run(Future<void> Function() action, String failure) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
    } catch (_) {
      if (mounted) setState(() => _error = failure);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _start() => _run(() async {
        if (!await _recorder.hasPermission()) {
          if (mounted) setState(() => _error = 'Allow microphone access in settings, then try again.');
          return;
        }
        if (!mounted || _hidden) return;
        _states ??= _recorder.onStateChanged().listen((state) {
          if (mounted && _active && state == RecordState.pause) _running(false);
        });
        _stops ??= _recorder.onStopped().listen((event) {
          if (mounted && _active && event.reason != RecordStopReason.stop) {
            _finish(event.path);
          }
        });
        final path = await widget.createPath();
        if (!mounted || _hidden) return;
        await _recorder.start(
          const RecordConfig(
            encoder: kIsWeb ? AudioEncoder.opus : AudioEncoder.aacLc,
            bitRate: 64000,
            numChannels: 1,
          ),
          path: path,
        );
        if (!mounted) return;
        _active = true;
        _elapsed.reset();
        _running(true);
        if (_hidden) {
          await _recorder.pause();
          if (mounted) _running(false);
        }
      }, 'Could not start recording. Check the microphone and available storage.');

  Future<void> _pause() => _run(() async {
        await _recorder.pause();
        if (mounted) _running(false);
      }, 'Could not pause. Stop the recording and try again.');

  Future<void> _resume() => _run(() async {
        await _recorder.resume();
        if (!mounted || !_active) return;
        if (_hidden) {
          await _recorder.pause();
        } else {
          _running(true);
        }
      }, 'Could not resume. Check your microphone or stop to keep the audio.');

  void _finish(String? path) {
    _active = false;
    _running(false);
    if (path == null || path.isEmpty) {
      setState(() => _error = 'No audio was saved. Check your microphone and try again.');
      return;
    }
    Navigator.of(context).pop(path);
  }

  Future<void> _stop() => _run(() async {
        final path = await _recorder.stop();
        if (mounted && _active) _finish(path);
      }, 'Could not save the recording. Check available storage and try again.');

  Future<void> _close() async {
    if (_busy || _confirming) return;
    if (!_active) {
      Navigator.pop(context);
      return;
    }
    _confirming = true;
    final discard = await confirmDiscard(context);
    _confirming = false;
    if (!mounted || !discard) return;
    await _run(() async {
      await _recorder.cancel();
      if (mounted) {
        _active = false;
        Navigator.pop(context);
      }
    }, 'Could not discard the recording. Try again.');
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    _states?.cancel();
    _stops?.cancel();
    _mic?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = RemboColors.of(context);
    final running = _elapsed.isRunning;
    final status = !_active ? 'Ready to record' : running ? 'Recording' : 'Paused';
    return PopScope(
      canPop: !_active && !_busy,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) _close();
      },
      child: Scaffold(
        backgroundColor: c.bg,
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            children: [
              Row(children: [
                Expanded(child: Text('Record a meeting', style: archivo(22, weight: 680))),
                RoundButton(icon: Icons.close_rounded, label: 'Close', onTap: _busy ? null : _close),
              ]),
              const SizedBox(height: 16),
              Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).height * .42),
                  child: RecordingScene(microphone: _mic, running: running),
                ),
              ),
              const SizedBox(height: 24),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(running ? Icons.circle : _active ? Icons.pause_rounded : Icons.mic_none_rounded,
                    color: running ? c.accent : c.ink2, size: running ? 12 : 18),
                const SizedBox(width: 8),
                Text(status, style: archivo(18, weight: 600)),
              ]),
              const SizedBox(height: 8),
              Center(child: FittedBox(child: Text(clock(_elapsed.elapsed.inSeconds), style: archivo(58, weight: 650)))),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(_error!, style: archivo(15, color: c.accent)),
              ],
              const SizedBox(height: 24),
              TransportKeys(active: _active, running: running, busy: _busy,
                  start: _start, pause: _pause, resume: _resume, stop: _stop),
              if (_active) TextButton(onPressed: _busy ? null : _close, child: const Text('Discard recording')),
              const SizedBox(height: 12),
              Text('Recording pauses when you leave the app.', textAlign: TextAlign.center,
                  style: archivo(14, color: c.ink2)),
            ],
          ),
        ),
      ),
    );
  }
}
