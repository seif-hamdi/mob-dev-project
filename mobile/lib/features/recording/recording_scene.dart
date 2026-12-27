import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:record/record.dart';

import '../../core/theme.dart';
import '../../widgets/drawing.dart';
import '../../widgets/rembo.dart';

/// The tape moves one sample per frame, matching Rembo's 16 fps listening loop.
class RecordingScene extends StatefulWidget {
  const RecordingScene({super.key, required this.microphone, required this.running});

  final AudioRecorder? microphone;
  final bool running;

  @override
  State<RecordingScene> createState() => _RecordingSceneState();
}

class _RecordingSceneState extends State<RecordingScene> {
  Timer? _timer;
  final _levels = List<double>.filled(144, 0);
  int _frame = 0;
  bool _sampling = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(RecordingScene old) {
    super.didUpdateWidget(old);
    if (old.running != widget.running) _sync();
  }

  void _sync() {
    _timer?.cancel();
    if (widget.running && !MediaQuery.disableAnimationsOf(context)) {
      _timer = Timer.periodic(const Duration(milliseconds: 63), _sample);
    }
  }

  Future<void> _sample(Timer timer) async {
    if (_sampling) return;
    _sampling = true;
    double level = 0;
    try {
      final db = (await widget.microphone!.getAmplitude()).current;
      if (db.isFinite) level = ((db + 55) / 48).clamp(0.0, 1.0);
    } catch (_) {
      // Some devices can record without reporting input levels.
    } finally {
      _sampling = false;
    }
    if (!mounted || !timer.isActive) return;
    setState(() {
      _levels[_frame % _levels.length] = level;
      _frame++;
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, box) {
      final width = box.maxWidth;
      return DrawingPaper(
        block: const Rect.fromLTWH(.20, .16, .55, .72),
        blockColor: RemboColors.of(context).sw2,
        child: ClipRect(child: SizedBox(
          height: width * .91,
          child: Stack(alignment: Alignment.center, children: [
            Positioned.fill(child: CustomPaint(painter: _Tape(_levels, _frame))),
            IgnorePointer(child: RemboView(
              width: width * .90,
              mood: widget.running ? RemboMood.listen : RemboMood.idle,
            )),
          ]),
        )),
      );
    });
  }
}

class _Tape extends CustomPainter {
  _Tape(this.levels, this.frame);
  final List<double> levels;
  final int frame;

  // Draw in a fixed coordinate system so the tape always meets the reels.
  static final _path = Path()
    ..moveTo(-10, 98)
    ..cubicTo(52, 49, 56, 131, 133, 118)
    ..lineTo(214, 119)
    ..cubicTo(272, 127, 294, 61, 364, 108);
  static final _metric = _path.computeMetrics().first;
  static final _points = [
    for (double x = 0; x < _metric.length; x += 1.5) _metric.getTangentForOffset(x)!,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 350, size.height / 320);
    final brush = Paint()..style = PaintingStyle.stroke;
    void strip(int color, double width) {
      canvas.drawPath(_path, brush..color = Color(color)..strokeWidth = width);
    }
    strip(0xff342522, 31);
    strip(0xff945b44, 28.5);
    strip(0xff623e36, 25);
    final wave = Path();
    for (var i = 0; i < _points.length; i++) {
      final t = _points[i];
      final normal = Offset(-t.vector.dy, t.vector.dx);
      final index = frame - 1 - i ~/ 2;
      final level = levels[index % levels.length];
      // Mirror each microphone reading around the tape centre line.
      final p = t.position + normal * (level * (i.isEven ? 11 : -11));
      if (i == 0) {
        wave.moveTo(p.dx, p.dy);
      } else {
        wave.lineTo(p.dx, p.dy);
      }
      if ((i - frame * 2) % 8 == 0) {
        final edge = t.position + normal * 12;
        canvas.drawLine(edge, edge + t.vector * 3, brush..strokeWidth = 1..color = const Color(0xffd3976d));
      }
    }
    canvas.drawPath(wave, brush..color = const Color(0xffffd79f)..strokeWidth = 1.45..strokeJoin = StrokeJoin.round);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Tape old) => frame != old.frame;
}
