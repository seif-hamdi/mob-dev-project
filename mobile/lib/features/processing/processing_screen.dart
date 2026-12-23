import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../data/models.dart';
import '../../providers.dart';
import '../../widgets/common.dart';
import '../../widgets/drawing.dart';
import '../../widgets/rembo.dart';
import '../../widgets/sketch.dart';

/// Shows a meeting being analysed. It only watches the database row: the
/// background job writes progress there, so leaving and coming back is free.
class ProcessingScreen extends ConsumerWidget {
  const ProcessingScreen({super.key, required this.id});
  final String id;

  static const _steps = ['Upload', 'Transcription', 'Decisions and tasks', 'Summary'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = RemboColors.of(context);
    // Rebuild only when something shown here changed: the app polls the server
    // every second or so, and most polls change nothing.
    ref.watch(meetingProvider(id).select((a) {
      final m = a.value;
      return m == null ? null : (m.status, m.step, m.progress, m.title, m.error);
    }));
    final m = ref.read(meetingProvider(id)).value;
    if (m == null) return Scaffold(backgroundColor: c.bg);
    final done = m.isDone;
    final failed = m.status == MeetingStatus.failed;
    final pct = m.progress * 100;
    final now = done ? 4 : _steps.indexOf(m.step).clamp(0, 3);
    return Scaffold(
      backgroundColor: c.bg,
      body: SafeArea(
        child: Column(children: [
          Expanded(
            child: ListView(padding: const EdgeInsets.fromLTRB(24, 10, 24, 20), children: [
              Align(
                alignment: Alignment.centerLeft,
                child: RoundButton(icon: Icons.close_rounded, label: 'Close', onTap: () => context.go('/')),
              ),
              const SizedBox(height: 10),
              DrawingPaper(
                height: 300,
                blockColor: c.sw2,
                block: const Rect.fromLTWH(.08, .1, .56, .8),
                // The marker block is painted stroke by stroke from 45 % to 85 %.
                blockStrokes: done || failed || pct >= 85 ? 9 : 9 * ((pct - 45) / 39).clamp(0.0, 1.0),
                child: Center(
                  child: (!done && !failed && pct < 85)
                      ? SketchRembo(progress: pct, width: 270)
                      : RemboView(
                    width: 270,
                    mood: done
                        ? RemboMood.celebrate
                        : failed
                            ? RemboMood.error
                            : (m.step == 'Upload' || m.step == 'Transcription' ? RemboMood.listen : RemboMood.think),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Expanded(
                  child: Text(
                    failed
                        ? 'The ${m.step.isEmpty ? 'work' : m.step.toLowerCase()} stopped'
                        : done
                            ? 'Your meeting is ready'
                            : 'Working on it',
                    style: archivo(23, weight: 680, letterSpacing: -.5, height: 1.15),
                  ),
                ),
                Text('${((done ? 1 : m.progress) * 100).round()}',
                    style: archivo(64, weight: 600, letterSpacing: -2, height: .9)
                        .copyWith(fontFeatures: const [FontFeature.tabularFigures()])),
                Padding(
                  padding: const EdgeInsets.only(bottom: 6, left: 2),
                  child: Text('%', style: archivo(20, color: c.ink2)),
                ),
              ]),
              const SizedBox(height: 6),
              Text(failed ? (m.error ?? 'Your recording is safe.') : m.title, style: archivo(15, color: c.ink2)),
              const SizedBox(height: 12),
              LinearProgressIndicator(value: done ? 1 : m.progress, minHeight: 2, backgroundColor: c.hair, color: c.accent),
              const SizedBox(height: 10),
              Column(children: [
                for (final (i, s) in _steps.indexed)
                  _Step(s, i < now ? _S.ok : i == now ? (failed ? _S.bad : _S.now) : _S.wait, last: i == 3,
                      trailing: i == now && failed ? 'Your recording is safe' : null),
              ]),
              if (!done && !failed)
                Padding(
                  padding: const EdgeInsets.only(top: 18),
                  child: Center(child: Text('You can leave this screen. It keeps going.', style: archivo(14.5, color: c.ink2))),
                ),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
            child: done
                ? PrimaryButton(label: 'Open meeting', onTap: () {
                    // Put the shelf under the meeting, so Back (the button and
                    // Android's) has somewhere to go. `go` alone replaced the
                    // whole stack with just the meeting.
                    context.go('/');
                    context.push('/meeting/${m.id}');
                  })
                : failed
                    ? Column(mainAxisSize: MainAxisSize.min, children: [
                        if (ref.read(meetingActionsProvider).canRetry(m.id)) ...[
                          PrimaryButton(
                              label: 'Try again', onTap: () => ref.read(meetingActionsProvider).retry(m.id)),
                          const SizedBox(height: 10),
                        ],
                        PrimaryButton(
                            label: 'Remove and go back',
                            quiet: true,
                            onTap: () {
                              ref.read(meetingActionsProvider).delete(m.id);
                              context.go('/');
                            }),
                      ])
                    : PrimaryButton(label: 'Continue in background', quiet: true, onTap: () => context.go('/')),
          ),
        ]),
      ),
    );
  }
}

enum _S { ok, now, wait, bad }

class _Step extends StatelessWidget {
  const _Step(this.label, this.s, {required this.last, this.trailing});
  final String label;
  final _S s;
  final bool last;
  final String? trailing;
  @override
  Widget build(BuildContext context) {
    final c = RemboColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 11),
      decoration: BoxDecoration(border: last ? null : Border(bottom: BorderSide(color: c.hair))),
      child: Row(children: [
        CustomPaint(size: const Size(22, 22), painter: _StepPainter(s, c)),
        const SizedBox(width: 12),
        Expanded(child: Text(label, style: archivo(16, color: s == _S.wait ? c.ink2 : c.ink))),
        if (trailing != null) Text(trailing!, style: archivo(13.5, color: c.ink2)),
      ]),
    );
  }
}

/// Step states are told by shape, not only by colour:
/// done = ink circle with a tick, current = left half red, waiting = thin
/// outline, failed = red circle with a cross.
class _StepPainter extends CustomPainter {
  _StepPainter(this.s, this.c);
  final _S s;
  final RemboColors c;
  @override
  void paint(Canvas canvas, Size size) {
    final o = Offset(size.width / 2, size.height / 2);
    final r = size.width / 2 - .75;
    final line = Paint()..style = PaintingStyle.stroke..strokeWidth = 1.5;
    switch (s) {
      case _S.ok:
        canvas.drawCircle(o, r, Paint()..color = c.ink);
        _mark(canvas, o, c.bg, tick: true);
      case _S.bad:
        canvas.drawCircle(o, r, Paint()..color = c.accent);
        _mark(canvas, o, c.onAccent, tick: false);
      case _S.now:
        canvas.drawCircle(o, r, line..color = c.accent);
        canvas.save();
        canvas.clipRect(Rect.fromLTWH(0, 0, size.width / 2, size.height));
        canvas.drawCircle(o, r, Paint()..color = c.accent);
        canvas.restore();
      case _S.wait:
        canvas.drawCircle(o, r, line..color = c.tech);
    }
  }

  void _mark(Canvas canvas, Offset o, Color col, {required bool tick}) {
    final p = Paint()..style = PaintingStyle.stroke..strokeWidth = 1.8..strokeCap = StrokeCap.round..color = col;
    final path = Path();
    if (tick) {
      path..moveTo(o.dx - 4, o.dy)..lineTo(o.dx - 1, o.dy + 3.2)..lineTo(o.dx + 4.2, o.dy - 3);
    } else {
      path..moveTo(o.dx - 3.5, o.dy - 3.5)..lineTo(o.dx + 3.5, o.dy + 3.5)..moveTo(o.dx + 3.5, o.dy - 3.5)..lineTo(o.dx - 3.5, o.dy + 3.5);
    }
    canvas.drawPath(path, p);
  }

  @override
  bool shouldRepaint(_StepPainter o) => o.s != s || o.c != c;
}
