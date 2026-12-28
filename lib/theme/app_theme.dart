import 'package:material_ui/material_ui.dart';

class FlatLensColors {
  // Light: Drafting Paper
  static const Color lightBg = Color(0xFFF6F5F0);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightBorder = Color(0xFFE4E2DA);
  static const Color lightInk = Color(0xFF16181A);
  static const Color lightMuted = Color(0xFF646A70);
  static const Color lightAmber = Color(0xFFD9822B);
  static const Color lightTeal = Color(0xFF1F7A6E);
  static const Color lightTerra = Color(0xFFC84B31);

  // Dark: Carbon Studio
  static const Color darkBg = Color(0xFF111315);
  static const Color darkCard = Color(0xFF1A1D21);
  static const Color darkBorder = Color(0xFF2A2F36);
  static const Color darkInk = Color(0xFFF1F0EA);
  static const Color darkMuted = Color(0xFF9BA1A6);
  static const Color darkAmber = Color(0xFFF2A649);
  static const Color darkTeal = Color(0xFF35B09E);
  static const Color darkTerra = Color(0xFFE06348);

  static Color amberOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkAmber : lightAmber;

  static Color tealOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkTeal : lightTeal;

  static Color terraOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkTerra : lightTerra;

  static Color borderOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkBorder : lightBorder;

  static Color mutedOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkMuted : lightMuted;

  static Color cardOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkCard : lightCard;

  static Color scoreColor(BuildContext context, double score) {
    if (score >= 75) return tealOf(context);
    if (score >= 50) return amberOf(context);
    return terraOf(context);
  }
}

class AppTheme {
  static const List<FontFeature> tabularFeatures = <FontFeature>[
    FontFeature.tabularFigures(),
  ];

  static TextStyle metricStyle(
    BuildContext context, {
    double fontSize = 22,
    FontWeight fontWeight = FontWeight.w700,
    Color? color,
  }) {
    return TextStyle(
      fontSize: fontSize,
      fontWeight: fontWeight,
      letterSpacing: -0.5,
      color: color ?? Theme.of(context).colorScheme.onSurface,
      fontFeatures: tabularFeatures,
    );
  }

  static ThemeData light() {
    const scheme = ColorScheme.light(
      primary: FlatLensColors.lightTeal,
      onPrimary: Colors.white,
      secondary: FlatLensColors.lightAmber,
      onSecondary: Colors.white,
      error: FlatLensColors.lightTerra,
      onError: Colors.white,
      surface: FlatLensColors.lightCard,
      onSurface: FlatLensColors.lightInk,
      outline: FlatLensColors.lightBorder,
    );
    return _build(scheme, FlatLensColors.lightBg, FlatLensColors.lightBorder, FlatLensColors.lightMuted);
  }

  static ThemeData dark() {
    const scheme = ColorScheme.dark(
      primary: FlatLensColors.darkTeal,
      onPrimary: Color(0xFF0D1413),
      secondary: FlatLensColors.darkAmber,
      onSecondary: Color(0xFF1A1208),
      error: FlatLensColors.darkTerra,
      onError: Colors.white,
      surface: FlatLensColors.darkCard,
      onSurface: FlatLensColors.darkInk,
      outline: FlatLensColors.darkBorder,
    );
    return _build(scheme, FlatLensColors.darkBg, FlatLensColors.darkBorder, FlatLensColors.darkMuted);
  }

  static ThemeData _build(ColorScheme scheme, Color bg, Color border, Color muted) {
    final isDark = scheme.brightness == Brightness.dark;
    return ThemeData(
      useMaterial3: true,
      brightness: scheme.brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: bg,
      dividerColor: border,
      appBarTheme: AppBarTheme(
        backgroundColor: bg,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: scheme.onSurface,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.4,
        ),
      ),
      cardTheme: CardThemeData(
        color: scheme.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: border, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? const Color(0xFF14171A) : const Color(0xFFFAF9F6),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.primary, width: 1.5),
        ),
        labelStyle: TextStyle(color: muted, fontSize: 13),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surface,
        elevation: 0,
        indicatorColor: scheme.primary.withValues(alpha: isDark ? 0.22 : 0.14),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? scheme.primary : muted,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(color: selected ? scheme.primary : muted, size: 22);
        }),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: scheme.primary,
        inactiveTrackColor: border,
        thumbColor: scheme.primary,
        overlayColor: scheme.primary.withValues(alpha: 0.12),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          side: BorderSide(color: border, width: 1.2),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
      ),
    );
  }
}
