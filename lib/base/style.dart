// BASE · Style
// Single source of colors, sizes, radii, spacing and typography.
// Blocks read from here with `Style.of(context)`. If there is no `Style`
// above in the tree, the default light style is used, so a block
// works on its own, without depending on anything else.

import 'package:flutter/widgets.dart';

/// Available accent colors (light and dark variants).
class AccentPreset {
  const AccentPreset(this.id, this.name, this.light, this.dark) : picked = null;

  /// Free color. If it is almost the same as the surface of a theme, it is
  /// adjusted a little in that theme so it stays visible.
  AccentPreset.custom(Color color)
      : id = 'custom',
        name = 'Custom color',
        picked = color,
        light = _visible(color, StyleData.light().surface, const Color(0xFF000000)),
        dark = _visible(color, StyleData.dark().surface, const Color(0xFFFFFFFF));

  final String id;
  final String name;
  final Color light;
  final Color dark;

  /// The exact color chosen by the user; null in the presets.
  final Color? picked;

  Color resolve(Brightness b) => b == Brightness.dark ? dark : light;

  static const blue = AccentPreset('blue', 'Blue', Color(0xFF007AFF), Color(0xFF0A84FF));
  static const pink = AccentPreset('pink', 'Pink', Color(0xFFFF2D55), Color(0xFFFF375F));
  static const green = AccentPreset('green', 'Green', Color(0xFF28A745), Color(0xFF30D158));
  static const orange = AccentPreset('orange', 'Orange', Color(0xFFF57C00), Color(0xFFFF9F0A));
  static const purple = AccentPreset('purple', 'Purple', Color(0xFFAF52DE), Color(0xFFBF5AF2));

  static const mono = AccentPreset('mono', 'Monochrome', Color(0xFF111113), Color(0xFFF5F5F7));

  static const all = [blue, pink, green, orange, purple, mono];

  static Color _visible(Color color, Color surface, Color toward) {
    var result = color;
    for (var t = 0.02; _contrast(result, surface) < 1.5 && t <= 1; t += 0.02) {
      result = Color.lerp(color, toward, t)!;
    }
    return result;
  }

  static double _contrast(Color a, Color b) {
    final x = a.computeLuminance() + 0.05;
    final y = b.computeLuminance() + 0.05;
    return x > y ? x / y : y / x;
  }
}

@immutable
class StyleData {
  const StyleData({
    required this.brightness,
    required this.bg,
    required this.fg,
    required this.muted,
    required this.surface,
    required this.line,
    required this.track,
    required this.accent,
    this.highContrast = false,
    this.fontFamily,
  });

  factory StyleData.light({Color accent = const Color(0xFF007AFF), bool highContrast = false}) => StyleData(
        brightness: Brightness.light,
        bg: const Color(0xFFFFFFFF),
        fg: const Color(0xFF111113),
        muted: const Color(0xFF6C6C72),
        surface: const Color(0xFFF2F2F7),
        line: highContrast ? const Color(0xFF111113) : const Color(0x0F000000),
        track: const Color(0x14000000),
        accent: accent,
        highContrast: highContrast,
      );

  factory StyleData.dark({Color accent = const Color(0xFF0A84FF), bool highContrast = false}) => StyleData(
        brightness: Brightness.dark,
        bg: const Color(0xFF000000),
        fg: const Color(0xFFF5F5F7),
        muted: const Color(0xFF98989F),
        surface: const Color(0xFF1C1C1E),
        line: highContrast ? const Color(0xFFF5F5F7) : const Color(0x14FFFFFF),
        track: const Color(0x24FFFFFF),
        accent: accent,
        highContrast: highContrast,
      );

  // ---- Colors ----
  final Brightness brightness;
  final Color bg;
  final Color fg;
  final Color muted;
  final Color surface;
  final Color line;
  final Color track;
  final Color accent;

  /// The thin line uses the text color ("Increase Contrast" in the system).
  final bool highContrast;
  final String? fontFamily;

  bool get isDark => brightness == Brightness.dark;

  /// Text and icons on the accent color: black or white depending on contrast.
  Color get onAccent => accent.computeLuminance() > 0.32 ? const Color(0xFF111113) : const Color(0xFFFFFFFF);

  /// Soft fill for "active" states without the accent color.
  Color get soft => isDark ? const Color(0x24FFFFFF) : const Color(0x12000000);

  // ---- Sizes ----
  double get tap => 44; // minimum touch target
  double get rSmall => 12;
  double get rMedium => 20;
  double get rLarge => 26;
  double get rPill => 999;

  // ---- Spacing ----
  double get s1 => 4;
  double get s2 => 8;
  double get s3 => 12;
  double get s4 => 16;
  double get s5 => 24;
  double get s6 => 32;

  // ---- Typography ----
  TextStyle get largeTitle => TextStyle(fontFamily: fontFamily, fontSize: 34, fontWeight: FontWeight.w700, letterSpacing: -0.6, color: fg, height: 1.15);
  TextStyle get title => TextStyle(fontFamily: fontFamily, fontSize: 26, fontWeight: FontWeight.w700, letterSpacing: -0.4, color: fg, height: 1.15);
  TextStyle get body => TextStyle(fontFamily: fontFamily, fontSize: 16, fontWeight: FontWeight.w400, color: fg, height: 1.3);
  TextStyle get bodyStrong => body.copyWith(fontWeight: FontWeight.w600);
  TextStyle get label => TextStyle(fontFamily: fontFamily, fontSize: 14, fontWeight: FontWeight.w600, color: fg);
  TextStyle get section => TextStyle(fontFamily: fontFamily, fontSize: 13, fontWeight: FontWeight.w600, color: muted);
  TextStyle get caption => TextStyle(fontFamily: fontFamily, fontSize: 13, fontWeight: FontWeight.w400, color: muted, height: 1.3);

  StyleData copyWith({Brightness? brightness, Color? accent, String? fontFamily}) {
    if (brightness != null && brightness != this.brightness) {
      final base = brightness == Brightness.dark ? StyleData.dark(accent: accent ?? this.accent, highContrast: highContrast) : StyleData.light(accent: accent ?? this.accent, highContrast: highContrast);
      return base.copyWith(fontFamily: fontFamily ?? this.fontFamily);
    }
    return StyleData(
      brightness: this.brightness,
      bg: bg,
      fg: fg,
      muted: muted,
      surface: surface,
      line: line,
      track: track,
      accent: accent ?? this.accent,
      highContrast: highContrast,
      fontFamily: fontFamily ?? this.fontFamily,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is StyleData && other.brightness == brightness && other.accent == accent && other.highContrast == highContrast && other.fontFamily == fontFamily;

  @override
  int get hashCode => Object.hash(brightness, accent, highContrast, fontFamily);
}

/// Duration of an animation: zero when the system asks to reduce motion.
Duration motion(BuildContext context, int milliseconds) =>
    (MediaQuery.maybeDisableAnimationsOf(context) ?? false) ? Duration.zero : Duration(milliseconds: milliseconds);

/// Makes a style available to everything below it.
class Style extends InheritedWidget {
  const Style({super.key, required this.data, required super.child});

  final StyleData data;

  static StyleData of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<Style>()?.data ?? StyleData.light();

  @override
  bool updateShouldNotify(Style oldWidget) => oldWidget.data != data;
}
