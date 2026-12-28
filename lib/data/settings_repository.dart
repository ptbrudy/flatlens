import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_settings.dart';

class SettingsRepository {
  static const String _keyLocale = 'locale_code';
  static const String _keyTheme = 'theme_mode';
  static const String _keyCurrency = 'currency_symbol';
  static const String _keyUseSqFt = 'use_sq_ft';
  static const String _keyBudget = 'monthly_budget';
  static const String _keyMicOffset = 'mic_calibration_offset_db';
  static const String _keyWeights = 'score_weights_json';

  Future<AppSettings> load() async {
    final prefs = await SharedPreferences.getInstance();
    final localeCode = prefs.getString(_keyLocale);
    final themeName = prefs.getString(_keyTheme);
    final themeMode = ThemeMode.values.firstWhere(
      (m) => m.name == themeName,
      orElse: () => ThemeMode.system,
    );
    final weightsJson = prefs.getString(_keyWeights);
    ScoreWeights weights = const ScoreWeights();
    if (weightsJson != null) {
      try {
        final decoded = jsonDecode(weightsJson);
        if (decoded is Map<String, dynamic>) {
          weights = ScoreWeights.fromJson(decoded);
        }
      } catch (_) {
        // Fallback to defaults.
      }
    }

    return AppSettings(
      localeCode: (localeCode == null || localeCode.isEmpty) ? null : localeCode,
      themeMode: themeMode,
      currencySymbol: prefs.getString(_keyCurrency) ?? '€',
      useSqFt: prefs.getBool(_keyUseSqFt) ?? false,
      monthlyBudget: prefs.getDouble(_keyBudget) ?? 1200,
      micCalibrationOffsetDb: prefs.getDouble(_keyMicOffset) ?? 0,
      weights: weights,
    );
  }

  Future<void> save(AppSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    if (settings.localeCode == null) {
      await prefs.remove(_keyLocale);
    } else {
      await prefs.setString(_keyLocale, settings.localeCode!);
    }
    await prefs.setString(_keyTheme, settings.themeMode.name);
    await prefs.setString(_keyCurrency, settings.currencySymbol);
    await prefs.setBool(_keyUseSqFt, settings.useSqFt);
    await prefs.setDouble(_keyBudget, settings.monthlyBudget);
    await prefs.setDouble(_keyMicOffset, settings.micCalibrationOffsetDb);
    await prefs.setString(_keyWeights, jsonEncode(settings.weights.toJson()));
  }
}
