import 'package:material_ui/material_ui.dart';

/// Every colour of the design lives here, once, for light and dark.
/// A [ThemeExtension] lets us attach our own colours to Flutter's [ThemeData]
/// and read them anywhere with `RemboColors.of(context)`.
@immutable
class RemboColors extends ThemeExtension<RemboColors> {
  const RemboColors({
    required this.bg,
    required this.surface,
    required this.sunk,
    required this.ink,
    required this.ink2,
    required this.line,
    required this.accent,
    required this.onAccent,
    required this.tint,
    required this.ok,
    required this.nav,
    required this.player,
    required this.hair,
    required this.tech,
    required this.grid,
    required this.sw1,
    required this.sw2,
  });

  /// bg/surface = paper, ink = text and 1 px outlines, ink2 = secondary text,
  /// hair = hairlines between rows, tech = measuring marks in the drawings,
  /// grid = faint drawing grid, accent = red, the only interface colour.
  /// (line is kept as a name for hairlines.)
  final Color bg, surface, sunk, ink, ink2, line, accent, onAccent, tint, ok, nav, player, hair, tech, grid, sw1, sw2;

  /// sw1 = blue marker block behind cassettes, sw2 = yellow one behind Rembo.
  /// They only appear in the drawings, never on controls.

  static const light = RemboColors(
    bg: Color(0xFFFDFAF3),
    surface: Color(0xFFFDFAF3),
    sunk: Color(0xFFF0EADD),
    ink: Color(0xFF26262A),
    ink2: Color(0xFF605C56),
    line: Color(0xFFDDD6C8),
    accent: Color(0xFFC93F20),
    onAccent: Color(0xFFFFFDF6),
    tint: Color(0xFFF0EADD),
    ok: Color(0xFF26262A),
    nav: Color(0xFFFDFAF3),
    player: Color(0xFFFDFAF3),
    hair: Color(0xFFDDD6C8),
    tech: Color(0xFFA39B8C),
    grid: Color(0xFFF0EADD),
    sw1: Color(0xFF6F9DA8),
    sw2: Color(0xFFEEC06A),
  );

  static const dark = RemboColors(
    bg: Color(0xFF18181A),
    surface: Color(0xFF18181A),
    sunk: Color(0xFF222224),
    ink: Color(0xFFF1EADD),
    ink2: Color(0xFFB3ACA0),
    line: Color(0xFF3D3B39),
    accent: Color(0xFFEE7049),
    onAccent: Color(0xFF18181A),
    tint: Color(0xFF222224),
    ok: Color(0xFFF1EADD),
    nav: Color(0xFF18181A),
    player: Color(0xFF18181A),
    hair: Color(0xFF3D3B39),
    tech: Color(0xFF7D776D),
    grid: Color(0xFF222224),
    sw1: Color(0xFF24515F),
    sw2: Color(0xFF8D6527),
  );

  static RemboColors of(BuildContext context) =>
      Theme.of(context).extension<RemboColors>()!;

  @override
  RemboColors copyWith() => this;

  @override
  RemboColors lerp(RemboColors? other, double t) {
    if (other == null) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return RemboColors(
      bg: l(bg, other.bg),
      surface: l(surface, other.surface),
      sunk: l(sunk, other.sunk),
      ink: l(ink, other.ink),
      ink2: l(ink2, other.ink2),
      line: l(line, other.line),
      accent: l(accent, other.accent),
      onAccent: l(onAccent, other.onAccent),
      tint: l(tint, other.tint),
      ok: l(ok, other.ok),
      nav: l(nav, other.nav),
      player: l(player, other.player),
      hair: l(hair, other.hair),
      tech: l(tech, other.tech),
      grid: l(grid, other.grid),
      sw1: l(sw1, other.sw1),
      sw2: l(sw2, other.sw2),
    );
  }
}


/// Archivo is a variable font: one file, with weight (wght) and width (wdth)
/// axes. This helper builds a [TextStyle] picking a point on both axes.
TextStyle archivo(
  double size, {
  double weight = 400,
  double width = 100,
  Color? color,
  double? height,
  double? letterSpacing,
}) =>
    TextStyle(
      fontFamily: 'Archivo',
      fontFamilyFallback: const ['NotoSansArabic'], // Archivo has no Arabic letters
      fontSize: size,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
      fontVariations: [FontVariation('wght', weight), FontVariation('wdth', width)],
    );

ThemeData buildTheme(Brightness b) {
  final c = b == Brightness.light ? RemboColors.light : RemboColors.dark;
  final base = ThemeData(
    brightness: b,
    useMaterial3: true,
    scaffoldBackgroundColor: c.bg,
    canvasColor: c.bg,
    splashFactory: NoSplash.splashFactory,
    highlightColor: const Color(0x00000000),
    colorScheme: ColorScheme.fromSeed(
      seedColor: c.accent,
      brightness: b,
    ).copyWith(
      primary: c.accent,
      onPrimary: c.onAccent,
      surface: c.surface,
      onSurface: c.ink,
    ),
    fontFamily: 'Archivo',
    fontFamilyFallback: const ['NotoSansArabic'],
    extensions: [c],
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(bodyColor: c.ink, displayColor: c.ink),
  );
}
