import 'package:material_ui/material_ui.dart';

import '../core/l10n_helpers.dart';
import '../core/number_input.dart';
import '../core/scoring_engine.dart';
import '../core/solar_engine.dart';
import '../l10n/app_localizations.dart';
import '../models/app_settings.dart';
import '../models/visit.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/radar_chart_painter.dart';
import '../widgets/sun_strip.dart';

class CompareScreen extends StatefulWidget {
  const CompareScreen({
    super.key,
    required this.controller,
  });

  final AppController controller;

  @override
  State<CompareScreen> createState() => _CompareScreenState();
}

class _CompareScreenState extends State<CompareScreen> {
  final Set<String> _selectedIds = <String>{};

  void _syncSelection(List<FlatVisit> visits) {
    final validIds = visits.map((v) => v.id).toSet();
    _selectedIds.removeWhere((id) => !validIds.contains(id));
    if (_selectedIds.isEmpty && visits.isNotEmpty) {
      // Start with the best three that are still in the running.
      final settings = widget.controller.settings;
      final candidates = visits.where((v) => v.status != VisitStatus.discarded).toList()
        ..sort(
          (a, b) => ScoringEngine.compare(
            ScoringEngine.evaluate(a, settings),
            ScoringEngine.evaluate(b, settings),
          ),
        );
      _selectedIds.addAll((candidates.isEmpty ? visits : candidates).take(3).map((v) => v.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final muted = FlatLensColors.mutedOf(context);
    final palette = <Color>[
      FlatLensColors.primaryOf(context),
      FlatLensColors.sunTextOf(context),
      FlatLensColors.badOf(context),
    ];

    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final visits = widget.controller.visits;
        final settings = widget.controller.settings;
        _syncSelection(visits);

        if (visits.length < 2) {
          return Scaffold(
            appBar: AppBar(title: Text(l10n.compareTitle)),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(Icons.balance_rounded, size: 54, color: muted),
                    const SizedBox(height: 14),
                    Text(
                      l10n.compareEmpty,
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 15, color: muted),
                    ),
                    const SizedBox(height: 18),
                    OutlinedButton.icon(
                      onPressed: () => widget.controller.loadSampleVisits(),
                      icon: const Icon(Icons.auto_awesome_outlined),
                      label: Text(l10n.loadSampleFlats),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        final selected = visits.where((v) => _selectedIds.contains(v.id)).toList();
        final ranked = selected
            .map((v) => (visit: v, scores: ScoringEngine.evaluate(v, settings)))
            .toList()
          ..sort((a, b) => ScoringEngine.compare(a.scores, b.scores));

        final series = <RadarSeries>[];
        for (int i = 0; i < ranked.length; i++) {
          series.add(
            RadarSeries(
              label: ranked[i].visit.title,
              values: ranked[i].scores.axisValues,
              color: palette[i % palette.length],
            ),
          );
        }

        return Scaffold(
          appBar: AppBar(title: Text(l10n.compareTitle)),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 36),
            children: <Widget>[
              Text(l10n.selectUpToThree, style: TextStyle(fontSize: 14.5, color: muted)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: visits.map((v) {
                  final isSelected = _selectedIds.contains(v.id);
                  return FilterChip(
                    label: Text(v.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                    selected: isSelected,
                    onSelected: (on) {
                      setState(() {
                        if (on) {
                          if (_selectedIds.length < 3) {
                            _selectedIds.add(v.id);
                          } else {
                            showMessage(context, l10n.compareLimit);
                          }
                        } else if (_selectedIds.length > 1) {
                          _selectedIds.remove(v.id);
                        }
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),

              // Radar Chart Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
                  child: Column(
                    children: <Widget>[
                      RadarChart(
                        size: 268,
                        axes: <String>[
                          l10n.axisLight,
                          l10n.axisSilence,
                          l10n.axisCost,
                          l10n.axisCondition,
                          l10n.axisLocation,
                        ],
                        series: series,
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 14,
                        runSpacing: 6,
                        alignment: WrapAlignment.center,
                        children: List<Widget>.generate(ranked.length, (i) {
                          final entry = ranked[i];
                          final color = palette[i % palette.length];
                          return Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Container(
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                              ),
                              const SizedBox(width: 5),
                              Flexible(
                                child: Text(
                                  entry.visit.title,
                                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                                ),
                              ),
                            ],
                          );
                        }),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Ranked Summary
              ...List<Widget>.generate(ranked.length, (i) {
                final entry = ranked[i];
                final color = palette[i % palette.length];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: color.withValues(alpha: 0.16),
                        child: Text(
                          '#${i + 1}',
                          style: TextStyle(fontWeight: FontWeight.w800, color: color, fontSize: 15),
                        ),
                      ),
                      title: Text(entry.visit.title, style: const TextStyle(fontWeight: FontWeight.w800)),
                      subtitle: Text(
                        entry.scores.isProvisional
                            ? '${l10n.provisionalScore}. ${l10n.measuredCount('${entry.scores.measuredCount}')}'
                            : '${settings.formatMoney(entry.visit.realMonthlyCost)}${l10n.perMonthShort}',
                        style: const TextStyle(fontFeatures: AppTheme.tabularFeatures),
                      ),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: <Widget>[
                          Text(
                            entry.scores.total?.round().toString() ?? '—',
                            style: AppTheme.metricStyle(context, fontSize: 22, color: color),
                          ),
                          if (i == 0 && ranked.length > 1 && !entry.scores.isProvisional)
                            Text(
                              l10n.winnerBadge,
                              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: color),
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
              const SizedBox(height: 14),

              // Live Priority Sliders
              Text(
                l10n.prioritiesTitle,
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
              ),
              Text(l10n.prioritiesSubtitle, style: TextStyle(fontSize: 14.5, color: muted)),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    children: <Widget>[
                      _WeightSlider(
                        label: l10n.axisLight,
                        value: settings.weights.light,
                        onChanged: (v) => _updateWeights(settings, settings.weights.copyWith(light: v)),
                      ),
                      _WeightSlider(
                        label: l10n.axisSilence,
                        value: settings.weights.silence,
                        onChanged: (v) => _updateWeights(settings, settings.weights.copyWith(silence: v)),
                      ),
                      _WeightSlider(
                        label: l10n.axisCost,
                        value: settings.weights.cost,
                        onChanged: (v) => _updateWeights(settings, settings.weights.copyWith(cost: v)),
                      ),
                      _WeightSlider(
                        label: l10n.axisCondition,
                        value: settings.weights.condition,
                        onChanged: (v) => _updateWeights(settings, settings.weights.copyWith(condition: v)),
                      ),
                      _WeightSlider(
                        label: l10n.axisLocation,
                        value: settings.weights.location,
                        onChanged: (v) => _updateWeights(settings, settings.weights.copyWith(location: v)),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // Side-by-Side Specs Table
              Text(
                l10n.comparisonTableTitle,
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Table(
                    columnWidths: const <int, TableColumnWidth>{
                      0: FlexColumnWidth(1.25),
                    },
                    children: <TableRow>[
                      TableRow(
                        children: <Widget>[
                          const SizedBox.shrink(),
                          ...ranked.map(
                            (e) => Padding(
                              padding: const EdgeInsets.only(bottom: 8, left: 4),
                              child: Text(
                                e.visit.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
                              ),
                            ),
                          ),
                        ],
                      ),
                      _specRow(
                        l10n.realMonthlyLabel,
                        ranked.map((e) => settings.formatMoney(e.visit.realMonthlyCost)).toList(),
                      ),
                      _specRow(
                        l10n.moveInCashLabel,
                        ranked.map((e) => settings.formatMoney(e.visit.moveInCashNeeded)).toList(),
                      ),
                      _specRow(
                        l10n.areaLabel,
                        ranked.map((e) => e.visit.areaSqm > 0 ? settings.formatArea(e.visit.areaSqm) : '—').toList(),
                      ),
                      TableRow(
                        children: <Widget>[
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 7),
                            child: Text(l10n.todaySun, style: const TextStyle(fontSize: 13.5)),
                          ),
                          ...ranked.map((e) {
                            final solar = SolarEngine.forVisit(e.visit);
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                              child: solar == null ? const Text('—') : SunStrip(day: solar.today),
                            );
                          }),
                        ],
                      ),
                      _specRow(
                        l10n.winterSun,
                        ranked.map((e) {
                          final solar = SolarEngine.forVisit(e.visit);
                          if (solar == null) return '—';
                          final directions = solar.directions.map(l10n.direction).join(', ');
                          return '${Figures.hours(solar.winterHours)} ($directions)';
                        }).toList(),
                      ),
                      _specRow(
                        l10n.windowClosed,
                        ranked.map((e) => e.visit.closedWindowAvgDb != null ? '${e.visit.closedWindowAvgDb!.round()} dB' : '—').toList(),
                      ),
                      _specRow(
                        l10n.commuteLabel,
                        ranked
                            .map((e) => e.visit.commuteMinutes > 0 ? '${e.visit.commuteMinutes} min' : '—')
                            .toList(),
                      ),
                      _specRow(
                        l10n.statusLabel,
                        ranked.map((e) => l10n.statusLabelFor(e.visit.status)).toList(),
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

  TableRow _specRow(String label, List<String> values) {
    return TableRow(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 7),
          child: Text(label, style: const TextStyle(fontSize: 13.5)),
        ),
        ...values.map(
          (v) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 4),
            child: Text(
              v,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, fontFeatures: AppTheme.tabularFeatures),
            ),
          ),
        ),
      ],
    );
  }

  void _updateWeights(AppSettings settings, ScoreWeights weights) {
    widget.controller.updateSettings(settings.copyWith(weights: weights));
  }
}

class _WeightSlider extends StatelessWidget {
  const _WeightSlider({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final double value;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        SizedBox(
          width: 88,
          child: Text(label, style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w500)),
        ),
        Expanded(
          child: Slider(
            min: 1,
            max: 5,
            divisions: 4,
            value: value.clamp(1.0, 5.0),
            onChanged: onChanged,
          ),
        ),
        SizedBox(
          width: 24,
          child: Text(
            value.round().toString(),
            textAlign: TextAlign.right,
            style: AppTheme.metricStyle(context, fontSize: 15),
          ),
        ),
      ],
    );
  }
}
