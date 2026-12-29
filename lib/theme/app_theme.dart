import 'package:material_ui/material_ui.dart';

/// Two drawing sheets: tracing paper by day, blueprint by night. Yellow is kept
/// for one thing only, the sun.
class FlatLensColors {
  static const Color paper = Color(0xFFEAF0F2);
  static const Color sheet = Color(0xFFFFFFFF);
  static const Color line = Color(0xFFC9D5DB);
  static const Color ink = Color(0xFF10283A);
  static const Color muted = Color(0xFF4F6575);
  static const Color primary = Color(0xFF1B5480);
  static const Color sun = Color(0xFFF5B52E);
  static const Color sunText = Color(0xFF7A5000);
  static const Color good = Color(0xFF1F6F54);
  static const Color bad = Color(0xFFB23A26);

  static const Color printPaper = Color(0xFF0D2B45);
  static const Color printSheet = Color(0xFF143A5A);
  static const Color printLine = Color(0xFF2F5878);
  static const Color printInk = Color(0xFFF2F8FC);
  static const Color printMuted = Color(0xFFA9C4D8);
  static const Color printPrimary = Color(0xFF8CC8F2);
  static const Color printSun = Color(0xFFFFC94A);
  static const Color printSunText = Color(0xFFFFD36B);
  static const Color printGood = Color(0xFF7FD6AE);
  static const Color printBad = Color(0xFFFF9D87);

  static bool _dark(BuildContext context) => Theme.of(context).brightness == Brightness.dark;

  /// Fill colour for the sun; use [sunTextOf] for text.
  static Color sunOf(BuildContext context) => _dark(context) ? printSun : sun;
  static Color sunTextOf(BuildContext context) => _dark(context) ? printSunText : sunText;
  static Color primaryOf(BuildContext context) => _dark(context) ? printPrimary : primary;
  static Color goodOf(BuildContext context) => _dark(context) ? printGood : good;
  static Color badOf(BuildContext context) => _dark(context) ? printBad : bad;
  static Color lineOf(BuildContext context) => _dark(context) ? printLine : line;
  static Color mutedOf(BuildContext context) => _dark(context) ? printMuted : muted;
  static Color sheetOf(BuildContext context) => _dark(context) ? printSheet : sheet;
  static Color paperOf(BuildContext context) => _dark(context) ? printPaper : paper;
  static Color inkOf(BuildContext context) => _dark(context) ? printInk : ink;

  static Color scoreColor(BuildContext context, double? score) {
    if (score == null) return mutedOf(context);
    if (score >= 75) return goodOf(context);
    if (score >= 50) return sunTextOf(context);
    return badOf(context);
  }

  static Color noiseColor(BuildContext context, double? db) {
    if (db == null) return mutedOf(context);
    if (db < 42) return goodOf(context);
    if (db < 60) return sunTextOf(context);
    return badOf(context);
  }
}

class AppTheme {
  static const String fontFamily = 'Archivo';

  static const List<FontFeature> tabularFeatures = <FontFeature>[
    FontFeature.tabularFigures(),
  ];

  /// Measured figures: heavy, tight and aligned in columns.
  static TextStyle metricStyle(
    BuildContext context, {
    double fontSize = 22,
    FontWeight fontWeight = FontWeight.w700,
    Color? color,
  }) {
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: fontSize,
      fontWeight: fontWeight,
      height: 1.1,
      letterSpacing: fontSize >= 28 ? -1.0 : -0.3,
      color: color ?? FlatLensColors.inkOf(context),
      fontFeatures: tabularFeatures,
    );
  }

  static ThemeData light() => _build(
        const ColorScheme.light(
          primary: FlatLensColors.primary,
          onPrimary: Colors.white,
          primaryContainer: Color(0xFFD5E6F2),
          onPrimaryContainer: FlatLensColors.ink,
          secondary: FlatLensColors.primary,
          onSecondary: Colors.white,
          secondaryContainer: Color(0xFFD5E6F2),
          onSecondaryContainer: FlatLensColors.ink,
          error: FlatLensColors.bad,
          onError: Colors.white,
          surface: FlatLensColors.sheet,
          onSurface: FlatLensColors.ink,
          onSurfaceVariant: FlatLensColors.muted,
          outline: FlatLensColors.muted,
          outlineVariant: FlatLensColors.line,
        ),
        paper: FlatLensColors.paper,
        line: FlatLensColors.line,
        muted: FlatLensColors.muted,
      );

  static ThemeData dark() => _build(
        const ColorScheme.dark(
          primary: FlatLensColors.printPrimary,
          onPrimary: FlatLensColors.printPaper,
          primaryContainer: Color(0xFF25557C),
          onPrimaryContainer: FlatLensColors.printInk,
          secondary: FlatLensColors.printPrimary,
          onSecondary: FlatLensColors.printPaper,
          secondaryContainer: Color(0xFF25557C),
          onSecondaryContainer: FlatLensColors.printInk,
          error: FlatLensColors.printBad,
          onError: FlatLensColors.printPaper,
          surface: FlatLensColors.printSheet,
          onSurface: FlatLensColors.printInk,
          onSurfaceVariant: FlatLensColors.printMuted,
          outline: FlatLensColors.printMuted,
          outlineVariant: FlatLensColors.printLine,
        ),
        paper: FlatLensColors.printPaper,
        line: FlatLensColors.printLine,
        muted: FlatLensColors.printMuted,
      );

  static ThemeData _build(
    ColorScheme scheme, {
    required Color paper,
    required Color line,
    required Color muted,
  }) {
    final buttonShape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(8));
    OutlineInputBorder field(Color color, [double width = 1]) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: BorderSide(color: color, width: width),
        );

    return ThemeData(
      useMaterial3: true,
      fontFamily: fontFamily,
      brightness: scheme.brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: paper,
      dividerColor: line,
      dividerTheme: DividerThemeData(color: line, space: 1, thickness: 1),
      appBarTheme: AppBarTheme(
        backgroundColor: paper,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: fontFamily,
          color: scheme.onSurface,
          fontSize: 21,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.4,
        ),
      ),
      cardTheme: CardThemeData(
        color: scheme.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
          side: BorderSide(color: line),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: scheme.surface,
        selectedColor: scheme.primary,
        checkmarkColor: scheme.onPrimary,
        showCheckmark: false,
        side: BorderSide(color: line),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        // Chips resolve the colour by state, but not a whole stateful style.
        labelStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
          color: WidgetStateColor.resolveWith(
            (states) =>
                states.contains(WidgetState.selected) ? scheme.onPrimary : scheme.onSurface,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        border: field(line),
        enabledBorder: field(line),
        focusedBorder: field(scheme.primary, 2),
        labelStyle: TextStyle(color: muted, fontSize: 14),
        hintStyle: TextStyle(color: muted, fontSize: 14),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surface,
        elevation: 0,
        height: 68,
        indicatorColor: scheme.primaryContainer,
        indicatorShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontFamily: fontFamily,
            fontSize: 12.5,
            fontWeight:
                states.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w500,
            color: states.contains(WidgetState.selected) ? scheme.onSurface : muted,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected) ? scheme.onPrimaryContainer : muted,
            size: 23,
          ),
        ),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: scheme.onSurface,
        unselectedLabelColor: muted,
        indicatorColor: scheme.primary,
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: line,
        labelStyle: const TextStyle(
          fontFamily: fontFamily,
          fontSize: 14,
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelStyle: const TextStyle(
          fontFamily: fontFamily,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: scheme.primary,
        inactiveTrackColor: line,
        thumbColor: scheme.primary,
        overlayColor: scheme.primary.withValues(alpha: 0.12),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        elevation: 2,
        shape: buttonShape,
        extendedTextStyle: const TextStyle(
          fontFamily: fontFamily,
          fontWeight: FontWeight.w700,
          fontSize: 15,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 50),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          shape: buttonShape,
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontWeight: FontWeight.w700,
            fontSize: 15,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 50),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          side: BorderSide(color: scheme.outline),
          shape: buttonShape,
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          shape: buttonShape,
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontWeight: FontWeight.w700,
            fontSize: 14.5,
          ),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          minimumSize: const Size(48, 46),
          shape: buttonShape,
          side: BorderSide(color: line),
          backgroundColor: scheme.surface,
          selectedBackgroundColor: scheme.primary,
          selectedForegroundColor: scheme.onPrimary,
          foregroundColor: scheme.onSurface,
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),
      snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    );
  }
}
