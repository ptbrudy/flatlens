import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/l10n_helpers.dart';
import '../core/number_input.dart';
import '../core/scoring_engine.dart';
import '../core/solar_engine.dart';
import '../l10n/app_localizations.dart';
import '../models/app_settings.dart';
import '../models/visit.dart';
import '../services/package_transfer_service.dart';
import '../services/pdf_export_service.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/score_ring.dart';
import '../widgets/sun_strip.dart';
import '../widgets/visit_cover.dart';
import '../widgets/visit_sections.dart';
import 'checklist_editor_screen.dart';
import 'guided_visit_screen.dart';
import 'noise_meter_screen.dart';
import 'photo_gallery_screen.dart';
import 'solar_visor_screen.dart';
import 'visits_screen.dart' show formatAppointment;

const EdgeInsets _tabPadding = EdgeInsets.fromLTRB(16, 16, 16, 32);

class VisitCockpitScreen extends StatelessWidget {
  const VisitCockpitScreen({super.key, required this.visitId, required this.controller});

  final String visitId;
  final AppController controller;

  Future<void> _delete(BuildContext context, FlatVisit visit) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await confirmDelete(
      context,
      message: l10n.deleteVisitConfirm,
      confirmLabel: l10n.delete,
      cancelLabel: l10n.cancel,
    );
    if (!confirmed) return;
    await controller.deleteVisit(visit.id);
    if (context.mounted && controller.findById(visit.id) == null) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final visit = controller.findById(visitId);
        if (visit == null) return Scaffold(appBar: AppBar());

        return DefaultTabController(
          length: 4,
          child: Scaffold(
            appBar: AppBar(
              title: Text(visit.title, maxLines: 1, overflow: TextOverflow.ellipsis),
              actions: <Widget>[
                IconButton(
                  tooltip: visit.isFavorite ? l10n.favoriteRemove : l10n.favoriteAdd,
                  icon: Icon(
                    visit.isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                  ),
                  onPressed: () =>
                      controller.upsertVisit(visit.copyWith(isFavorite: !visit.isFavorite)),
                ),
                PopupMenuButton<VoidCallback>(
                  onSelected: (action) => action(),
                  itemBuilder: (_) => <PopupMenuEntry<VoidCallback>>[
                    PopupMenuItem<VoidCallback>(
                      value: () => showShareSheet(context, visit, controller.settings),
                      child: Text(l10n.shareExport),
                    ),
                    PopupMenuItem<VoidCallback>(
                      value: () => _delete(context, visit),
                      child: Text(l10n.deleteVisit),
                    ),
                  ],
                ),
              ],
              bottom: TabBar(
                labelPadding: const EdgeInsets.symmetric(horizontal: 4),
                tabs: <Widget>[
                  Tab(text: l10n.sectionSummary),
                  Tab(text: l10n.sectionMeasure),
                  Tab(text: l10n.sectionCosts),
                  Tab(text: l10n.sectionNotes),
                ],
              ),
            ),
            body: TabBarView(
              children: <Widget>[
                _SummaryTab(visit: visit, controller: controller),
                _MeasureTab(visit: visit, controller: controller),
                _CostsTab(visit: visit, controller: controller),
                _NotesTab(visit: visit, controller: controller),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SummaryTab extends StatelessWidget {
  const _SummaryTab({required this.visit, required this.controller});

  final FlatVisit visit;
  final AppController controller;

  FlatVisit get _latest => controller.findById(visit.id) ?? visit;

  Future<void> _openListing(BuildContext context) async {
    var url = visit.listingUrl.trim();
    if (!url.startsWith('http://') && !url.startsWith('https://')) url = 'https://$url';
    final uri = Uri.tryParse(url);
    if (uri != null) await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final settings = controller.settings;
    final scores = ScoringEngine.evaluate(visit, settings);
    final solar = SolarEngine.forVisit(visit);
    final now = DateTime.now();

    return ListView(
      padding: _tabPadding,
      children: <Widget>[
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              SizedBox(height: 168, child: VisitCover(visit: visit)),
              if (solar != null) SunStrip(day: solar.today, height: 12),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: <Widget>[
                    ScoreRing(
                      score: scores.total,
                      provisional: scores.isProvisional,
                      size: 76,
                      strokeWidth: 6,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            scores.total == null
                                ? l10n.noScoreYet
                                : scores.isProvisional
                                    ? l10n.provisionalScore
                                    : l10n.scoreLabel,
                            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            l10n.measuredCount('${scores.measuredCount}'),
                            style: TextStyle(
                              fontSize: 14,
                              color: FlatLensColors.mutedOf(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (scores.measuredCount > 0)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                  child: Column(
                    children: <Widget>[
                      _AxisBar(label: l10n.axisLight, score: scores.light),
                      _AxisBar(label: l10n.axisSilence, score: scores.silence),
                      _AxisBar(label: l10n.axisCost, score: scores.cost),
                      _AxisBar(label: l10n.axisCondition, score: scores.condition),
                      _AxisBar(label: l10n.axisLocation, score: scores.location),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (visit.status == VisitStatus.toVisit)
          FilledButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => GuidedVisitScreen(visitId: visit.id, controller: controller),
              ),
            ),
            icon: const Icon(Icons.play_arrow_rounded),
            label: Text(l10n.guidedStart),
          ),
        const SizedBox(height: 22),
        Section(
          title: l10n.statusLabel,
          child: Wrap(
            spacing: 8,
            runSpacing: 4,
            children: <Widget>[
              for (final status in VisitStatus.values)
                ChoiceChip(
                  label: Text(l10n.statusLabelFor(status)),
                  selected: visit.status == status,
                  onSelected: (_) => controller.upsertVisit(visit.copyWith(status: status)),
                ),
            ],
          ),
        ),
        _AppointmentSection(visit: visit, controller: controller, now: now),
        Section(
          title: l10n.flatDetailsTitle,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              SavedTextField(
                label: l10n.flatTitleLabel,
                hint: l10n.flatTitleHint,
                value: visit.title,
                onChanged: (text) {
                  if (text.trim().isNotEmpty) {
                    controller.upsertVisit(_latest.copyWith(title: text.trim()));
                  }
                },
              ),
              const SizedBox(height: 12),
              SavedTextField(
                label: l10n.addressLabel,
                value: visit.address,
                onChanged: (text) =>
                    controller.upsertVisit(_latest.copyWith(address: text.trim())),
              ),
              const SizedBox(height: 12),
              SavedTextField(
                label: l10n.neighborhoodLabel,
                value: visit.neighborhood,
                onChanged: (text) =>
                    controller.upsertVisit(_latest.copyWith(neighborhood: text.trim())),
              ),
              const SizedBox(height: 12),
              FieldPair(
                SavedTextField(
                  label: l10n.roomsLabel,
                  value: visit.rooms > 0 ? '${visit.rooms}' : '',
                  keyboardType: TextInputType.number,
                  onChanged: (text) => controller.upsertVisit(
                    _latest.copyWith(rooms: int.tryParse(text.trim()) ?? 0),
                  ),
                ),
                SavedTextField(
                  label: l10n.floorLabel,
                  value: visit.floor?.toString() ?? '',
                  keyboardType: TextInputType.number,
                  onChanged: (text) {
                    final floor = int.tryParse(text.trim());
                    controller.upsertVisit(
                      _latest.copyWith(floor: floor, clearFloor: floor == null),
                    );
                  },
                ),
              ),
              SavedTextField(
                // A new unit needs a fresh field.
                key: ValueKey<bool>(settings.useSqFt),
                label: l10n.areaLabel,
                suffix: settings.areaUnitLabel,
                value: editableNumber(
                  (settings.displayArea(visit.areaSqm) * 10).roundToDouble() / 10,
                ),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                onChanged: (text) => controller.upsertVisit(
                  _latest.copyWith(areaSqm: settings.fromDisplayArea(parseNumber(text) ?? 0)),
                ),
              ),
              const SizedBox(height: 12),
              SavedTextField(
                label: l10n.listingUrlLabel,
                value: visit.listingUrl,
                keyboardType: TextInputType.url,
                onChanged: (text) =>
                    controller.upsertVisit(_latest.copyWith(listingUrl: text.trim())),
              ),
              if (visit.listingUrl.trim().isNotEmpty)
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: () => _openListing(context),
                    icon: const Icon(Icons.open_in_new_rounded, size: 19),
                    label: Text(l10n.openListing),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AxisBar extends StatelessWidget {
  const _AxisBar({required this.label, required this.score});

  final String label;
  final double? score;

  @override
  Widget build(BuildContext context) {
    final color = FlatLensColors.scoreColor(context, score);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: <Widget>[
          SizedBox(
            width: 86,
            child: Text(label, maxLines: 1, style: const TextStyle(fontSize: 14)),
          ),
          Expanded(
            child: Container(
              height: 8,
              color: FlatLensColors.lineOf(context).withValues(alpha: 0.5),
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: ((score ?? 0) / 100).clamp(0.0, 1.0),
                heightFactor: 1,
                child: ColoredBox(color: color),
              ),
            ),
          ),
          SizedBox(
            width: 40,
            child: Text(
              score?.round().toString() ?? '—',
              textAlign: TextAlign.right,
              style: AppTheme.metricStyle(context, fontSize: 15, color: color),
            ),
          ),
        ],
      ),
    );
  }
}

class _AppointmentSection extends StatelessWidget {
  const _AppointmentSection({required this.visit, required this.controller, required this.now});

  final FlatVisit visit;
  final AppController controller;
  final DateTime now;

  static const List<int?> _options = <int?>[null, 30, 60, 120, 1440];

  Future<void> _pick(BuildContext context) async {
    final initial = visit.appointmentAt ?? now.add(const Duration(days: 1));
    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 2),
    );
    if (date == null || !context.mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: visit.appointmentAt == null
          ? const TimeOfDay(hour: 18, minute: 0)
          : TimeOfDay.fromDateTime(initial),
    );
    if (time == null || !context.mounted) return;
    final at = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    final isNew = visit.appointmentAt == null;
    await _save(
      context,
      visit.copyWith(appointmentAt: at, reminderMinutes: isNew ? 60 : visit.reminderMinutes),
    );
  }

  Future<void> _save(BuildContext context, FlatVisit updated) async {
    final l10n = AppLocalizations.of(context)!;
    var allowed = true;
    if (updated.reminderMinutes != null) {
      allowed = await controller.requestReminderPermission();
    }
    await controller.upsertVisit(updated);
    if (!context.mounted || updated.reminderMinutes == null) return;
    if (!allowed) {
      showMessage(context, l10n.notificationsDenied);
    } else if (updated.status == VisitStatus.toVisit &&
        AppController.reminderTime(updated) == null) {
      showMessage(context, l10n.reminderPast);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final at = visit.appointmentAt;
    if (at == null) {
      return Section(
        title: l10n.appointmentTitle,
        child: OutlinedButton.icon(
          onPressed: () => _pick(context),
          icon: const Icon(Icons.event_rounded),
          label: Text(l10n.appointmentAdd),
        ),
      );
    }
    return Section(
      title: l10n.appointmentTitle,
      action: IconButton(
        tooltip: l10n.appointmentRemove,
        icon: const Icon(Icons.event_busy_rounded),
        onPressed: () => controller.upsertVisit(visit.copyWith(clearAppointment: true)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          OutlinedButton.icon(
            onPressed: () => _pick(context),
            icon: const Icon(Icons.event_rounded),
            label: Text(formatAppointment(context, at)),
          ),
          const SizedBox(height: 10),
          Text(
            l10n.reminderLabel,
            style: TextStyle(fontSize: 14, color: FlatLensColors.mutedOf(context)),
          ),
          Wrap(
            spacing: 8,
            runSpacing: 2,
            children: <Widget>[
              for (final minutes in _options)
                ChoiceChip(
                  label: Text(l10n.reminderLabelFor(minutes)),
                  selected: visit.reminderMinutes == minutes,
                  onSelected: (_) => _save(
                    context,
                    visit.copyWith(reminderMinutes: minutes, clearReminder: minutes == null),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MeasureTab extends StatelessWidget {
  const _MeasureTab({required this.visit, required this.controller});

  final FlatVisit visit;
  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ListView(
      padding: _tabPadding,
      children: <Widget>[
        InstrumentTile(
          icon: Icons.wb_sunny_rounded,
          title: l10n.instrumentSolar,
          onTap: () => openSolar(context, controller, visit),
          child: SolarSummary(visit: visit),
        ),
        const SizedBox(height: 12),
        InstrumentTile(
          icon: Icons.graphic_eq_rounded,
          title: l10n.instrumentNoise,
          onTap: () => openNoise(context, controller, visit),
          child: NoiseSummary(visit: visit),
        ),
        const SizedBox(height: 12),
        InstrumentTile(
          icon: Icons.photo_camera_rounded,
          title: l10n.instrumentPhotos,
          onTap: () => openPhotos(context, controller, visit),
          child: PhotosSummary(visit: visit),
        ),
        const SizedBox(height: 26),
        Section(
          title: l10n.checklistTitle,
          action: IconButton(
            tooltip: l10n.checklistEdit,
            icon: const Icon(Icons.edit_note_rounded),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => ChecklistEditorScreen(controller: controller),
              ),
            ),
          ),
          child: ChecklistSection(visit: visit, controller: controller),
        ),
        Section(
          title: l10n.axisLocation,
          child: LocationSection(visit: visit, controller: controller),
        ),
      ],
    );
  }
}

void openSolar(BuildContext context, AppController controller, FlatVisit visit) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => SolarVisorScreen(visit: visit, onSave: controller.upsertVisit),
    ),
  );
}

void openNoise(BuildContext context, AppController controller, FlatVisit visit) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => NoiseMeterScreen(
        visit: visit,
        calibrationOffsetDb: controller.settings.micCalibrationOffsetDb,
        onSave: controller.upsertVisit,
      ),
    ),
  );
}

void openPhotos(BuildContext context, AppController controller, FlatVisit visit) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => PhotoGalleryScreen(visitId: visit.id, controller: controller),
    ),
  );
}

class InstrumentTile extends StatelessWidget {
  const InstrumentTile({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    required this.child,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 12, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Icon(icon, size: 21, color: FlatLensColors.primaryOf(context)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, color: FlatLensColors.mutedOf(context)),
                ],
              ),
              const SizedBox(height: 12),
              child,
            ],
          ),
        ),
      ),
    );
  }
}

class _NotMeasured extends StatelessWidget {
  const _NotMeasured();

  @override
  Widget build(BuildContext context) => Text(
        AppLocalizations.of(context)!.notMeasured,
        style: TextStyle(fontSize: 15, color: FlatLensColors.mutedOf(context)),
      );
}

class SolarSummary extends StatelessWidget {
  const SolarSummary({super.key, required this.visit});

  final FlatVisit visit;

  @override
  Widget build(BuildContext context) {
    final solar = SolarEngine.forVisit(visit);
    if (solar == null) return const _NotMeasured();
    final l10n = AppLocalizations.of(context)!;
    return Column(
      children: <Widget>[
        SunRow(label: l10n.summerSun, day: solar.summer),
        const SizedBox(height: 8),
        SunRow(label: l10n.winterSun, day: solar.winter, showHours: true),
      ],
    );
  }
}

/// Season, strip and total hours on one line.
class SunRow extends StatelessWidget {
  const SunRow({super.key, required this.label, required this.day, this.showHours = false});

  final String label;
  final SolarDay day;
  final bool showHours;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SizedBox(
          width: 72,
          child: Text(label, maxLines: 1, style: const TextStyle(fontSize: 14)),
        ),
        Expanded(child: SunStrip(day: day, showHours: showHours)),
        SizedBox(
          width: 58,
          child: Text(
            Figures.hours(day.hours),
            textAlign: TextAlign.right,
            style: AppTheme.metricStyle(context, fontSize: 15.5),
          ),
        ),
      ],
    );
  }
}

class NoiseSummary extends StatelessWidget {
  const NoiseSummary({super.key, required this.visit});

  final FlatVisit visit;

  @override
  Widget build(BuildContext context) {
    if (visit.noise.isEmpty) return const _NotMeasured();
    final l10n = AppLocalizations.of(context)!;
    final muted = FlatLensColors.mutedOf(context);
    Widget cell(double? db) => Expanded(
          child: Text(
            db == null ? '—' : '${db.round()} dB',
            textAlign: TextAlign.right,
            style: AppTheme.metricStyle(
              context,
              fontSize: 17,
              color: FlatLensColors.noiseColor(context, db),
            ),
          ),
        );
    Widget head(String text) => Expanded(
          child: Text(
            text,
            textAlign: TextAlign.right,
            style: TextStyle(fontSize: 13, color: muted),
          ),
        );
    return Column(
      children: <Widget>[
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: <Widget>[
            const Expanded(child: SizedBox.shrink()),
            head(l10n.windowClosed),
            head(l10n.windowOpen),
          ],
        ),
        for (final reading in visit.noise)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    l10n.slotLabelFor(reading.slot),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 14.5),
                  ),
                ),
                cell(reading.closedAvg),
                cell(reading.openAvg),
              ],
            ),
          ),
      ],
    );
  }
}

class PhotosSummary extends StatelessWidget {
  const PhotosSummary({super.key, required this.visit});

  final FlatVisit visit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (visit.photos.isEmpty) {
      return Text(
        l10n.noPhotosYet,
        style: TextStyle(fontSize: 15, height: 1.35, color: FlatLensColors.mutedOf(context)),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SizedBox(
          height: 72,
          child: Row(
            children: <Widget>[
              for (final photo in visit.photos.take(4))
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: PhotoImage(photo: photo),
                  ),
                ),
              for (int i = visit.photos.length; i < 4; i++) const Spacer(),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          visit.defectCount > 0
              ? '${l10n.filterAll}: ${visit.photos.length}, ${l10n.defectsShort}: ${visit.defectCount}'
              : '${l10n.filterAll}: ${visit.photos.length}',
          style: const TextStyle(fontSize: 14.5),
        ),
      ],
    );
  }
}

class _CostsTab extends StatelessWidget {
  const _CostsTab({required this.visit, required this.controller});

  final FlatVisit visit;
  final AppController controller;

  FlatVisit get _latest => controller.findById(visit.id) ?? visit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final settings = controller.settings;
    final muted = FlatLensColors.mutedOf(context);
    final difference = settings.monthlyBudget - visit.realMonthlyCost;

    Widget money(String label, double value, FlatVisit Function(FlatVisit, double) apply) {
      return SavedTextField(
        label: label,
        suffix: settings.currencySymbol,
        value: editableNumber(value),
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        onChanged: (text) => controller.upsertVisit(apply(_latest, parseNumber(text) ?? 0)),
      );
    }

    return ListView(
      padding: _tabPadding,
      children: <Widget>[
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(l10n.realMonthlyLabel, style: TextStyle(fontSize: 14.5, color: muted)),
                const SizedBox(height: 4),
                Text(
                  settings.formatMoney(visit.realMonthlyCost),
                  style: AppTheme.metricStyle(
                    context,
                    fontSize: 40,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (visit.realMonthlyCost > 0) ...<Widget>[
                  const SizedBox(height: 6),
                  Text(
                    difference >= 0
                        ? l10n.underBudget(settings.formatMoney(difference))
                        : l10n.overBudget(settings.formatMoney(-difference)),
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: difference >= 0
                          ? FlatLensColors.goodOf(context)
                          : FlatLensColors.badOf(context),
                    ),
                  ),
                  const SizedBox(height: 14),
                  _CostBar(visit: visit),
                ],
                const SizedBox(height: 14),
                const Divider(),
                const SizedBox(height: 8),
                _AmountRow(
                  label: l10n.moveInCashLabel,
                  value: settings.formatMoney(visit.moveInCashNeeded),
                ),
                _AmountRow(
                  label: l10n.yearlyCost,
                  value: settings.formatMoney(visit.firstYearCost),
                ),
                if (visit.pricePerSqm != null)
                  _AmountRow(
                    label: '${l10n.pricePerAreaLabel} ${settings.areaUnitLabel}',
                    value: settings.formatMoney(
                      settings.useSqFt
                          ? visit.pricePerSqm! / AppSettings.sqFtPerSqm
                          : visit.pricePerSqm!,
                      decimals: 2,
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 26),
        Section(
          title: l10n.costBreakdownTitle,
          child: Column(
            children: <Widget>[
              const SizedBox(height: 4),
              money(
                l10n.advertisedRentLabel,
                visit.advertisedRent,
                (v, n) => v.copyWith(advertisedRent: n),
              ),
              const SizedBox(height: 12),
              FieldPair(
                money(
                  l10n.communityFeesLabel,
                  visit.communityFees,
                  (v, n) => v.copyWith(communityFees: n),
                ),
                money(
                  l10n.utilitiesLabel,
                  visit.utilitiesEstimate,
                  (v, n) => v.copyWith(utilitiesEstimate: n),
                ),
              ),
              FieldPair(
                SavedTextField(
                  label: l10n.depositMonthsLabel,
                  value: editableNumber(visit.depositMonths),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  onChanged: (text) => controller.upsertVisit(
                    _latest.copyWith(depositMonths: parseNumber(text) ?? 0),
                  ),
                ),
                money(l10n.agencyFeeLabel, visit.agencyFee, (v, n) => v.copyWith(agencyFee: n)),
              ),
              money(
                l10n.otherInitialLabel,
                visit.otherInitialCosts,
                (v, n) => v.copyWith(otherInitialCosts: n),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Share of rent, fees and utilities in the monthly cost.
class _CostBar extends StatelessWidget {
  const _CostBar({required this.visit});

  final FlatVisit visit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final primary = FlatLensColors.primaryOf(context);
    final parts = <(String, double, Color)>[
      (l10n.advertisedRentLabel, visit.advertisedRent, primary),
      (l10n.communityFeesLabel, visit.communityFees, primary.withValues(alpha: 0.6)),
      (l10n.utilitiesLabel, visit.utilitiesEstimate, primary.withValues(alpha: 0.32)),
    ].where((p) => p.$2 > 0).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SizedBox(
          height: 14,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              for (final (index, part) in parts.indexed) ...<Widget>[
                if (index > 0) const SizedBox(width: 2),
                Expanded(
                  flex: (part.$2 * 100).round().clamp(1, 1 << 30),
                  child: ColoredBox(color: part.$3),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 14,
          runSpacing: 4,
          children: <Widget>[
            for (final part in parts)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Container(width: 10, height: 10, color: part.$3),
                  const SizedBox(width: 6),
                  Flexible(child: Text(part.$1, style: const TextStyle(fontSize: 13))),
                ],
              ),
          ],
        ),
      ],
    );
  }
}

class _AmountRow extends StatelessWidget {
  const _AmountRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: <Widget>[
          Expanded(child: Text(label, style: const TextStyle(fontSize: 15))),
          const SizedBox(width: 8),
          Text(value, style: AppTheme.metricStyle(context, fontSize: 17)),
        ],
      ),
    );
  }
}

class _NotesTab extends StatelessWidget {
  const _NotesTab({required this.visit, required this.controller});

  final FlatVisit visit;
  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ListView(
      padding: _tabPadding,
      children: <Widget>[
        ProsConsSection(visit: visit, controller: controller),
        Section(
          title: l10n.notesLabel,
          child: SavedTextField(
            value: visit.notes,
            hint: l10n.addItemHint,
            maxLines: 10,
            onChanged: (text) => controller.upsertVisit(
              (controller.findById(visit.id) ?? visit).copyWith(notes: text),
            ),
          ),
        ),
        Section(
          title: l10n.questionsTitle,
          child: QuestionsSection(visit: visit, controller: controller),
        ),
      ],
    );
  }
}

void showShareSheet(BuildContext context, FlatVisit visit, AppSettings settings) {
  final l10n = AppLocalizations.of(context)!;

  Future<void> run(BuildContext sheet, Future<void> Function() export) async {
    Navigator.of(sheet).pop();
    try {
      await export();
    } catch (_) {
      if (context.mounted) showMessage(context, l10n.exportError);
    }
  }

  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (ctx) {
      Widget option(
        IconData icon,
        String title,
        String subtitle,
        Future<void> Function() export,
      ) {
        return ListTile(
          leading: Icon(icon, color: FlatLensColors.primaryOf(ctx)),
          title: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          subtitle: Text(subtitle, style: const TextStyle(fontSize: 14)),
          onTap: () => run(ctx, export),
        );
      }

      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              option(
                Icons.description_outlined,
                l10n.exportPdfTitle,
                l10n.exportPdfSubtitle,
                () async {
                  final bytes = await PdfExportService.buildInspectionReportBytes(
                    visit: visit,
                    settings: settings,
                    reportTitle: l10n.exportPdfTitle,
                    scoreLabel: l10n.scoreLabel,
                    costSectionTitle: l10n.sectionCosts,
                    advertisedRentLabel: l10n.advertisedRentLabel,
                    realMonthlyLabel: l10n.realMonthlyLabel,
                    moveInCashLabel: l10n.moveInCashLabel,
                    areaLabel: l10n.areaLabel,
                    solarSectionTitle: l10n.homeSun,
                    summerLabel: l10n.summerSun,
                    winterLabel: l10n.winterSun,
                    noiseSectionTitle: l10n.guidedNoise,
                    closedLabel: l10n.windowClosed,
                    openLabel: l10n.windowOpen,
                    checklistSectionTitle: l10n.checklistTitle,
                    photosSectionTitle: l10n.guidedPhotos,
                    checklistLabelFor: l10n.checklistItemLabel,
                    ratingLabelFor: l10n.ratingLabel,
                    photoTagLabelFor: l10n.photoTagLabel,
                    notesLabel: l10n.notesLabel,
                    directionLabelFor: l10n.direction,
                    questionLabelFor: l10n.questionLabel,
                    questionsTitle: l10n.questionsTitle,
                    prosTitle: l10n.prosTitle,
                    consTitle: l10n.consTitle,
                  );
                  await PdfExportService.sharePdfBytes(bytes, '${visit.title}_report.pdf');
                },
              ),
              option(
                Icons.verified_user_outlined,
                l10n.exportDepositTitle,
                l10n.exportDepositSubtitle,
                () async {
                  final bytes = await PdfExportService.buildDepositHandoverBytes(
                    visit: visit,
                    title: l10n.exportDepositTitle,
                    subtitle: l10n.exportDepositSubtitle,
                    noDefectsLabel: l10n.noDefectsForHandover,
                    photoMissingLabel: l10n.photoMissing,
                    photoTagLabelFor: l10n.photoTagLabel,
                  );
                  await PdfExportService.sharePdfBytes(bytes, '${visit.title}_deposit.pdf');
                },
              ),
              option(
                Icons.send_to_mobile_rounded,
                l10n.exportPackageTitle,
                l10n.exportPackageSubtitle,
                () => PackageTransferService.shareVisitPackage(visit, settings),
              ),
            ],
          ),
        ),
      );
    },
  );
}
