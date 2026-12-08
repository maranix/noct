import 'package:material_ui/material_ui.dart';

/// Color tokens tuned for low-glare bedside and workspace visibility.
abstract final class NoctColors {
  static const Color background = Color(0xFF000000);
  static const Color surface = Color(0xFF0C0D10);
  static const Color primaryText = Color(0xFFEAE6DF);
  static const Color secondaryText = Color(0xFF8E8B84);
  static const Color mutedText = Color(0xFF56544F);
}

/// Dark, OLED-friendly theme for Noct.
abstract final class NoctTheme {
  static const String fontFamily = 'Fredoka';

  static ThemeData dark() {
    return .new(
      brightness: .dark,
      fontFamily: fontFamily,
      scaffoldBackgroundColor: NoctColors.background,
      colorScheme: const .dark(
        surface: NoctColors.surface,
        onSurface: NoctColors.primaryText,
        primary: NoctColors.primaryText,
        secondary: NoctColors.secondaryText,
      ),
      textTheme: const .new(
        displayLarge: .new(
          color: NoctColors.primaryText,
          fontWeight: .w700,
          letterSpacing: -2.0,
          height: 1.0,
          fontFeatures: [.tabularFigures()],
          fontVariations: [.weight(700)],
        ),
        titleLarge: .new(
          color: NoctColors.secondaryText,
          fontWeight: .w600,
          letterSpacing: 1.2,
          fontVariations: [.weight(600)],
        ),
        labelLarge: .new(
          color: NoctColors.mutedText,
          fontWeight: .w600,
          letterSpacing: 2.0,
          fontVariations: [.weight(600)],
        ),
      ),
    );
  }
}
