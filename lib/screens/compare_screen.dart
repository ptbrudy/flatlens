import 'package:material_ui/material_ui.dart';

import '../core/scoring_engine.dart';
import '../core/solar_engine.dart';
import '../l10n/app_localizations.dart';
import '../models/app_settings.dart';
import '../models/visit.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/radar_chart_painter.dart';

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
      for (final v in visits.take(3)) {
        _selectedIds.add(v.id);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final muted = FlatLensColors.mutedOf(context);
    final palette = <Color>[
      FlatLensColors.tealOf(context),
      FlatLensColors.amberOf(context),
      FlatLensColors.terraOf(context),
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
                    Icon(Icons.radar_rounded, size: 54, color: muted),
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
          ..sort((a, b) => b.scores.weightedTotal.compareTo(a.scores.weightedTotal));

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
              Text(
                l10n.selectUpToThree.toUpperCase(),
                style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, letterSpacing: 1.0, color: muted),
              ),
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
                              Text(
                                '${entry.visit.title} (${entry.scores.weightedTotal.round()})',
                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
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
                          style: TextStyle(fontWeight: FontWeight.w800, color: color, fontSize: 13),
                        ),
                      ),
                      title: Text(entry.visit.title, style: const TextStyle(fontWeight: FontWeight.w800)),
                      subtitle: Text(
                        '${settings.formatMoney(entry.visit.realMonthlyCost)}${l10n.perMonthShort} · ${entry.visit.closedWindowAvgDb != null ? '${entry.visit.closedWindowAvgDb!.round()} dB' : '—'}',
                        style: const TextStyle(fontFeatures: AppTheme.tabularFeatures),
                      ),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: <Widget>[
                          Text(
                            entry.scores.weightedTotal.round().toString(),
                            style: AppTheme.metricStyle(context, fontSize: 22, color: color),
                          ),
                          if (i == 0)
                            Text(
                              l10n.winnerBadge,
                              style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: color, letterSpacing: 0.8),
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
                l10n.prioritiesTitle.toUpperCase(),
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1.0, color: muted),
              ),
              Text(l10n.prioritiesSubtitle, style: TextStyle(fontSize: 12, color: muted)),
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
                l10n.comparisonTableTitle.toUpperCase(),
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1.0, color: muted),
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
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800),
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
                      _specRow(
                        l10n.winterSun,
                        ranked.map((e) {
                          if (e.visit.facadeAzimuth == null) return '—';
                          final s = SolarEngine.analyze(
                            latitude: e.visit.latitude,
                            facadeAzimuth: e.visit.facadeAzimuth!,
                            obstruction: e.visit.obstruction,
                          );
                          return '${s.winterHours.toStringAsFixed(1)} h (${s.cardinalDirection})';
                        }).toList(),
                      ),
                      _specRow(
                        l10n.windowClosed,
                        ranked.map((e) => e.visit.closedWindowAvgDb != null ? '${e.visit.closedWindowAvgDb!.round()} dB' : '—').toList(),
                      ),
                      _specRow(
                        l10n.commuteLabel,
                        ranked.map((e) => '${e.visit.commuteMinutes} min').toList(),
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
          child: Text(label, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600)),
        ),
        ...values.map(
          (v) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 4),
            child: Text(
              v,
              style: const TextStyle(fontSize: 11.5, fontFeatures: AppTheme.tabularFeatures),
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
          width: 82,
          child: Text(label, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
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
            style: AppTheme.metricStyle(context, fontSize: 13),
          ),
        ),
      ],
    );
  }
}
