import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../services/package_transfer_service.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'checklist_editor_screen.dart';
import 'import_flow.dart';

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

  Future<void> _createBackup(BuildContext context) async {
    final message = AppLocalizations.of(context)!.exportError;
    try {
      await PackageTransferService.shareBackup(controller.visits, controller.settings);
    } catch (_) {
      if (context.mounted) showMessage(context, message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final muted = FlatLensColors.mutedOf(context);
    final teal = FlatLensColors.primaryOf(context);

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
                  borderRadius: BorderRadius.circular(6),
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
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: teal),
                            ),
                            const SizedBox(height: 2),
                            Text(l10n.privacyBadgeSubtitle, style: TextStyle(fontSize: 14.5, height: 1.35, color: muted)),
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
                l10n.languageLabel,
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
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
                l10n.themeLabel,
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              SegmentedButton<ThemeMode>(
                showSelectedIcon: false,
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
                      Text(l10n.currencyLabel, style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      SegmentedButton<String>(
                        showSelectedIcon: false,
                        segments: _currencies
                            .map((c) => ButtonSegment<String>(value: c, label: Text(c)))
                            .toList(),
                        selected: <String>{s.currencySymbol},
                        onSelectionChanged: (sel) => controller.updateSettings(
                          s.copyWith(currencySymbol: sel.first),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(l10n.areaUnitLabel, style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      SegmentedButton<bool>(
                        showSelectedIcon: false,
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
                          Expanded(
                            child: Text(l10n.monthlyBudgetLabel, style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w600)),
                          ),
                          Text(
                            s.formatMoney(s.monthlyBudget),
                            style: AppTheme.metricStyle(context, fontSize: 15, color: teal),
                          ),
                        ],
                      ),
                      Slider(
                        min: 200,
                        max: 5000,
                        divisions: 96,
                        value: s.monthlyBudget.clamp(200.0, 5000.0),
                        onChanged: (val) => controller.updateSettings(s.copyWith(monthlyBudget: val)),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Expanded(
                            child: Text(l10n.micCalibrationLabel, style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w600)),
                          ),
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

              Card(
                clipBehavior: Clip.antiAlias,
                child: _ActionRow(
                  icon: Icons.checklist_rounded,
                  title: l10n.checklistEdit,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ChecklistEditorScreen(controller: controller),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 26),
              Section(
                title: l10n.backupTitle,
                note: l10n.backupExportHint,
                child: Card(
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: <Widget>[
                      if (controller.visits.isNotEmpty) ...<Widget>[
                        _ActionRow(
                          icon: Icons.save_alt_rounded,
                          title: l10n.backupExport,
                          onTap: () => _createBackup(context),
                        ),
                        const Divider(),
                      ],
                      _ActionRow(
                        icon: Icons.settings_backup_restore_rounded,
                        title: l10n.backupRestore,
                        subtitle: l10n.backupRestoreHint,
                        onTap: () => pickAndImport(context, controller),
                      ),
                      const Divider(),
                      _ActionRow(
                        icon: Icons.file_open_outlined,
                        title: l10n.importPackageTitle,
                        subtitle: l10n.importPackageSubtitle,
                        onTap: () => pickAndImport(context, controller),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({required this.icon, required this.title, required this.onTap, this.subtitle});

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: FlatLensColors.primaryOf(context)),
      title: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
      subtitle: subtitle == null ? null : Text(subtitle!, style: const TextStyle(fontSize: 14)),
      onTap: onTap,
    );
  }
}
