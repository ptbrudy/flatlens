import 'package:material_ui/material_ui.dart';

import '../core/number_input.dart';
import 'visit.dart';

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

/// One point of the checklist. [label] is only set on points the user added;
/// built-in ones are translated from [key].
class ChecklistItem {
  const ChecklistItem({required this.key, this.label, this.visible = true});

  final String key;
  final String? label;
  final bool visible;

  bool get isCustom => label != null;

  ChecklistItem copyWith({bool? visible}) =>
      ChecklistItem(key: key, label: label, visible: visible ?? this.visible);

  Map<String, dynamic> toJson() => <String, dynamic>{
        'key': key,
        if (label != null) 'label': label,
        'visible': visible,
      };

  factory ChecklistItem.fromJson(Map<String, dynamic> json) => ChecklistItem(
        key: (json['key'] as String?) ?? '',
        label: json['label'] as String?,
        visible: (json['visible'] as bool?) ?? true,
      );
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
    this.checklist = const <ChecklistItem>[],
  });

  /// Null means follow system locale. Supported: en, es, fr, de, it, pt.
  final String? localeCode;
  final ThemeMode themeMode;
  final String currencySymbol;
  final bool useSqFt;
  final double monthlyBudget;
  final double micCalibrationOffsetDb;
  final ScoreWeights weights;

  /// Only what the user changed: hidden built-in points and their own ones.
  final List<ChecklistItem> checklist;

  List<ChecklistItem> get allChecklist {
    final byKey = <String, ChecklistItem>{for (final i in checklist) i.key: i};
    return <ChecklistItem>[
      for (final key in kChecklistKeys) byKey[key] ?? ChecklistItem(key: key),
      ...checklist.where((i) => i.isCustom),
    ];
  }

  List<ChecklistItem> get visibleChecklist => allChecklist.where((i) => i.visible).toList();

  Locale? get locale => localeCode == null ? null : Locale(localeCode!);

  static const double sqFtPerSqm = 10.7639104;

  double displayArea(double areaSqm) => useSqFt ? areaSqm * sqFtPerSqm : areaSqm;

  double fromDisplayArea(double value) => useSqFt ? value / sqFtPerSqm : value;

  String get areaUnitLabel => useSqFt ? 'sq ft' : 'm²';

  String formatArea(double areaSqm, {int decimals = 0}) =>
      '${Figures.format(displayArea(areaSqm), decimals: decimals)} $areaUnitLabel';

  String formatMoney(double amount, {int decimals = 0}) {
    final rounded = Figures.format(amount, decimals: decimals);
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
    List<ChecklistItem>? checklist,
  }) {
    return AppSettings(
      localeCode: clearLocale ? null : (localeCode ?? this.localeCode),
      themeMode: themeMode ?? this.themeMode,
      currencySymbol: currencySymbol ?? this.currencySymbol,
      useSqFt: useSqFt ?? this.useSqFt,
      monthlyBudget: monthlyBudget ?? this.monthlyBudget,
      micCalibrationOffsetDb: micCalibrationOffsetDb ?? this.micCalibrationOffsetDb,
      weights: weights ?? this.weights,
      checklist: checklist ?? this.checklist,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'localeCode': localeCode,
        'themeMode': themeMode.name,
        'currencySymbol': currencySymbol,
        'useSqFt': useSqFt,
        'monthlyBudget': monthlyBudget,
        'micCalibrationOffsetDb': micCalibrationOffsetDb,
        'weights': weights.toJson(),
        'checklist': checklist.map((i) => i.toJson()).toList(),
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    final rawWeights = json['weights'];
    return AppSettings(
      localeCode: json['localeCode'] as String?,
      themeMode: ThemeMode.values.firstWhere(
        (m) => m.name == json['themeMode'],
        orElse: () => ThemeMode.system,
      ),
      currencySymbol: (json['currencySymbol'] as String?) ?? '€',
      useSqFt: (json['useSqFt'] as bool?) ?? false,
      monthlyBudget: (json['monthlyBudget'] as num?)?.toDouble() ?? 1200,
      micCalibrationOffsetDb: (json['micCalibrationOffsetDb'] as num?)?.toDouble() ?? 0,
      weights: rawWeights is Map<String, dynamic>
          ? ScoreWeights.fromJson(rawWeights)
          : const ScoreWeights(),
      checklist: decodeJsonList(json['checklist'], ChecklistItem.fromJson),
    );
  }
}
