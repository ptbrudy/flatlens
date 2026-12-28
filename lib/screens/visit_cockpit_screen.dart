import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/l10n_helpers.dart';
import '../core/scoring_engine.dart';
import '../core/solar_engine.dart';
import '../l10n/app_localizations.dart';
import '../models/app_settings.dart';
import '../models/visit.dart';
import '../services/package_transfer_service.dart';
import '../services/pdf_export_service.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/score_ring.dart';
import 'noise_meter_screen.dart';
import 'photo_gallery_screen.dart';
import 'solar_visor_screen.dart';

class VisitCockpitScreen extends StatefulWidget {
  const VisitCockpitScreen({
    super.key,
    required this.visitId,
    required this.controller,
  });

  final String visitId;
  final AppController controller;

  @override
  State<VisitCockpitScreen> createState() => _VisitCockpitScreenState();
}

class _VisitCockpitScreenState extends State<VisitCockpitScreen> {
  final TextEditingController _titleCtrl = TextEditingController();
  final TextEditingController _addressCtrl = TextEditingController();
  final TextEditingController _neighborhoodCtrl = TextEditingController();
  final TextEditingController _urlCtrl = TextEditingController();
  final TextEditingController _notesCtrl = TextEditingController();
  final TextEditingController _rentCtrl = TextEditingController();
  final TextEditingController _feesCtrl = TextEditingController();
  final TextEditingController _utilCtrl = TextEditingController();
  final TextEditingController _depositCtrl = TextEditingController();
  final TextEditingController _agencyCtrl = TextEditingController();
  final TextEditingController _otherCtrl = TextEditingController();
  final TextEditingController _areaCtrl = TextEditingController();
  final TextEditingController _commuteCtrl = TextEditingController();

  bool _hydrated = false;

  @override
  void dispose() {
    for (final c in <TextEditingController>[
      _titleCtrl,
      _addressCtrl,
      _neighborhoodCtrl,
      _urlCtrl,
      _notesCtrl,
      _rentCtrl,
      _feesCtrl,
      _utilCtrl,
      _depositCtrl,
      _agencyCtrl,
      _otherCtrl,
      _areaCtrl,
      _commuteCtrl,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _hydrateIfNeeded(FlatVisit v) {
    if (_hydrated) return;
    _hydrated = true;
    final settings = widget.controller.settings;
    _titleCtrl.text = v.title;
    _addressCtrl.text = v.address;
    _neighborhoodCtrl.text = v.neighborhood;
    _urlCtrl.text = v.listingUrl;
    _notesCtrl.text = v.notes;
    _rentCtrl.text = v.advertisedRent > 0 ? v.advertisedRent.round().toString() : '';
    _feesCtrl.text = v.communityFees > 0 ? v.communityFees.round().toString() : '';
    _utilCtrl.text = v.utilitiesEstimate > 0 ? v.utilitiesEstimate.round().toString() : '';
    _depositCtrl.text = v.depositMonths.toStringAsFixed(v.depositMonths % 1 == 0 ? 0 : 1);
    _agencyCtrl.text = v.agencyFee > 0 ? v.agencyFee.round().toString() : '';
    _otherCtrl.text = v.otherInitialCosts > 0 ? v.otherInitialCosts.round().toString() : '';
    _areaCtrl.text = v.areaSqm > 0 ? settings.displayArea(v.areaSqm).round().toString() : '';
    _commuteCtrl.text = v.commuteMinutes.toString();
  }

  double _num(TextEditingController c, {double fallback = 0}) {
    final cleaned = c.text.trim().replaceAll(',', '.');
    return double.tryParse(cleaned) ?? fallback;
  }

  Future<void> _commitTextFields(FlatVisit current) async {
    final settings = widget.controller.settings;
    final rawArea = _num(_areaCtrl);
    final updated = current.copyWith(
      title: _titleCtrl.text.trim().isEmpty ? current.title : _titleCtrl.text.trim(),
      address: _addressCtrl.text.trim(),
      neighborhood: _neighborhoodCtrl.text.trim(),
      listingUrl: _urlCtrl.text.trim(),
      notes: _notesCtrl.text.trim(),
      advertisedRent: _num(_rentCtrl),
      communityFees: _num(_feesCtrl),
      utilitiesEstimate: _num(_utilCtrl),
      depositMonths: _num(_depositCtrl, fallback: 1),
      agencyFee: _num(_agencyCtrl),
      otherInitialCosts: _num(_otherCtrl),
      areaSqm: settings.fromDisplayArea(rawArea),
      commuteMinutes: _num(_commuteCtrl, fallback: current.commuteMinutes.toDouble()).round(),
    );
    await widget.controller.upsertVisit(updated);
  }

  Future<void> _openListingUrl(String url) async {
    var trimmed = url.trim();
    if (trimmed.isEmpty) return;
    if (!trimmed.startsWith('http://') && !trimmed.startsWith('https://')) {
      trimmed = 'https://$trimmed';
    }
    final uri = Uri.tryParse(trimmed);
    if (uri != null) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  void _showShareSheet(FlatVisit visit) {
    final l10n = AppLocalizations.of(context)!;
    final settings = widget.controller.settings;

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                l10n.shareExport,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 12),
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: FlatLensColors.tealOf(ctx).withValues(alpha: 0.14),
                  child: Icon(Icons.picture_as_pdf_rounded, color: FlatLensColors.tealOf(ctx)),
                ),
                title: Text(l10n.exportPdfTitle, style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text(l10n.exportPdfSubtitle),
                onTap: () async {
                  Navigator.of(ctx).pop();
                  final bytes = await PdfExportService.buildInspectionReportBytes(
                    visit: visit,
                    settings: settings,
                    reportTitle: l10n.exportPdfTitle,
                    scoreLabel: l10n.scoreLabel,
                    costSectionTitle: l10n.costBreakdownTitle,
                    advertisedRentLabel: l10n.advertisedRentLabel,
                    realMonthlyLabel: l10n.realMonthlyLabel,
                    moveInCashLabel: l10n.moveInCashLabel,
                    areaLabel: l10n.areaLabel,
                    solarSectionTitle: l10n.instrumentSolar,
                    summerLabel: l10n.summerSun,
                    winterLabel: l10n.winterSun,
                    noiseSectionTitle: l10n.instrumentNoise,
                    closedLabel: l10n.windowClosed,
                    openLabel: l10n.windowOpen,
                    checklistSectionTitle: l10n.checklistTitle,
                    photosSectionTitle: l10n.photosTitle,
                    checklistLabelFor: l10n.checklistLabel,
                    ratingLabelFor: l10n.ratingLabel,
                    photoTagLabelFor: l10n.photoTagLabel,
                    notesLabel: l10n.notesLabel,
                  );
                  await PdfExportService.sharePdfBytes(bytes, '${visit.title}_report.pdf');
                },
              ),
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: FlatLensColors.terraOf(ctx).withValues(alpha: 0.14),
                  child: Icon(Icons.verified_user_outlined, color: FlatLensColors.terraOf(ctx)),
                ),
                title: Text(l10n.exportDepositTitle, style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text(l10n.exportDepositSubtitle),
                onTap: () async {
                  Navigator.of(ctx).pop();
                  final bytes = await PdfExportService.buildDepositHandoverBytes(
                    visit: visit,
                    title: l10n.exportDepositTitle,
                    subtitle: l10n.exportDepositSubtitle,
                    noDefectsLabel: l10n.noDefectsForHandover,
                    photoTagLabelFor: l10n.photoTagLabel,
                  );
                  await PdfExportService.sharePdfBytes(bytes, '${visit.title}_deposit_record.pdf');
                },
              ),
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: FlatLensColors.amberOf(ctx).withValues(alpha: 0.14),
                  child: Icon(Icons.folder_zip_outlined, color: FlatLensColors.amberOf(ctx)),
                ),
                title: Text(l10n.exportPackageTitle, style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text(l10n.exportPackageSubtitle),
                onTap: () async {
                  Navigator.of(ctx).pop();
                  await PackageTransferService.shareVisitPackage(visit);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(FlatVisit visit) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.deleteVisit),
        content: Text(l10n.deleteVisitConfirm),
        actions: <Widget>[
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text(l10n.cancel)),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: FlatLensColors.terraOf(ctx)),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await widget.controller.deleteVisit(visit.id);
      if (mounted) Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final muted = FlatLensColors.mutedOf(context);
    final amber = FlatLensColors.amberOf(context);
    final teal = FlatLensColors.tealOf(context);
    final terra = FlatLensColors.terraOf(context);

    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final visit = widget.controller.findById(widget.visitId);
        if (visit == null) {
          return Scaffold(appBar: AppBar());
        }
        _hydrateIfNeeded(visit);

        final settings = widget.controller.settings;
        final scores = ScoringEngine.evaluate(visit, settings);
        final solar = visit.facadeAzimuth != null
            ? SolarEngine.analyze(
                latitude: visit.latitude,
                facadeAzimuth: visit.facadeAzimuth!,
                obstruction: visit.obstruction,
              )
            : null;

        return Scaffold(
          appBar: AppBar(
            title: Text(visit.title, maxLines: 1, overflow: TextOverflow.ellipsis),
            actions: <Widget>[
              IconButton(
                tooltip: l10n.shareExport,
                icon: const Icon(Icons.ios_share_rounded),
                onPressed: () => _showShareSheet(visit),
              ),
              IconButton(
                tooltip: l10n.deleteVisit,
                icon: const Icon(Icons.delete_outline_rounded),
                onPressed: () => _confirmDelete(visit),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 36),
            children: <Widget>[
              // Top Architectural Score Hero
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: <Widget>[
                      ScoreRing(score: scores.weightedTotal, size: 78, strokeWidth: 6.5, caption: l10n.scoreLabel),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              visit.title,
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                            ),
                            if (visit.neighborhood.isNotEmpty || visit.address.isNotEmpty)
                              Text(
                                <String>[visit.neighborhood, visit.address]
                                    .where((s) => s.isNotEmpty)
                                    .join(' · '),
                                style: TextStyle(fontSize: 12.5, color: muted),
                              ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 4,
                              children: <Widget>[
                                _TinyAxisPill(label: l10n.axisLight, score: scores.light, color: amber),
                                _TinyAxisPill(label: l10n.axisSilence, score: scores.silence, color: teal),
                                _TinyAxisPill(label: l10n.axisCost, score: scores.cost, color: terra),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // 3 Live Instrument Cards (Solar / Noise / Photos) + Cost KPI
              Row(
                children: <Widget>[
                  Expanded(
                    child: _InstrumentTile(
                      icon: Icons.wb_sunny_outlined,
                      color: amber,
                      title: l10n.instrumentSolar,
                      value: solar != null ? '${solar.cardinalDirection} · ${solar.winterHours.toStringAsFixed(1)}h' : l10n.notMeasured,
                      subtitle: solar != null
                          ? '${l10n.summerSun} ${solar.summerHours.toStringAsFixed(1)}h'
                          : null,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => SolarVisorScreen(
                            visit: visit,
                            onSave: widget.controller.upsertVisit,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _InstrumentTile(
                      icon: Icons.graphic_eq_rounded,
                      color: teal,
                      title: l10n.instrumentNoise,
                      value: visit.closedWindowAvgDb != null
                          ? '${visit.closedWindowAvgDb!.round()} dB'
                          : l10n.notMeasured,
                      subtitle: visit.insulationDeltaDb != null
                          ? '-${visit.insulationDeltaDb!.round()} dB'
                          : null,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => NoiseMeterScreen(
                            visit: visit,
                            calibrationOffsetDb: settings.micCalibrationOffsetDb,
                            onSave: widget.controller.upsertVisit,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: <Widget>[
                  Expanded(
                    child: _InstrumentTile(
                      icon: Icons.photo_camera_outlined,
                      color: terra,
                      title: l10n.instrumentPhotos,
                      value: '${visit.photos.length}',
                      subtitle: visit.defectCount > 0 ? '${visit.defectCount} ${l10n.defectsShort}' : l10n.tagDefect,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => PhotoGalleryScreen(
                            visitId: visit.id,
                            controller: widget.controller,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _InstrumentTile(
                      icon: Icons.checklist_rounded,
                      color: teal,
                      title: l10n.instrumentChecklist,
                      value: '${visit.ratedChecklistCount}/${kChecklistKeys.length}',
                      subtitle: '${scores.condition.round()}/100',
                      onTap: () {},
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Real Cost Calculator
              Text(
                l10n.costBreakdownTitle.toUpperCase(),
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1.0, color: muted),
              ),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    children: <Widget>[
                      // Highlighted KPI strip
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: _CostHighlight(
                              label: l10n.realMonthlyLabel,
                              value: settings.formatMoney(visit.realMonthlyCost),
                              color: teal,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _CostHighlight(
                              label: l10n.moveInCashLabel,
                              value: settings.formatMoney(visit.moveInCashNeeded),
                              color: amber,
                            ),
                          ),
                        ],
                      ),
                      if (visit.pricePerSqm != null) ...<Widget>[
                        const SizedBox(height: 8),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            '${l10n.pricePerAreaLabel} ${settings.areaUnitLabel}: ${settings.formatMoney(settings.useSqFt ? visit.pricePerSqm! / AppSettings.sqFtPerSqm : visit.pricePerSqm!, decimals: 2)}${l10n.perMonthShort}',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: muted,
                              fontFeatures: AppTheme.tabularFeatures,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: TextField(
                              controller: _rentCtrl,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              decoration: InputDecoration(
                                labelText: l10n.advertisedRentLabel,
                                suffixText: settings.currencySymbol,
                              ),
                              onChanged: (_) => _commitTextFields(visit),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: _feesCtrl,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              decoration: InputDecoration(
                                labelText: l10n.communityFeesLabel,
                                suffixText: settings.currencySymbol,
                              ),
                              onChanged: (_) => _commitTextFields(visit),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: TextField(
                              controller: _utilCtrl,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              decoration: InputDecoration(
                                labelText: l10n.utilitiesLabel,
                                suffixText: settings.currencySymbol,
                              ),
                              onChanged: (_) => _commitTextFields(visit),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: _areaCtrl,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              decoration: InputDecoration(
                                labelText: l10n.areaLabel,
                                suffixText: settings.areaUnitLabel,
                              ),
                              onChanged: (_) => _commitTextFields(visit),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: TextField(
                              controller: _depositCtrl,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              decoration: InputDecoration(labelText: l10n.depositMonthsLabel),
                              onChanged: (_) => _commitTextFields(visit),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: _agencyCtrl,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              decoration: InputDecoration(
                                labelText: l10n.agencyFeeLabel,
                                suffixText: settings.currencySymbol,
                              ),
                              onChanged: (_) => _commitTextFields(visit),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // Tactile 10-Item Checklist
              Text(
                l10n.checklistTitle.toUpperCase(),
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1.0, color: muted),
              ),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: kChecklistKeys.map((key) {
                    final rating = visit.ratingFor(key);
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        border: key == kChecklistKeys.last
                            ? null
                            : Border(bottom: BorderSide(color: FlatLensColors.borderOf(context), width: 0.8)),
                      ),
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              l10n.checklistLabel(key),
                              style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
                            ),
                          ),
                          _RatingChip(
                            label: l10n.ratingGood,
                            selected: rating == CheckRating.good,
                            color: teal,
                            onTap: () => _setCheck(visit, key, rating == CheckRating.good ? CheckRating.unknown : CheckRating.good),
                          ),
                          const SizedBox(width: 5),
                          _RatingChip(
                            label: l10n.ratingFair,
                            selected: rating == CheckRating.fair,
                            color: amber,
                            onTap: () => _setCheck(visit, key, rating == CheckRating.fair ? CheckRating.unknown : CheckRating.fair),
                          ),
                          const SizedBox(width: 5),
                          _RatingChip(
                            label: l10n.ratingPoor,
                            selected: rating == CheckRating.poor,
                            color: terra,
                            onTap: () => _setCheck(visit, key, rating == CheckRating.poor ? CheckRating.unknown : CheckRating.poor),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 18),

              // Flat Details & Listing URL
              Text(
                l10n.flatDetailsTitle.toUpperCase(),
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1.0, color: muted),
              ),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      TextField(
                        controller: _titleCtrl,
                        decoration: InputDecoration(
                          labelText: l10n.flatTitleLabel,
                          hintText: l10n.flatTitleHint,
                        ),
                        onChanged: (_) => _commitTextFields(visit),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: TextField(
                              controller: _neighborhoodCtrl,
                              decoration: InputDecoration(labelText: l10n.neighborhoodLabel),
                              onChanged: (_) => _commitTextFields(visit),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: _commuteCtrl,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(labelText: l10n.commuteLabel),
                              onChanged: (_) => _commitTextFields(visit),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _addressCtrl,
                        decoration: InputDecoration(labelText: l10n.addressLabel),
                        onChanged: (_) => _commitTextFields(visit),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: TextField(
                              controller: _urlCtrl,
                              keyboardType: TextInputType.url,
                              decoration: InputDecoration(labelText: l10n.listingUrlLabel),
                              onChanged: (_) => _commitTextFields(visit),
                            ),
                          ),
                          if (visit.listingUrl.trim().isNotEmpty) ...<Widget>[
                            const SizedBox(width: 8),
                            IconButton.filledTonal(
                              tooltip: l10n.openListing,
                              icon: const Icon(Icons.open_in_new_rounded),
                              onPressed: () => _openListingUrl(visit.listingUrl),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Text(l10n.locationRatingLabel, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                          Row(
                            children: List<Widget>.generate(5, (i) {
                              final star = i + 1;
                              return IconButton(
                                visualDensity: VisualDensity.compact,
                                padding: EdgeInsets.zero,
                                icon: Icon(
                                  star <= visit.locationRating ? Icons.star_rounded : Icons.star_outline_rounded,
                                  color: amber,
                                  size: 24,
                                ),
                                onPressed: () => widget.controller.upsertVisit(
                                  visit.copyWith(locationRating: star),
                                ),
                              );
                            }),
                          ),
                        ],
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(l10n.elevatorLabel, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
                        value: visit.hasElevator,
                        onChanged: (val) => widget.controller.upsertVisit(visit.copyWith(hasElevator: val)),
                      ),
                      TextField(
                        controller: _notesCtrl,
                        maxLines: 3,
                        decoration: InputDecoration(labelText: l10n.notesLabel),
                        onChanged: (_) => _commitTextFields(visit),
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

  Future<void> _setCheck(FlatVisit visit, String key, CheckRating rating) async {
    final next = Map<String, CheckRating>.from(visit.checklist);
    next[key] = rating;
    await widget.controller.upsertVisit(visit.copyWith(checklist: next));
  }
}

class _InstrumentTile extends StatelessWidget {
  const _InstrumentTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.value,
    this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String value;
  final String? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final muted = FlatLensColors.mutedOf(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Icon(icon, color: color, size: 20),
                  Icon(Icons.chevron_right_rounded, color: muted, size: 18),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                title.toUpperCase(),
                style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 0.8, color: muted),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.metricStyle(context, fontSize: 17),
              ),
              if (subtitle != null)
                Text(
                  subtitle!,
                  style: TextStyle(fontSize: 11.5, color: color, fontWeight: FontWeight.w600),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CostHighlight extends StatelessWidget {
  const _CostHighlight({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: color),
          ),
          const SizedBox(height: 3),
          Text(value, style: AppTheme.metricStyle(context, fontSize: 20)),
        ],
      ),
    );
  }
}

class _TinyAxisPill extends StatelessWidget {
  const _TinyAxisPill({required this.label, required this.score, required this.color});

  final String label;
  final double score;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        '$label ${score.round()}',
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          color: color,
          fontFeatures: AppTheme.tabularFeatures,
        ),
      ),
    );
  }
}

class _RatingChip extends StatelessWidget {
  const _RatingChip({
    required this.label,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final border = FlatLensColors.borderOf(context);
    final muted = FlatLensColors.mutedOf(context);
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? color : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: selected ? color : border),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : muted,
          ),
        ),
      ),
    );
  }
}
