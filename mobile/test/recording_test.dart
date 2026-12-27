import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:record/record.dart';
import 'package:rembo/core/theme.dart';
import 'package:rembo/features/recording/recording_screen.dart';

class _Mic extends Fake implements AudioRecorder {
  bool allowed = true;
  final calls = <String>[];

  @override
  Future<bool> hasPermission({bool request = true}) async => allowed;
  @override
  Future<Amplitude> getAmplitude() async => Amplitude(current: -24, max: -10);
  @override
  Stream<RecordState> onStateChanged() => const Stream.empty();
  @override
  Stream<RecordStop> onStopped() => const Stream.empty();
  @override
  Future<void> start(RecordConfig config, {required String path}) async => calls.add('start');
  @override
  Future<void> pause() async => calls.add('pause');
  @override
  Future<void> resume() async => calls.add('resume');
  @override
  Future<String> stop() async {
    calls.add('stop');
    return 'meeting.m4a';
  }

  @override
  Future<void> cancel() async => calls.add('cancel');
  @override
  Future<void> dispose() async => calls.add('dispose');
}

void main() {
  late _Mic mic;
  String? saved;

  Future<void> tap(WidgetTester t, String label) async {
    await t.tap(find.text(label));
    await t.pump();
    await t.pump(const Duration(milliseconds: 500));
    await t.pump();
  }

  Future<void> open(WidgetTester t) async {
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    mic = _Mic();
    saved = null;
    await t.pumpWidget(MaterialApp(
      theme: buildTheme(Brightness.light),
      home: Builder(builder: (ctx) => Scaffold(
        body: TextButton(
          onPressed: () async {
            saved = await Navigator.push<String>(ctx, MaterialPageRoute(
              builder: (_) => RecordingScreen(recorder: mic, createPath: () async => 'meeting.m4a'),
            ));
          },
          child: const Text('Open'),
        ),
      )),
    ));
    await tap(t, 'Open');
  }

  testWidgets('permission denial allows retry, hidden pauses until explicit resume', (t) async {
    await open(t);
    mic.allowed = false;
    await tap(t, 'Record');
    expect(find.textContaining('Allow microphone'), findsOneWidget);
    expect(mic.calls, isEmpty);
    mic.allowed = true;
    await tap(t, 'Record');
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await t.pump();
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await t.pump(const Duration(milliseconds: 300));
    expect(mic.calls, ['start', 'pause']);
    await tap(t, 'Resume');
    await tap(t, 'Pause');
    await tap(t, 'Stop');
    expect(saved, 'meeting.m4a');
    expect(mic.calls, ['start', 'pause', 'resume', 'pause', 'stop', 'dispose']);
  });

  testWidgets('back requires confirmation and discarding returns no file', (t) async {
    await open(t);
    await tap(t, 'Record');
    await t.binding.handlePopRoute();
    await t.pump();
    await t.pump(const Duration(milliseconds: 300));
    await tap(t, 'Keep');
    expect(mic.calls, ['start']);
    await tap(t, 'Discard recording');
    await tap(t, 'Discard');
    expect(saved, isNull);
    expect(mic.calls, ['start', 'cancel', 'dispose']);
  });
}
