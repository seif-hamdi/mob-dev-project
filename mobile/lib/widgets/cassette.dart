import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../core/theme.dart';
import '../data/models.dart';

/// The 3D-rendered cassette. With [label] set, the typed paper label is drawn
/// on top: a boxed side letter, the title and a date.
///
/// Every size inside is a fraction of the widget's width (the prototype's
/// `cqw` unit), so one cassette looks the same at 76 px or 250 px wide.
class CassetteView extends StatelessWidget {
  const CassetteView(this.color, {super.key, this.title, this.subtitle, this.side = 'A', this.shadow = false});
  final Cassette color;
  final String? title, subtitle;
  final String side;
  final bool shadow;

  @override
  Widget build(BuildContext context) {
    final img = Image.asset('assets/img/tape-${color.name}.webp', fit: BoxFit.fill, excludeFromSemantics: true);
    return AspectRatio(
      aspectRatio: 900 / 568,
      child: LayoutBuilder(builder: (context, box) {
        final u = box.maxWidth / 100; // 1% of the width
        return Stack(
          clipBehavior: Clip.none,
          children: [
            if (shadow)
              Positioned.fill(
                child: Transform.translate(
                  offset: Offset(0, u * 3),
                  child: ImageFiltered(
                    imageFilter: ui.ImageFilter.blur(sigmaX: u * 1.6, sigmaY: u * 1.6),
                    child: Opacity(
                      opacity: .28,
                      child: ColorFiltered(
                        colorFilter: const ColorFilter.mode(Color(0xFF281912), BlendMode.srcATop),
                        child: img,
                      ),
                    ),
                  ),
                ),
              ),
            Positioned.fill(child: img),
            if (title != null)
              Positioned(
                left: u * 7.5,
                right: u * 7.5,
                top: u * 7.5,
                child: _Label(u: u, side: side, title: title!, subtitle: subtitle),
              ),
          ],
        );
      }),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label({required this.u, required this.side, required this.title, this.subtitle});
  final double u;
  final String side, title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    const ink = Color(0xFF26262A);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: u * 9,
          height: u * 9,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border.all(color: ink, width: u * .5),
            borderRadius: BorderRadius.circular(u),
          ),
          child: Text(side, style: archivo(u * 6.6, weight: 600, width: 120, color: ink, height: 1)),
        ),
        SizedBox(width: u * 3),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(top: u * .6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontFamily: 'SpecialElite', fontSize: u * 6.4, height: 1.12, color: ink)),
                if (subtitle != null)
                  Padding(
                    padding: EdgeInsets.only(top: u * 1.4),
                    child: Text(subtitle!,
                        maxLines: 1,
                        style: TextStyle(
                            fontFamily: 'SpecialElite',
                            fontSize: u * 3.7,
                            height: 1,
                            color: ink.withValues(alpha: .75))),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
