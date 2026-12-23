import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';
import '../data/models.dart';

/// One mark on the timeline: a decision (diamond) or a task (circle).
class TimelineEvent {
  const TimelineEvent(this.seconds, this.title, {required this.isDecision});
  final double seconds;
  final String title;
  final bool isDecision;
}

/// Every decision and task that has a start time, in time order.
/// Text imports have no times, so their marks are simply left out.
List<TimelineEvent> eventsOf(Meeting m) => [
      for (final d in m.decisions)
        if (d.start != null) TimelineEvent(d.start!, d.text, isDecision: true),
      for (final t in m.tasks)
        if (t.start != null) TimelineEvent(t.start!, t.text, isDecision: false),
    ]..sort((a, b) => a.seconds.compareTo(b.seconds));

/// The meeting as one line: 2 px, the played part in red, small ticks every
/// minute (every 30 s for meetings under 25 minutes), a diamond per decision,
/// a circle per task and a red playhead. Tap a mark to jump to it, tap or drag
/// anywhere else to scrub.
class TimelineView extends StatelessWidget {
  const TimelineView({
    super.key,
    required this.length,
    required this.position,
    required this.events,
    required this.onSeek,
    this.height = 40,
  });

  final double length, position;
  final List<TimelineEvent> events;
  final ValueChanged<double> onSeek;
  final double height;

  static const pad = 16.0;

  @override
  Widget build(BuildContext context) {
    final c = RemboColors.of(context);
    return LayoutBuilder(builder: (context, box) {
      final w = box.maxWidth;
      double toTime(double x) => ((x - pad) / (w - pad * 2)).clamp(0.0, 1.0) * length;
      double toX(double t) => pad + (length <= 0 ? 0 : t / length) * (w - pad * 2);
      return Semantics(
        slider: true,
        label: 'Position in the meeting',
        value: '${position.round()} seconds of ${length.round()}',
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapUp: (d) {
            // Prefer a mark within 12 px, otherwise just seek.
            TimelineEvent? hit;
            var best = 12.0;
            for (final e in events) {
              final dx = (toX(e.seconds) - d.localPosition.dx).abs();
              if (dx < best) {
                best = dx;
                hit = e;
              }
            }
            onSeek(hit?.seconds ?? toTime(d.localPosition.dx));
          },
          onHorizontalDragUpdate: (d) => onSeek(toTime(d.localPosition.dx)),
          child: CustomPaint(
            size: Size(w, height),
            painter: _TimelinePainter(
              c: c,
              length: length,
              position: position,
              events: events,
            ),
          ),
        ),
      );
    });
  }
}

class _TimelinePainter extends CustomPainter {
  _TimelinePainter({required this.c, required this.length, required this.position, required this.events});
  final RemboColors c;
  final double length, position;
  final List<TimelineEvent> events;

  @override
  void paint(Canvas canvas, Size size) {
    if (length <= 0) return;
    final w = size.width;
    final y = size.height / 2;
    double at(double t) => TimelineView.pad + t / length * (w - TimelineView.pad * 2);

    // base line, then the played part
    canvas.drawLine(Offset(TimelineView.pad, y), Offset(w - TimelineView.pad, y),
        Paint()..color = c.hair..strokeWidth = 2);
    final px = at(position.clamp(0, length));
    canvas.drawLine(Offset(TimelineView.pad, y), Offset(px, y), Paint()..color = c.accent..strokeWidth = 2);

    // ticks
    final step = length > 1500 ? 60 : 30;
    final tick = Paint()..color = c.tech..strokeWidth = 1;
    for (var i = 0; i * step <= length; i++) {
      canvas.drawLine(Offset(at(i * step.toDouble()), y + 11), Offset(at(i * step.toDouble()), y + 11 + (i % 10 == 0 ? 6 : 3)), tick);
    }

    // marks: the decision being played is red
    TimelineEvent? current;
    for (final e in events) {
      if (e.seconds <= position) current = e;
    }
    for (final e in events) {
      final x = at(e.seconds);
      if (e.isDecision) {
        final p = Path()
          ..moveTo(x, y - 6.5)
          ..lineTo(x + 6.5, y)
          ..lineTo(x, y + 6.5)
          ..lineTo(x - 6.5, y)
          ..close();
        canvas.drawPath(p, Paint()..color = identical(e, current) ? c.accent : c.ink);
      } else {
        canvas.drawCircle(Offset(x, y), 4.5, Paint()..color = c.bg);
        canvas.drawCircle(
            Offset(x, y),
            4.5,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.5
              ..color = c.ink);
      }
    }

    // playhead
    canvas.drawLine(Offset(px, y - 15), Offset(px, y + 15), Paint()..color = c.accent..strokeWidth = 1.5);
  }

  @override
  bool shouldRepaint(_TimelinePainter o) =>
      o.c != c || o.length != length || o.position != position || o.events != events;
}
