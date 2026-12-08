// BASE · Estilo
// Única fuente de colores, tamaños, radios, espacios y tipografía.
// Los bloques leen de aquí con `Style.of(context)`. Si no hay un `Style`
// arriba en el árbol, se usa el estilo claro por defecto, así un bloque
// funciona solo, sin depender de nada más.

import 'package:flutter/widgets.dart';

/// Colores principales disponibles (variante clara y oscura).
class AccentPreset {
  const AccentPreset(this.id, this.name, this.light, this.dark);

  final String id;
  final String name;
  final Color light;
  final Color dark;

  Color resolve(Brightness b) => b == Brightness.dark ? dark : light;

  static const blue = AccentPreset('blue', 'Azul', Color(0xFF007AFF), Color(0xFF0A84FF));
  static const pink = AccentPreset('pink', 'Rosa', Color(0xFFFF2D55), Color(0xFFFF375F));
  static const green = AccentPreset('green', 'Verde', Color(0xFF28A745), Color(0xFF30D158));
  static const orange = AccentPreset('orange', 'Naranja', Color(0xFFF57C00), Color(0xFFFF9F0A));
  static const purple = AccentPreset('purple', 'Morado', Color(0xFFAF52DE), Color(0xFFBF5AF2));

  static const all = [blue, pink, green, orange, purple];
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
    this.fontFamily,
  });

  factory StyleData.light({Color accent = const Color(0xFF007AFF)}) => StyleData(
        brightness: Brightness.light,
        bg: const Color(0xFFFFFFFF),
        fg: const Color(0xFF111113),
        muted: const Color(0xFF6C6C72),
        surface: const Color(0xFFF2F2F7),
        line: const Color(0x0F000000),
        track: const Color(0x14000000),
        accent: accent,
      );

  factory StyleData.dark({Color accent = const Color(0xFF0A84FF)}) => StyleData(
        brightness: Brightness.dark,
        bg: const Color(0xFF000000),
        fg: const Color(0xFFF5F5F7),
        muted: const Color(0xFF98989F),
        surface: const Color(0xFF1C1C1E),
        line: const Color(0x14FFFFFF),
        track: const Color(0x24FFFFFF),
        accent: accent,
      );

  // ---- Colores ----
  final Brightness brightness;
  final Color bg;
  final Color fg;
  final Color muted;
  final Color surface;
  final Color line;
  final Color track;
  final Color accent;
  final String? fontFamily;

  bool get isDark => brightness == Brightness.dark;

  /// Texto e iconos sobre el color principal: negro o blanco según contraste.
  Color get onAccent => accent.computeLuminance() > 0.45 ? const Color(0xFF111113) : const Color(0xFFFFFFFF);

  /// Relleno suave para estados "activos" sin color principal.
  Color get soft => isDark ? const Color(0x24FFFFFF) : const Color(0x12000000);

  // ---- Tamaños ----
  double get tap => 44; // área táctil mínima
  double get rSmall => 12;
  double get rMedium => 20;
  double get rLarge => 26;
  double get rPill => 999;

  // ---- Espacios ----
  double get s1 => 4;
  double get s2 => 8;
  double get s3 => 12;
  double get s4 => 16;
  double get s5 => 24;
  double get s6 => 32;

  // ---- Tipografía ----
  TextStyle get largeTitle => TextStyle(fontFamily: fontFamily, fontSize: 34, fontWeight: FontWeight.w700, letterSpacing: -0.6, color: fg, height: 1.15);
  TextStyle get title => TextStyle(fontFamily: fontFamily, fontSize: 26, fontWeight: FontWeight.w700, letterSpacing: -0.4, color: fg, height: 1.15);
  TextStyle get body => TextStyle(fontFamily: fontFamily, fontSize: 16, fontWeight: FontWeight.w400, color: fg, height: 1.3);
  TextStyle get bodyStrong => body.copyWith(fontWeight: FontWeight.w600);
  TextStyle get label => TextStyle(fontFamily: fontFamily, fontSize: 14, fontWeight: FontWeight.w600, color: fg);
  TextStyle get section => TextStyle(fontFamily: fontFamily, fontSize: 13, fontWeight: FontWeight.w600, color: muted);
  TextStyle get caption => TextStyle(fontFamily: fontFamily, fontSize: 13, fontWeight: FontWeight.w400, color: muted, height: 1.3);

  StyleData copyWith({Brightness? brightness, Color? accent, String? fontFamily}) {
    if (brightness != null && brightness != this.brightness) {
      final base = brightness == Brightness.dark ? StyleData.dark(accent: accent ?? this.accent) : StyleData.light(accent: accent ?? this.accent);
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
      fontFamily: fontFamily ?? this.fontFamily,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is StyleData && other.brightness == brightness && other.accent == accent && other.fontFamily == fontFamily;

  @override
  int get hashCode => Object.hash(brightness, accent, fontFamily);
}

/// Pone un estilo a disposición de todo lo que esté debajo.
class Style extends InheritedWidget {
  const Style({super.key, required this.data, required super.child});

  final StyleData data;

  static StyleData of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<Style>()?.data ?? StyleData.light();

  @override
  bool updateShouldNotify(Style oldWidget) => oldWidget.data != data;
}
