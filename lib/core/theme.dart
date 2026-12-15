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

  static const Color gloss = Color(0xFFFFFFFF);

  /// 50 environment colours. Keys are stored in environments.icon.
  /// 'purple', 'gold' and 'blue' are the original three and keep working.
  static const List<EnvColor> envPalette = [
    EnvColor('purple', Color(0xFF8B5CF6)),
    EnvColor('gold', Color(0xFFFBBF24)),
    EnvColor('blue', Color(0xFF38BDF8)),
    EnvColor('rose', Color(0xFFF43F5E)),
    EnvColor('pink', Color(0xFFEC4899)),
    EnvColor('fuchsia', Color(0xFFD946EF)),
    EnvColor('magenta', Color(0xFFC026D3)),
    EnvColor('red', Color(0xFFEF4444)),
    EnvColor('crimson', Color(0xFFDC2626)),
    EnvColor('orange', Color(0xFFF97316)),
    EnvColor('amber', Color(0xFFF59E0B)),
    EnvColor('yellow', Color(0xFFEAB308)),
    EnvColor('lime', Color(0xFF84CC16)),
    EnvColor('green', Color(0xFF22C55E)),
    EnvColor('emerald', Color(0xFF10B981)),
    EnvColor('teal', Color(0xFF14B8A6)),
    EnvColor('cyan', Color(0xFF06B6D4)),
    EnvColor('sky', Color(0xFF0EA5E9)),
    EnvColor('azure', Color(0xFF3B82F6)),
    EnvColor('indigo', Color(0xFF6366F1)),
    EnvColor('violet2', Color(0xFF7C3AED)),
    EnvColor('plum', Color(0xFFA21CAF)),
    EnvColor('coral', Color(0xFFFB7185)),
    EnvColor('peach', Color(0xFFFDBA74)),
    EnvColor('mint', Color(0xFF6EE7B7)),
    EnvColor('aqua', Color(0xFF5EEAD4)),
    EnvColor('ice', Color(0xFF7DD3FC)),
    EnvColor('lavender', Color(0xFFC4B5FD)),
    EnvColor('orchid', Color(0xFFE879F9)),
    EnvColor('blush', Color(0xFFF9A8D4)),
    EnvColor('salmon', Color(0xFFFCA5A5)),
    EnvColor('tangerine', Color(0xFFFB923C)),
    EnvColor('honey', Color(0xFFFCD34D)),
    EnvColor('chartreuse', Color(0xFFBEF264)),
    EnvColor('jade', Color(0xFF34D399)),
    EnvColor('forest', Color(0xFF16A34A)),
    EnvColor('ocean', Color(0xFF0369A1)),
    EnvColor('navy', Color(0xFF1D4ED8)),
    EnvColor('royal', Color(0xFF4338CA)),
    EnvColor('grape', Color(0xFF7E22CE)),
    EnvColor('berry', Color(0xFFBE185D)),
    EnvColor('wine', Color(0xFF9F1239)),
    EnvColor('rust', Color(0xFFC2410C)),
    EnvColor('bronze', Color(0xFFB45309)),
    EnvColor('olive', Color(0xFF65A30D)),
    EnvColor('turquoise', Color(0xFF2DD4BF)),
    EnvColor('steel', Color(0xFF64748B)),
    EnvColor('slate', Color(0xFF94A3B8)),
    EnvColor('silver', Color(0xFFCBD5E1)),
    EnvColor('sunset', Color(0xFFFF7849)),
  ];

  static final List<String> envStyles = [for (final c in envPalette) c.key];

  static Color forEnv(String key) {
    for (final c in envPalette) {
      if (c.key == key) return c.color;
    }
    return violet;
  }
}

class EnvColor {
  const EnvColor(this.key, this.color);

  final String key;
  final Color color;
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
