import 'package:material_ui/material_ui.dart';

/// Colour and type tokens for Tarn. Keep every colour here so screens never
/// hard-code a value.
abstract final class TarnColors {
  static const background = Color(0xFFF6F7F2);
  static const text = Color(0xFF17211C);
  static const secondary = Color(0xFF55615A);
  static const primary = Color(0xFF1F6B52);
  static const dark = Color(0xFF0F1715);
  static const darkRaised = Color(0xFF1B2A25);
  static const offWhite = Color(0xFFF3F1E8);
  static const surface = Color(0xFFFFFFFF);
  static const line = Color(0x1A17211C);
}

/// Serif heading style (Fraunces).
TextStyle heading(
  double size, {
  Color color = TarnColors.text,
  double weight = 500,
}) {
  return TextStyle(
    fontFamily: 'Fraunces',
    fontSize: size,
    height: 1.12,
    letterSpacing: -0.3,
    color: color,
    fontVariations: [
      FontVariation('wght', weight),
      const FontVariation('opsz', 72),
    ],
  );
}

/// Sans body style (Inter).
TextStyle body(
  double size, {
  Color color = TarnColors.text,
  double weight = 400,
  double height = 1.4,
}) {
  return TextStyle(
    fontFamily: 'Inter',
    fontSize: size,
    height: height,
    color: color,
    fontVariations: [FontVariation('wght', weight)],
  );
}

ThemeData tarnTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: TarnColors.primary,
    primary: TarnColors.primary,
    surface: TarnColors.background,
    onSurface: TarnColors.text,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: TarnColors.background,
    fontFamily: 'Inter',
    splashFactory: InkSparkle.splashFactory,
  );
}
