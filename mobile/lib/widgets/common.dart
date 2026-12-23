import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';

/// Plain box: paper, 1 px hairline, no shadow. Prefer rows with hairlines.
class RemboCard extends StatelessWidget {
  const RemboCard({super.key, required this.child, this.padding, this.radius = 12});
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final c = RemboColors.of(context);
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: c.hair),
      ),
      child: child,
    );
  }
}

/// A [RemboCard] you can tap. Scales down slightly while pressed.
class TapScale extends StatefulWidget {
  const TapScale({super.key, required this.child, this.onTap, this.semanticLabel});
  final Widget child;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  State<TapScale> createState() => _TapScaleState();
}

class _TapScaleState extends State<TapScale> {
  bool _down = false;
  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: widget.semanticLabel,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) => setState(() => _down = true),
          onTapCancel: () => setState(() => _down = false),
          onTapUp: (_) => setState(() => _down = false),
          onTap: widget.onTap,
          child: AnimatedScale(
            scale: _down ? .98 : 1,
            duration: const Duration(milliseconds: 90),
            child: widget.child,
          ),
        ),
      );
}

/// 44 px circle icon button (back, share, search...).
class RoundButton extends StatelessWidget {
  const RoundButton({super.key, required this.icon, required this.label, this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = RemboColors.of(context);
    return TapScale(
      semanticLabel: label,
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: c.surface,
          shape: BoxShape.circle,
          border: Border.all(color: c.ink),
        ),
        child: Icon(icon, size: 22, color: c.ink),
      ),
    );
  }
}

/// Big accent button ("Import a meeting", "Open meeting"...).
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({super.key, required this.label, this.icon, this.onTap, this.quiet = false});
  final String label;
  final IconData? icon;
  final VoidCallback? onTap;
  final bool quiet;

  @override
  Widget build(BuildContext context) {
    final c = RemboColors.of(context);
    final bg = quiet ? c.bg : c.accent;
    final fg = quiet ? c.ink : c.onAccent;
    return TapScale(
      onTap: onTap,
      semanticLabel: label,
      child: Container(
        height: 54,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: onTap == null ? bg.withValues(alpha: .45) : bg,
          borderRadius: BorderRadius.circular(12),
          border: quiet ? Border.all(color: c.ink) : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[Icon(icon, size: 22, color: fg), const SizedBox(width: 9)],
            Text(label, style: archivo(16.5, weight: 650, color: fg)),
          ],
        ),
      ),
    );
  }
}

class Pill extends StatelessWidget {
  const Pill(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) {
    final c = RemboColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(99), border: Border.all(color: c.ink)),
      child: Text(text, style: archivo(13, weight: 600, color: c.ink)),
    );
  }
}

/// Round initial for a person. The colour is stable per name.
class Avatar extends StatelessWidget {
  const Avatar(this.name, {super.key, this.size = 30});
  final String? name;
  final double size;
  @override
  Widget build(BuildContext context) {
    final n = name;
    final c = RemboColors.of(context);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: c.ink)),
      child: Text(
        n == null || n.isEmpty ? '?' : n[0].toUpperCase(),
        style: archivo(size * .4, weight: 650, color: c.ink),
      ),
    );
  }
}

enum TitleMark { none, decision, task }

/// Section heading. [mark] puts the same diamond / circle in front that the
/// timeline uses for decisions / tasks, so the timeline needs no legend.
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.mark = TitleMark.none});
  final String text;
  final TitleMark mark;
  @override
  Widget build(BuildContext context) {
    final c = RemboColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 8),
      child: Row(children: [
        if (mark != TitleMark.none) ...[
          CustomPaint(size: const Size(12, 12), painter: _MarkPainter(mark, c.ink)),
          const SizedBox(width: 7),
        ],
        Text(text, style: archivo(15, weight: 650)),
      ]),
    );
  }
}

class _MarkPainter extends CustomPainter {
  _MarkPainter(this.mark, this.color);
  final TitleMark mark;
  final Color color;
  @override
  void paint(Canvas canvas, Size s) {
    if (mark == TitleMark.decision) {
      final p = Path()
        ..moveTo(6, .5)..lineTo(11.5, 6)..lineTo(6, 11.5)..lineTo(.5, 6)..close();
      canvas.drawPath(p, Paint()..color = color);
    } else {
      canvas.drawCircle(const Offset(6, 6), 4.7,
          Paint()..style = PaintingStyle.stroke..strokeWidth = 1.5..color = color);
    }
  }

  @override
  bool shouldRepaint(_MarkPainter o) => o.color != color || o.mark != mark;
}

/// A list drawn as rows: a 1 px ink rule on top, hairlines between the rows.
class RuleList extends StatelessWidget {
  const RuleList({super.key, required this.children});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(border: Border(top: BorderSide(color: RemboColors.of(context).ink))),
        child: Column(children: children),
      );
}

/// "REMB" in Michroma plus the reel drawn as the O.
class RemboLogo extends StatelessWidget {
  const RemboLogo({super.key, this.size = 17, this.color});
  final double size;
  final Color? color;
  @override
  Widget build(BuildContext context) {
    final ink = color ?? RemboColors.of(context).ink;
    return Semantics(
      label: 'Rembo',
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('REMB',
                style: TextStyle(
                    fontFamily: 'Michroma', fontSize: size, color: ink, letterSpacing: size * .02)),
            SizedBox(width: size * .06),
            CustomPaint(size: Size.square(size * .92), painter: _ReelPainter(ink, RemboColors.of(context).accent, RemboColors.of(context).bg)),
          ],
        ),
      ),
    );
  }
}

class _ReelPainter extends CustomPainter {
  _ReelPainter(this.hub, this.accent, this.bg);
  final Color hub, accent, bg;
  @override
  void paint(Canvas canvas, Size s) {
    final r = s.width / 2;
    final o = Offset(r, r);
    canvas.drawCircle(o, r, Paint()..color = accent);
    canvas.drawCircle(o, r * .62, Paint()..color = bg);
    final spoke = Paint()..color = accent;
    for (var i = 0; i < 6; i++) {
      canvas.save();
      canvas.translate(r, r);
      canvas.rotate(i * math.pi / 3);
      canvas.drawRect(Rect.fromLTWH(-r * .08, -r * .6, r * .16, r * .26), spoke);
      canvas.restore();
    }
    canvas.drawCircle(o, r * .18, Paint()..color = hub);
  }

  @override
  bool shouldRepaint(_ReelPainter old) => old.hub != hub || old.accent != accent || old.bg != bg;
}

/// Fades the page into the background behind the floating bars.
class BottomFade extends StatelessWidget {
  const BottomFade({super.key});
  @override
  Widget build(BuildContext context) {
    final bg = RemboColors.of(context).bg;
    return IgnorePointer(
      child: Container(
        height: 130,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [bg.withValues(alpha: 0), bg],
            stops: const [0, .78],
          ),
        ),
      ),
    );
  }
}
