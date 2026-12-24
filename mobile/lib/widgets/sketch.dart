import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'rembo.dart';

/// Rembo draws himself while a meeting is processed.
///
///  * 0 to 45 %: the ink line picture is uncovered along 141 outlines,
///    one after the other, each drawn as a growing stroke used as a mask;
///  * 45 to 85 %: 20 slanted marker strokes uncover the coloured picture;
///  * from 85 % the caller shows the live animation instead.
///
/// A "mask" here is plain Canvas work: draw the strokes into a layer, then
/// draw the picture over them with BlendMode.srcIn, which keeps the picture
/// only where the strokes are.
///
/// Never frozen: the server reports progress in big steps and can sit at the
/// same number for a long time (upload, queue, transcription). The drawing is
/// driven by a ticker, not only by the number: it glides to the reported
/// value, then keeps creeping forward slowly (at most [creepHeadroom] points
/// ahead, never into the next phase), while a pencil tip wobbles on the
/// outline being drawn and the whole picture breathes. The percentage shown
/// beside it is untouched and stays honest.
///
/// Speed: only about 26 outlines are "in motion" at any moment; the ones that
/// are finished never change again. So finished outlines are baked once into a
/// small mask image ([_Mask]) and each frame draws that image plus the few
/// outlines still growing, instead of stroking up to 141 paths 60 times a second.
class SketchRembo extends StatefulWidget {
  const SketchRembo({super.key, required this.progress, this.width = 270});

  /// 0 to 100.
  final double progress;
  final double width;

  @override
  State<SketchRembo> createState() => _SketchRemboState();
}

class _Assets {
  _Assets(this.line, this.nightLine, this.color, this.paths, this.metrics);
  final ui.Image line, nightLine, color;

  /// The outlines as closed paths in the 1000 x 1000 drawing space, and their
  /// measured lengths. Built once: building and measuring them is the slow part.
  final List<ui.Path> paths;
  final List<ui.PathMetric> metrics;

  static Future<_Assets>? _loading;
  static Future<_Assets> load() => _loading ??= _doLoad();

  static Future<ui.Image> _img(String path) async {
    final data = await rootBundle.load(path);
    final codec = await ui.instantiateImageCodec(
      data.buffer.asUint8List(),
      targetWidth: 720,
    );
    return (await codec.getNextFrame()).image;
  }

  static Future<_Assets> _doLoad() async {
    final json = jsonDecode(
      await rootBundle.loadString('assets/rembo/strokes.json'),
    ) as List;
    final paths = <ui.Path>[];
    final metrics = <ui.PathMetric>[];
    for (final s in json) {
      final pts = s as List;
      final path = ui.Path()..moveTo((pts[0][0] as num).toDouble(), (pts[0][1] as num).toDouble());
      for (final p in pts.skip(1)) {
        path.lineTo((p[0] as num).toDouble(), (p[1] as num).toDouble());
      }
      path.close();
      paths.add(path);
      metrics.add(path.computeMetrics().first);
    }
    return _Assets(
      await _img('assets/rembo/line-think.webp'),
      await _img('assets/rembo/night-line-think.webp'),
      await _img('assets/img/mx-think.webp'),
      paths,
      metrics,
    );
  }
}

/// Finished outlines, drawn once into an image (white where ink will show).
class _Mask {
  ui.Image? image;
  int baked = 0; // outlines 0 .. baked-1 are in [image]
  int px = 0;

  void reset() {
    image?.dispose();
    image = null;
    baked = 0;
  }

  /// Bakes outlines [baked, upTo) into the image.
  void bakeTo(_Assets a, int upTo, int size) {
    if (size != px) {
      reset();
      px = size;
    }
    if (upTo <= baked) return;
    final rec = ui.PictureRecorder();
    final c = Canvas(rec);
    final old = image;
    if (old != null) c.drawImage(old, Offset.zero, Paint());
    c.scale(size / 1000);
    final stroke = _strokePaint();
    for (var i = baked; i < upTo; i++) {
      c.drawPath(a.paths[i], stroke);
    }
    final pic = rec.endRecording();
    image = pic.toImageSync(size, size);
    pic.dispose();
    old?.dispose();
    baked = upTo;
  }

  static Paint _strokePaint() => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 22
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..color = const Color(0xFF000000);
}

class _SketchRemboState extends State<SketchRembo> with SingleTickerProviderStateMixin {
  _Assets? _assets;
  final _mask = _Mask();

  /// How far ahead of the reported value the drawing may creep, in points.
  static const creepHeadroom = 8.0;

  /// What is drawn (0 to 100) and the clock for the small ambient motions.
  final _frame = ValueNotifier<(double, double)>((0, 0));
  late final Ticker _ticker = createTicker(_tick);
  Duration _last = Duration.zero;
  double _disp = 0, _t = 0;
  bool _still = false;

  void _tick(Duration now) {
    final dt = ((now - _last).inMicroseconds / 1e6).clamp(0.0, .1);
    _last = now;
    _t += dt;
    final target = widget.progress;
    if (target < _disp - creepHeadroom - .5) {
      _disp = target; // went backwards (try again): start over
    } else if (_disp < target - .02) {
      // glide to the reported value; a big jump takes longer, never < .7 s
      final tau = (.5 + (target - _disp) * .02).clamp(.5, 1.6);
      _disp += (target - _disp) * (1 - math.exp(-dt / tau));
    } else {
      // waiting for the server: creep ahead slowly, easing off near the limit
      final ahead = (_disp - target).clamp(0.0, creepHeadroom);
      _disp += .35 * (1 - ahead / creepHeadroom) * dt;
    }
    _disp = _disp.clamp(0.0, 84.0).toDouble();
    _frame.value = (_disp, _t);
  }

  void _syncTicker() {
    final run = _assets != null && !_still;
    if (run && !_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
    } else if (!run && _ticker.isActive) {
      _ticker.stop();
      _frame.value = (widget.progress, 0);
    }
  }

  @override
  void initState() {
    super.initState();
    _Assets.load().then((a) {
      if (mounted) {
        setState(() => _assets = a);
        _disp = widget.progress.clamp(0.0, 84.0).toDouble();
        _syncTicker();
      }
      // The live animation takes over at 85 %: decode its sheet now, while we
      // draw, so there is no stall at the hand-over.
      RemboSheets.warm(['think']).catchError((_) {});
    });
  }

  @override
  void dispose() {
    _ticker.dispose();
    _frame.dispose();
    _mask.reset();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a = _assets;
    final night = Theme.of(context).brightness == Brightness.dark;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    // Reduced motion: draw exactly the reported value, nothing moves by itself.
    _still = MediaQuery.disableAnimationsOf(context);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _syncTicker();
    });
    final px = (widget.width * dpr).round().clamp(64, 1200);
    return RepaintBoundary(
      child: SizedBox(
        width: widget.width,
        height: widget.width,
        child: a == null
            ? null
            : ValueListenableBuilder<(double, double)>(
                valueListenable: _frame,
                builder: (context, f, _) => CustomPaint(
                  painter: SketchPainter(a, _mask, _still ? widget.progress : f.$1, night, px, t: _still ? null : f.$2),
                ),
              ),
      ),
    );
  }
}

/// Paints one moment of the drawing. Public only so the benchmark in
/// test_tool can time it.
class SketchPainter extends CustomPainter {
  SketchPainter(this._a, this._mask, this.p, this.night, this.maskPx, {this.t});
  final dynamic _a;
  final dynamic _mask;
  final double p;
  final bool night;
  final int maskPx;

  /// Seconds, for the pencil wobble and the breathing; null = no ambient motion.
  final double? t;

  @override
  void paint(Canvas canvas, Size size) {
    final a = _a as _Assets;
    final mask = _mask as _Mask;
    final s = size.width;
    final rect = Offset.zero & size;
    final t = this.t;
    if (t != null) {
      // breathing: +-0.5 % about the centre
      final k = 1 + .005 * math.sin(t * 2.2);
      canvas.translate(s / 2, s / 2);
      canvas.scale(k);
      canvas.translate(-s / 2, -s / 2);
    }
    final first = (p / 45).clamp(0.0, 1.0);
    final second = ((p - 45) / 39).clamp(0.0, 1.0);

    void picture(ui.Image img, Paint paint) =>
        canvas.drawImageRect(img, Rect.fromLTWH(0, 0, img.width.toDouble(), img.height.toDouble()), rect, paint);

    // 1. the ink line, uncovered outline by outline
    if (second < 1) {
      final line = night ? a.nightLine : a.line;
      if (first < 1) {
        final total = a.paths.length;
        final head = first * (total + 26); // outline i has progress (head - i) / 26
        final finished = (head - 26).floor() + 1; // outlines whose progress reached 1
        final done = finished.clamp(0, total);
        if (done < mask.baked) mask.reset(); // went backwards (try again)
        if (done - mask.baked >= 8) mask.bakeTo(a, done, maskPx);

        canvas.saveLayer(rect, Paint());
        final m = mask.image;
        if (m != null) {
          canvas.drawImageRect(m, Rect.fromLTWH(0, 0, m.width.toDouble(), m.height.toDouble()), rect, Paint());
        }
        canvas.save();
        canvas.scale(s / 1000);
        final stroke = _Mask._strokePaint();
        for (var i = mask.baked; i < total; i++) {
          final f = (head - i) / 26;
          if (f <= 0) break; // outlines come in order: none after this has started
          if (f >= 1) {
            canvas.drawPath(a.paths[i], stroke);
          } else {
            final mt = a.metrics[i];
            canvas.drawPath(mt.extractPath(0, mt.length * f), stroke);
          }
        }
        canvas.restore();
        picture(line, Paint()..blendMode = BlendMode.srcIn);
        canvas.restore();
        if (t != null) _pencil(canvas, a, head, s, t, night);
      } else {
        picture(line, Paint());
      }
    }

    // 2. the colour, uncovered by slanted marker strokes
    if (second > 0) {
      if (second < 1) {
        canvas.saveLayer(rect, Paint());
        final k = s / 720;
        final stroke = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 64 * k
          ..strokeCap = StrokeCap.round
          ..color = const Color(0xFF000000);
        const n = 20;
        for (var i = 0; i < n; i++) {
          final f = (second * (n + 2) / 2 - i / 2).clamp(0.0, 1.0);
          if (f == 0) continue;
          final x = 40 + i * 50.0, y0 = 70.0, y1 = 700.0;
          final odd = i.isOdd;
          final t = odd ? 1 - f : 0.0, u = odd ? 1.0 : f;
          canvas.drawLine(
            Offset((x - (y1 - y0) * .4 * t) * k, (y0 + (y1 - y0) * t) * k),
            Offset((x - (y1 - y0) * .4 * u) * k, (y0 + (y1 - y0) * u) * k),
            stroke,
          );
        }
        picture(a.color, Paint()..blendMode = BlendMode.srcIn);
        canvas.restore();
      } else {
        picture(a.color, Paint());
      }
    }
  }

  /// A small pencil tip on the outline being drawn. It follows the growing
  /// stroke and wobbles, so something moves even while the number waits.
  void _pencil(Canvas canvas, _Assets a, double head, double s, double t, bool night) {
    var i = (head).floor().clamp(0, a.paths.length - 1);
    // the outline that is currently growing: the last one that has started
    while (i > 0 && (head - i) / 26 >= 1) {
      i--;
    }
    final f = ((head - i) / 26).clamp(0.02, 1.0);
    final mt = a.metrics[i];
    final tan = mt.getTangentForOffset(mt.length * f);
    if (tan == null) return;
    final wob = Offset(math.sin(t * 9) * 3.5, math.cos(t * 11) * 3.5);
    final pos = (tan.position + wob) * (s / 1000);
    final ink = night ? const Color(0xFFF1EADD) : const Color(0xFF26262A);
    canvas.drawCircle(pos, s * .011, Paint()..color = ink);
    canvas.drawCircle(
        pos, s * (.022 + .004 * math.sin(t * 6)), Paint()..style = PaintingStyle.stroke..strokeWidth = 1.2..color = ink.withValues(alpha: .45));
  }

  @override
  bool shouldRepaint(SketchPainter o) => o.p != p || o.night != night || o._a != _a || o.t != t;
}
