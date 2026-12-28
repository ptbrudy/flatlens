import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../models/visit.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/visit_sections.dart';
import 'visit_cockpit_screen.dart';

/// Walks through the flat in the order people actually move: street, rooms,
/// windows, landlord. Everything is saved as it is entered.
class GuidedVisitScreen extends StatefulWidget {
  const GuidedVisitScreen({super.key, required this.visitId, required this.controller});

  final String visitId;
  final AppController controller;

  @override
  State<GuidedVisitScreen> createState() => _GuidedVisitScreenState();
}

class _GuidedVisitScreenState extends State<GuidedVisitScreen> {
  int _step = 0;

  Future<void> _finish(FlatVisit visit) async {
    final message = AppLocalizations.of(context)!.guidedDone;
    await widget.controller.upsertVisit(visit.copyWith(status: VisitStatus.visited));
    if (!mounted) return;
    showMessage(context, message);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final controller = widget.controller;
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final visit = controller.findById(widget.visitId);
        if (visit == null) return Scaffold(appBar: AppBar());

        final steps = <(String, String, Widget)>[
          (
            l10n.guidedArrival,
            l10n.guidedArrivalHint,
            LocationSection(visit: visit, controller: controller),
          ),
          (
            l10n.guidedCondition,
            l10n.guidedConditionHint,
            ChecklistSection(visit: visit, controller: controller),
          ),
          (
            l10n.guidedLight,
            l10n.guidedLightHint,
            InstrumentTile(
              icon: Icons.wb_sunny_rounded,
              title: l10n.instrumentSolar,
              onTap: () => openSolar(context, controller, visit),
              child: SolarSummary(visit: visit),
            ),
          ),
          (
            l10n.guidedNoise,
            l10n.guidedNoiseHint,
            InstrumentTile(
              icon: Icons.graphic_eq_rounded,
              title: l10n.instrumentNoise,
              onTap: () => openNoise(context, controller, visit),
              child: NoiseSummary(visit: visit),
            ),
          ),
          (
            l10n.guidedPhotos,
            l10n.guidedPhotosHint,
            InstrumentTile(
              icon: Icons.photo_camera_rounded,
              title: l10n.instrumentPhotos,
              onTap: () => openPhotos(context, controller, visit),
              child: PhotosSummary(visit: visit),
            ),
          ),
          (
            l10n.questionsTitle,
            l10n.guidedQuestionsHint,
            QuestionsSection(visit: visit, controller: controller),
          ),
          (
            l10n.guidedVerdict,
            l10n.guidedVerdictHint,
            ProsConsSection(visit: visit, controller: controller),
          ),
        ];
        final (title, hint, content) = steps[_step];
        final isLast = _step == steps.length - 1;

        return Scaffold(
          appBar: AppBar(
            title: Text(l10n.guidedTitle),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(10),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
                child: Row(
                  children: <Widget>[
                    for (int i = 0; i < steps.length; i++)
                      Expanded(
                        child: Container(
                          height: 4,
                          margin: EdgeInsets.only(right: i == steps.length - 1 ? 0 : 4),
                          color: i <= _step
                              ? FlatLensColors.primaryOf(context)
                              : FlatLensColors.lineOf(context),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          body: ListView(
            // A new key per step, so each one starts at the top.
            key: ValueKey<int>(_step),
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
            children: <Widget>[
              Text(
                l10n.guidedStep('${_step + 1}', '${steps.length}'),
                style: TextStyle(fontSize: 14, color: FlatLensColors.mutedOf(context)),
              ),
              const SizedBox(height: 4),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 26,
                  height: 1.12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.7,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                hint,
                style: TextStyle(
                  fontSize: 15.5,
                  height: 1.4,
                  color: FlatLensColors.mutedOf(context),
                ),
              ),
              const SizedBox(height: 18),
              content,
            ],
          ),
          bottomNavigationBar: Material(
            color: FlatLensColors.sheetOf(context),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                child: Row(
                  children: <Widget>[
                    if (_step > 0) ...<Widget>[
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => setState(() => _step--),
                          child: Text(l10n.guidedBack),
                        ),
                      ),
                      const SizedBox(width: 12),
                    ],
                    Expanded(
                      flex: 2,
                      child: FilledButton(
                        onPressed: isLast ? () => _finish(visit) : () => setState(() => _step++),
                        child: Text(isLast ? l10n.guidedFinish : l10n.guidedNext),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
