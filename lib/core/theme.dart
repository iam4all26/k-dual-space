import 'package:flutter/material.dart';

class KColors {
  static const Color bgTop = Color(0xFF1B0B3F);
  static const Color bgBottom = Color(0xFF07030F);
  static const Color card = Color(0xFF241247);
  static const Color cardBorder = Color(0xFF3B2478);
  static const Color violet = Color(0xFF8B5CF6);
  static const Color violetDeep = Color(0xFF7C3AED);
  static const Color violetLight = Color(0xFFA78BFA);
  static const Color gold = Color(0xFFFBBF24);
  static const Color blue = Color(0xFF38BDF8);
  static const Color danger = Color(0xFFEF4444);

  /// Environment style keys stored in environments.icon.
  static const List<String> envStyles = ['purple', 'gold', 'blue'];

  static Color forEnv(String key) {
    switch (key) {
      case 'gold':
        return gold;
      case 'blue':
        return blue;
      default:
        return violet;
    }
  }
}

class KTheme {
  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(seedColor: KColors.violet, brightness: Brightness.light);
    return _build(scheme, false);
  }

  static ThemeData dark() {
    final scheme = ColorScheme.fromSeed(seedColor: KColors.violet, brightness: Brightness.dark).copyWith(
      primary: KColors.violet,
      onPrimary: Colors.white,
      secondary: KColors.gold,
      surface: KColors.bgBottom,
      surfaceContainerHighest: KColors.card,
      outlineVariant: KColors.cardBorder,
    );
    return _build(scheme, true);
  }

  static ThemeData _build(ColorScheme scheme, bool dark) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: dark ? KColors.bgBottom : scheme.surface,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: dark ? KColors.card : scheme.surfaceContainerHighest.withValues(alpha: 0.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        margin: EdgeInsets.zero,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          side: BorderSide(color: dark ? KColors.violetLight.withValues(alpha: 0.5) : scheme.outline),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: dark ? KColors.card : scheme.surfaceContainerHighest.withValues(alpha: 0.5),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: dark ? KColors.cardBorder : scheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: dark ? KColors.cardBorder : scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: KColors.violetLight, width: 1.5),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: dark ? const Color(0xFF1E0F3D) : null,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: dark ? const Color(0xFF14082B) : null,
        indicatorColor: dark ? KColors.violet.withValues(alpha: 0.35) : null,
        labelTextStyle: WidgetStateProperty.all(const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}
