import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';

/// "Drawing paper" behind a cassette or Rembo: a faint grid (19 px squares),
/// optional marker block, optional corner marks and optional measuring marks.
///
/// Everything is painted with a [CustomPainter]: Flutter hands us a [Canvas]
/// and we draw lines and shapes with simple commands. No images are used.
class DrawingPaper extends StatelessWidget {
  const DrawingPaper({
    super.key,
    required this.child,
    this.height,
    this.block,
    this.blockColor,
    this.measure,
    this.corners = true,
    this.blockStrokes = 9,
    this.seed = 3,
  });

  final Widget child;
  final double? height;

  /// The marker block as fractions of the paper: left, top, width, height.
  final Rect? block;
  final Color? blockColor;

  /// Box (fractions like [block]) to draw measuring marks around, with the
  /// real size of a compact cassette: 100.4 x 63.8 mm.
  final Rect? measure;
  final bool corners;

  /// How many of the nine marker strokes are drawn (can be fractional). Used
  /// to animate the block appearing.
  final double blockStrokes;
  final int seed;

  @override
  Widget build(BuildContext context) {
    final c = RemboColors.of(context);
    return SizedBox(
      height: height,
      child: CustomPaint(
        painter: _PaperPainter(
          grid: c.grid,
          tech: c.tech,
          textColor: c.ink2,
          block: block,
          blockColor: blockColor,
          measure: measure,
          corners: corners,
          strokes: blockStrokes,
          seed: seed,
        ),
        child: child,
      ),
    );
  }
}

class _PaperPainter extends CustomPainter {
  _PaperPainter({
    required this.grid,
    required this.tech,
    required this.textColor,
    required this.block,
    required this.blockColor,
    required this.measure,
    required this.corners,
    required this.strokes,
    required this.seed,
  });
  final Color grid, tech, textColor;
  final Rect? block, measure;
  final Color? blockColor;
  final bool corners;
  final double strokes;
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;

    // 1. grid
    const step = 19.0;
    final g = Paint()
      ..color = grid
      ..strokeWidth = 1;
    for (var x = (w / 2) % step; x < w; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, h), g);
    }
    for (var y = step / 2; y < h; y += step) {
      canvas.drawLine(Offset(0, y), Offset(w, y), g);
    }

    // 2. marker block
    if (block != null && blockColor != null) {
      paintSwatch(
        canvas,
        Rect.fromLTWH(block!.left * w, block!.top * h, block!.width * w, block!.height * h),
        blockColor!,
        strokes,
        seed,
      );
    }

    // 3. corner marks
    final t = Paint()
      ..color = tech
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    if (corners) {
      const m = 10.0, l = 9.0;
      final p = Path()
        ..moveTo(m, m + l)..lineTo(m, m)..lineTo(m + l, m)
        ..moveTo(w - m - l, m)..lineTo(w - m, m)..lineTo(w - m, m + l)
        ..moveTo(w - m, h - m - l)..lineTo(w - m, h - m)..lineTo(w - m - l, h - m)
        ..moveTo(m + l, h - m)..lineTo(m, h - m)..lineTo(m, h - m - l);
      canvas.drawPath(p, t);
    }

    // 4. measuring marks: width under the box, height on its right
    final r = measure;
    if (r != null) {
      final x = r.left * w, y = r.top * h, bw = r.width * w, bh = r.height * h;
      final p = Path()
        ..moveTo(x, y + bh + 7)..relativeLineTo(0, 14)
        ..moveTo(x + bw, y + bh + 7)..relativeLineTo(0, 14)
        ..moveTo(x, y + bh + 16)..relativeLineTo(bw / 2 - 30, 0)
        ..moveTo(x + bw / 2 + 30, y + bh + 16)..relativeLineTo(bw / 2 - 30, 0)
        ..moveTo(x + bw + 7, y)..relativeLineTo(14, 0)
        ..moveTo(x + bw + 7, y + bh)..relativeLineTo(14, 0)
        ..moveTo(x + bw + 16, y)..relativeLineTo(0, bh / 2 - 12)
        ..moveTo(x + bw + 16, y + bh / 2 + 12)..relativeLineTo(0, bh / 2 - 12);
      canvas.drawPath(p, t);
      void label(String s, Offset center) {
        final tp = TextPainter(
          text: TextSpan(text: s, style: archivo(11, weight: 500, color: textColor)),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
      }

      label('100.4 mm', Offset(x + bw / 2, y + bh + 16));
      label('63.8', Offset(x + bw + 16, y + bh / 2));
    }
  }

  @override
  bool shouldRepaint(_PaperPainter o) =>
      o.grid != grid ||
      o.tech != tech ||
      o.block != block ||
      o.blockColor != blockColor ||
      o.measure != measure ||
      o.strokes != strokes;
}

/// Nine slanted marker strokes that overlap by 13 %, at 86 % opacity.
/// [n] says how many are drawn (0 to 9); stroke i grows from the top while
/// n - i goes from 0 to 1, so the block "paints itself" when n rises.
void paintSwatch(Canvas canvas, Rect r, Color color, double n, int seed) {
  final q = math.Random(seed);
  const count = 9;
  final b = r.width / count; // stroke width
  final slant = r.height * .36;
  final paint = Paint()..color = color.withValues(alpha: .86);
  for (var i = 0; i < count; i++) {
    final a = q.nextDouble() * 9, d = q.nextDouble() * 9;
    final f = (n - i).clamp(0.0, 1.0);
    if (f == 0) continue;
    final xx = r.left + i * b + slant / 2;
    final y0 = r.top + a;
    final y1 = y0 + (r.height - a - d) * f;
    double k(double u) => xx - slant * (u - r.top) / r.height;
    final path = Path()
      ..moveTo(k(y0), y0)
      ..relativeLineTo(b * 1.13, 0)
      ..lineTo(k(y1) + b * 1.13, y1)
      ..relativeLineTo(-b * 1.13, 0)
      ..close();
    canvas.drawPath(path, paint);
  }
}

/// A cassette on drawing paper with a blue marker block behind it. With
/// [measure] the real size marks (100.4 x 63.8 mm) are drawn around it.
class CassetteScene extends StatelessWidget {
  const CassetteScene({super.key, required this.cassette, this.cassetteWidth = 252, this.height = 220, this.measure = false});
  final Widget cassette;
  final double cassetteWidth, height;
  final bool measure;

  @override
  Widget build(BuildContext context) {
    final c = RemboColors.of(context);
    return LayoutBuilder(builder: (context, box) {
      final w = box.maxWidth;
      final cw = math.min(cassetteWidth, w - 84);
      final ch = cw * 568 / 900;
      final left = (w - cw) / 2, top = (height - ch) / 2 - 6;
      return DrawingPaper(
        height: height,
        blockColor: c.sw1,
        block: Rect.fromLTWH((left - 26) / w, (top + 18) / height, (cw * .55) / w, (ch * .95) / height),
        measure: measure ? Rect.fromLTWH(left / w, top / height, cw / w, ch / height) : null,
        child: Stack(children: [
          Positioned(left: left, top: top, width: cw, child: cassette),
        ]),
      );
    });
  }
}
