import 'package:material_ui/material_ui.dart';

/// "Majlis" palette: warm paper, deep council green, ink, and a little gold.
@immutable
class Palette extends ThemeExtension<Palette> {
  const Palette({
    required this.canvas,
    required this.surface,
    required this.sunk,
    required this.line,
    required this.ink,
    required this.inkSoft,
    required this.inkFaint,
    required this.brand,
    required this.brandDeep,
    required this.brandWash,
    required this.gold,
    required this.goldWash,
    required this.rose,
    required this.roseWash,
    required this.sky,
    required this.skyWash,
    required this.shadow,
    required this.isDark,
  });

  final Color canvas, surface, sunk, line, ink, inkSoft, inkFaint;
  final Color brand, brandDeep, brandWash, gold, goldWash, rose, roseWash, sky, skyWash, shadow;
  final bool isDark;

  static const light = Palette(
    canvas: Color(0xFFF5F3EC),
    surface: Color(0xFFFFFFFF),
    sunk: Color(0xFFEDEAE1),
    line: Color(0xFFE3DED2),
    ink: Color(0xFF17221C),
    inkSoft: Color(0xFF5B6861),
    inkFaint: Color(0xFF9AA39D),
    brand: Color(0xFF13945A),
    brandDeep: Color(0xFF0B6A40),
    brandWash: Color(0xFFE2F1E7),
    gold: Color(0xFFC08A1E),
    goldWash: Color(0xFFF6EACD),
    rose: Color(0xFFC2503B),
    roseWash: Color(0xFFF7E1DA),
    sky: Color(0xFF3A76AB),
    skyWash: Color(0xFFE0EBF5),
    shadow: Color(0xFF2B2A1E),
    isDark: false,
  );

  static const dark = Palette(
    canvas: Color(0xFF0E1311),
    surface: Color(0xFF161C19),
    sunk: Color(0xFF1D2521),
    line: Color(0xFF28322D),
    ink: Color(0xFFEBEFE9),
    inkSoft: Color(0xFFA6B1AA),
    inkFaint: Color(0xFF6C7871),
    brand: Color(0xFF3CC383),
    brandDeep: Color(0xFF2AA56B),
    brandWash: Color(0xFF16362A),
    gold: Color(0xFFE1B04A),
    goldWash: Color(0xFF382D16),
    rose: Color(0xFFE47B64),
    roseWash: Color(0xFF3A1F19),
    sky: Color(0xFF7BAAD7),
    skyWash: Color(0xFF172838),
    shadow: Color(0xFF000000),
    isDark: true,
  );

  /// A calm colour picked from a name, for avatars without a photo.
  Color tintFor(String seed) {
    const hues = [152.0, 38.0, 205.0, 12.0, 268.0, 180.0, 95.0, 330.0];
    var h = 0;
    for (final c in seed.codeUnits) {
      h = (h * 31 + c) & 0x7fffffff;
    }
    final hue = hues[h % hues.length];
    return HSLColor.fromAHSL(1, hue, isDark ? .32 : .38, isDark ? .34 : .86).toColor();
  }

  Color inkOn(Color tint) => HSLColor.fromColor(tint).withLightness(isDark ? .86 : .30).toColor();

  @override
  Palette copyWith() => this;

  @override
  Palette lerp(Palette? other, double t) {
    if (other == null) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return Palette(
      canvas: l(canvas, other.canvas),
      surface: l(surface, other.surface),
      sunk: l(sunk, other.sunk),
      line: l(line, other.line),
      ink: l(ink, other.ink),
      inkSoft: l(inkSoft, other.inkSoft),
      inkFaint: l(inkFaint, other.inkFaint),
      brand: l(brand, other.brand),
      brandDeep: l(brandDeep, other.brandDeep),
      brandWash: l(brandWash, other.brandWash),
      gold: l(gold, other.gold),
      goldWash: l(goldWash, other.goldWash),
      rose: l(rose, other.rose),
      roseWash: l(roseWash, other.roseWash),
      sky: l(sky, other.sky),
      skyWash: l(skyWash, other.skyWash),
      shadow: l(shadow, other.shadow),
      isDark: t < .5 ? isDark : other.isDark,
    );
  }
}

extension PaletteX on BuildContext {
  Palette get pal => Theme.of(this).extension<Palette>()!;
  TextTheme get type => Theme.of(this).textTheme;
}
