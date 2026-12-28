import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../services/package_transfer_service.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.controller,
  });

  final AppController controller;

  static const List<(String?, String)> _languages = <(String?, String)>[
    (null, 'System'),
    ('en', 'English'),
    ('es', 'Español'),
    ('fr', 'Français'),
    ('de', 'Deutsch'),
    ('it', 'Italiano'),
    ('pt', 'Português'),
  ];

  static const List<String> _currencies = <String>['€', '\$', '£', 'CHF'];

  Future<void> _importPackage(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    try {
      final imported = await PackageTransferService.pickAndImportVisitPackage();
      if (imported == null) return;
      await controller.importVisit(imported);
      messenger.showSnackBar(SnackBar(content: Text('${l10n.packageImported}: ${imported.title}')));
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.importError)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final muted = FlatLensColors.mutedOf(context);
    final teal = FlatLensColors.tealOf(context);

    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final s = controller.settings;

        return Scaffold(
          appBar: AppBar(title: Text(l10n.settingsTitle)),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 36),
            children: <Widget>[
              // Privacy hero badge
              Card(
                color: teal.withValues(alpha: 0.08),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                  side: BorderSide(color: teal.withValues(alpha: 0.3)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: <Widget>[
                      Icon(Icons.verified_user_rounded, color: teal, size: 28),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              l10n.privacyBadgeTitle,
                              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: teal),
                            ),
                            const SizedBox(height: 2),
                            Text(l10n.privacyBadgeSubtitle, style: TextStyle(fontSize: 12, color: muted)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // Language
              Text(
                l10n.languageLabel.toUpperCase(),
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1.0, color: muted),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _languages.map((item) {
                  final code = item.$1;
                  final label = code == null ? l10n.languageSystem : item.$2;
                  final selected = s.localeCode == code;
                  return ChoiceChip(
                    label: Text(label),
                    selected: selected,
                    onSelected: (_) => controller.updateSettings(
                      code == null ? s.copyWith(clearLocale: true) : s.copyWith(localeCode: code),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 18),

              // Theme
              Text(
                l10n.themeLabel.toUpperCase(),
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1.0, color: muted),
              ),
              const SizedBox(height: 8),
              SegmentedButton<ThemeMode>(
                segments: <ButtonSegment<ThemeMode>>[
                  ButtonSegment<ThemeMode>(value: ThemeMode.system, label: Text(l10n.themeSystem)),
                  ButtonSegment<ThemeMode>(value: ThemeMode.light, label: Text(l10n.themeLight)),
                  ButtonSegment<ThemeMode>(value: ThemeMode.dark, label: Text(l10n.themeDark)),
                ],
                selected: <ThemeMode>{s.themeMode},
                onSelectionChanged: (sel) => controller.updateSettings(s.copyWith(themeMode: sel.first)),
              ),
              const SizedBox(height: 18),

              // Currency & Area unit
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(l10n.currencyLabel, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 8),
                      SegmentedButton<String>(
                        segments: _currencies
                            .map((c) => ButtonSegment<String>(value: c, label: Text(c)))
                            .toList(),
                        selected: <String>{s.currencySymbol},
                        onSelectionChanged: (sel) => controller.updateSettings(
                          s.copyWith(currencySymbol: sel.first),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(l10n.areaUnitLabel, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 8),
                      SegmentedButton<bool>(
                        segments: const <ButtonSegment<bool>>[
                          ButtonSegment<bool>(value: false, label: Text('m²')),
                          ButtonSegment<bool>(value: true, label: Text('sq ft')),
                        ],
                        selected: <bool>{s.useSqFt},
                        onSelectionChanged: (sel) => controller.updateSettings(
                          s.copyWith(useSqFt: sel.first),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Text(l10n.monthlyBudgetLabel, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700)),
                          Text(
                            s.formatMoney(s.monthlyBudget),
                            style: AppTheme.metricStyle(context, fontSize: 15, color: teal),
                          ),
                        ],
                      ),
                      Slider(
                        min: 400,
                        max: 4000,
                        divisions: 72,
                        value: s.monthlyBudget.clamp(400.0, 4000.0),
                        onChanged: (val) => controller.updateSettings(s.copyWith(monthlyBudget: val)),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Text(l10n.micCalibrationLabel, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700)),
                          Text(
                            '${s.micCalibrationOffsetDb >= 0 ? '+' : ''}${s.micCalibrationOffsetDb.round()} dB',
                            style: AppTheme.metricStyle(context, fontSize: 15),
                          ),
                        ],
                      ),
                      Slider(
                        min: -10,
                        max: 10,
                        divisions: 20,
                        value: s.micCalibrationOffsetDb.clamp(-10.0, 10.0),
                        onChanged: (val) => controller.updateSettings(s.copyWith(micCalibrationOffsetDb: val)),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Offline .flatlens package import
              Card(
                child: ListTile(
                  leading: const Icon(Icons.file_download_outlined),
                  title: Text(l10n.importPackageTitle, style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text(l10n.importPackageSubtitle),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _importPackage(context),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
