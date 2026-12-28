import 'package:material_ui/material_ui.dart';

class ScoreWeights {
  const ScoreWeights({
    this.light = 3.0,
    this.silence = 4.0,
    this.cost = 4.0,
    this.condition = 3.0,
    this.location = 3.0,
  });

  final double light;
  final double silence;
  final double cost;
  final double condition;
  final double location;

  double get sum => light + silence + cost + condition + location;

  ScoreWeights copyWith({
    double? light,
    double? silence,
    double? cost,
    double? condition,
    double? location,
  }) {
    return ScoreWeights(
      light: light ?? this.light,
      silence: silence ?? this.silence,
      cost: cost ?? this.cost,
      condition: condition ?? this.condition,
      location: location ?? this.location,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'light': light,
        'silence': silence,
        'cost': cost,
        'condition': condition,
        'location': location,
      };

  factory ScoreWeights.fromJson(Map<String, dynamic> json) {
    return ScoreWeights(
      light: (json['light'] as num?)?.toDouble() ?? 3.0,
      silence: (json['silence'] as num?)?.toDouble() ?? 4.0,
      cost: (json['cost'] as num?)?.toDouble() ?? 4.0,
      condition: (json['condition'] as num?)?.toDouble() ?? 3.0,
      location: (json['location'] as num?)?.toDouble() ?? 3.0,
    );
  }
}

class AppSettings {
  const AppSettings({
    this.localeCode,
    this.themeMode = ThemeMode.system,
    this.currencySymbol = '€',
    this.useSqFt = false,
    this.monthlyBudget = 1200,
    this.micCalibrationOffsetDb = 0,
    this.weights = const ScoreWeights(),
  });

  /// Null means follow system locale. Supported: en, es, fr, de, it, pt.
  final String? localeCode;
  final ThemeMode themeMode;
  final String currencySymbol;
  final bool useSqFt;
  final double monthlyBudget;
  final double micCalibrationOffsetDb;
  final ScoreWeights weights;

  Locale? get locale => localeCode == null ? null : Locale(localeCode!);

  static const double sqFtPerSqm = 10.7639104;

  double displayArea(double areaSqm) => useSqFt ? areaSqm * sqFtPerSqm : areaSqm;

  double fromDisplayArea(double value) => useSqFt ? value / sqFtPerSqm : value;

  String get areaUnitLabel => useSqFt ? 'sq ft' : 'm²';

  String formatArea(double areaSqm, {int decimals = 0}) =>
      '${displayArea(areaSqm).toStringAsFixed(decimals)} $areaUnitLabel';

  String formatMoney(double amount, {int decimals = 0}) {
    final rounded = decimals == 0 ? amount.round().toString() : amount.toStringAsFixed(decimals);
    if (currencySymbol == 'CHF') {
      return '$rounded CHF';
    }
    if (currencySymbol == '\$' || currencySymbol == '£') {
      return '$currencySymbol$rounded';
    }
    return '$rounded $currencySymbol';
  }

  AppSettings copyWith({
    String? localeCode,
    bool clearLocale = false,
    ThemeMode? themeMode,
    String? currencySymbol,
    bool? useSqFt,
    double? monthlyBudget,
    double? micCalibrationOffsetDb,
    ScoreWeights? weights,
  }) {
    return AppSettings(
      localeCode: clearLocale ? null : (localeCode ?? this.localeCode),
      themeMode: themeMode ?? this.themeMode,
      currencySymbol: currencySymbol ?? this.currencySymbol,
      useSqFt: useSqFt ?? this.useSqFt,
      monthlyBudget: monthlyBudget ?? this.monthlyBudget,
      micCalibrationOffsetDb: micCalibrationOffsetDb ?? this.micCalibrationOffsetDb,
      weights: weights ?? this.weights,
    );
  }
}
