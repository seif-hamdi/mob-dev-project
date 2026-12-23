import 'dart:convert';
import 'dart:ui' as ui;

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

class _SketchRemboState extends State<SketchRembo> {
  _Assets? _assets;
  final _mask = _Mask();

  @override
  void initState() {
    super.initState();
    _Assets.load().then((a) {
      if (mounted) setState(() => _assets = a);
      // The live animation takes over at 85 %: decode its sheet now, while we
      // draw, so there is no stall at the hand-over.
      RemboSheets.warm(['think']).catchError((_) {});
    });
  }

  @override
  void dispose() {
    _mask.reset();
    super.dispose();
  }

  double _from = 0;

  @override
  Widget build(BuildContext context) {
    final a = _assets;
    final night = Theme.of(context).brightness == Brightness.dark;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    // The server reports progress in big steps. A big step glides for longer,
    // so the drawing keeps a steady pace instead of racing and then freezing.
    final jump = (widget.progress - _from).abs();
    _from = widget.progress;
    final ms = (jump * 70).clamp(700, 2600).round();
    return RepaintBoundary(
      child: SizedBox(
        width: widget.width,
        height: widget.width,
        child: a == null
            ? null
            : TweenAnimationBuilder<double>(
                tween: Tween(end: widget.progress),
                duration: Duration(milliseconds: ms),
                curve: Curves.easeOut,
                builder: (context, p, _) => CustomPaint(
                  painter: SketchPainter(a, _mask, p, night, (widget.width * dpr).round().clamp(64, 1200)),
                ),
              ),
      ),
    );
  }
}

/// Paints one moment of the drawing. Public only so the benchmark in
/// test_tool can time it.
class SketchPainter extends CustomPainter {
  SketchPainter(this._a, this._mask, this.p, this.night, this.maskPx);
  final dynamic _a;
  final dynamic _mask;
  final double p;
  final bool night;
  final int maskPx;

  @override
  void paint(Canvas canvas, Size size) {
    final a = _a as _Assets;
    final mask = _mask as _Mask;
    final s = size.width;
    final rect = Offset.zero & size;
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

  @override
  bool shouldRepaint(SketchPainter o) => o.p != p || o.night != night || o._a != _a;
}
