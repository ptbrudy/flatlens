import 'package:material_ui/material_ui.dart';

import '../core/scoring_engine.dart';
import '../core/solar_engine.dart';
import '../l10n/app_localizations.dart';
import '../models/visit.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/score_ring.dart';
import 'visit_cockpit_screen.dart';

enum _SortMode { score, cost, recent }

class VisitsScreen extends StatefulWidget {
  const VisitsScreen({
    super.key,
    required this.controller,
    required this.onCreateVisit,
  });

  final AppController controller;
  final VoidCallback onCreateVisit;

  @override
  State<VisitsScreen> createState() => _VisitsScreenState();
}

class _VisitsScreenState extends State<VisitsScreen> {
  String _query = '';
  _SortMode _sortMode = _SortMode.score;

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
        final settings = widget.controller.settings;
        final all = widget.controller.visits;

        final filtered = all.where((v) {
          if (_query.isEmpty) return true;
          final q = _query.toLowerCase();
          return v.title.toLowerCase().contains(q) ||
              v.neighborhood.toLowerCase().contains(q) ||
              v.address.toLowerCase().contains(q);
        }).toList();

        filtered.sort((a, b) {
          switch (_sortMode) {
            case _SortMode.score:
              return ScoringEngine.evaluate(b, settings)
                  .weightedTotal
                  .compareTo(ScoringEngine.evaluate(a, settings).weightedTotal);
            case _SortMode.cost:
              final ca = a.realMonthlyCost <= 0 ? double.infinity : a.realMonthlyCost;
              final cb = b.realMonthlyCost <= 0 ? double.infinity : b.realMonthlyCost;
              return ca.compareTo(cb);
            case _SortMode.recent:
              return b.updatedAt.compareTo(a.updatedAt);
          }
        });

        return Scaffold(
          appBar: AppBar(
            title: Row(
              children: <Widget>[
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: teal,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.architecture_rounded, color: Colors.white, size: 17),
                ),
                const SizedBox(width: 10),
                Text(l10n.appTitle),
              ],
            ),
          ),
          body: all.isEmpty
              ? Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Container(
                          width: 84,
                          height: 84,
                          decoration: BoxDecoration(
                            color: amber.withValues(alpha: 0.14),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.wb_sunny_outlined, size: 42, color: amber),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          l10n.emptyTitle,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: -0.4),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          l10n.emptySubtitle,
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 14, color: muted, height: 1.4),
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: widget.onCreateVisit,
                            icon: const Icon(Icons.add_rounded),
                            label: Text(l10n.startFirstVisit),
                          ),
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: () => widget.controller.loadSampleVisits(),
                            icon: const Icon(Icons.auto_awesome_outlined),
                            label: Text(l10n.loadSampleFlats),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : Column(
                  children: <Widget>[
                    // Search + sort bar
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                      child: Column(
                        children: <Widget>[
                          TextField(
                            decoration: InputDecoration(
                              hintText: l10n.searchHint,
                              prefixIcon: const Icon(Icons.search_rounded, size: 20),
                              isDense: true,
                            ),
                            onChanged: (val) => setState(() => _query = val),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: <Widget>[
                              ChoiceChip(
                                label: Text(l10n.sortScore),
                                selected: _sortMode == _SortMode.score,
                                visualDensity: VisualDensity.compact,
                                onSelected: (_) => setState(() => _sortMode = _SortMode.score),
                              ),
                              const SizedBox(width: 6),
                              ChoiceChip(
                                label: Text(l10n.sortCost),
                                selected: _sortMode == _SortMode.cost,
                                visualDensity: VisualDensity.compact,
                                onSelected: (_) => setState(() => _sortMode = _SortMode.cost),
                              ),
                              const SizedBox(width: 6),
                              ChoiceChip(
                                label: Text(l10n.sortRecent),
                                selected: _sortMode == _SortMode.recent,
                                visualDensity: VisualDensity.compact,
                                onSelected: (_) => setState(() => _sortMode = _SortMode.recent),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final visit = filtered[index];
                          final scores = ScoringEngine.evaluate(visit, settings);
                          final solar = visit.facadeAzimuth != null
                              ? SolarEngine.analyze(
                                  latitude: visit.latitude,
                                  facadeAzimuth: visit.facadeAzimuth!,
                                  obstruction: visit.obstruction,
                                )
                              : null;

                          return _VisitCard(
                            visit: visit,
                            score: scores.weightedTotal,
                            costText: visit.realMonthlyCost > 0
                                ? '${settings.formatMoney(visit.realMonthlyCost)}${l10n.perMonthShort}'
                                : '—',
                            solarText: solar != null
                                ? '${solar.cardinalDirection} · ${solar.winterHours.toStringAsFixed(1)}h'
                                : '—',
                            noiseText: visit.closedWindowAvgDb != null
                                ? '${visit.closedWindowAvgDb!.round()} dB'
                                : '—',
                            areaText: visit.areaSqm > 0 ? settings.formatArea(visit.areaSqm) : null,
                            defectLabel: visit.defectCount > 0 ? '${visit.defectCount} ${l10n.defectsShort}' : null,
                            amber: amber,
                            teal: teal,
                            terra: terra,
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => VisitCockpitScreen(
                                  visitId: visit.id,
                                  controller: widget.controller,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
        );
      },
    );
  }
}

class _VisitCard extends StatelessWidget {
  const _VisitCard({
    required this.visit,
    required this.score,
    required this.costText,
    required this.solarText,
    required this.noiseText,
    required this.areaText,
    required this.defectLabel,
    required this.amber,
    required this.teal,
    required this.terra,
    required this.onTap,
  });

  final FlatVisit visit;
  final double score;
  final String costText;
  final String solarText;
  final String noiseText;
  final String? areaText;
  final String? defectLabel;
  final Color amber;
  final Color teal;
  final Color terra;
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
          child: Row(
            children: <Widget>[
              ScoreRing(score: score, size: 60, strokeWidth: 5.0),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      visit.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                    ),
                    if (visit.neighborhood.isNotEmpty || areaText != null)
                      Text(
                        <String>[
                          if (visit.neighborhood.isNotEmpty) visit.neighborhood,
                          ?areaText,
                        ].join(' · '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12, color: muted),
                      ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 10,
                      runSpacing: 4,
                      children: <Widget>[
                        _SpecChip(icon: Icons.payments_outlined, text: costText, color: Theme.of(context).colorScheme.onSurface),
                        _SpecChip(icon: Icons.wb_sunny_outlined, text: solarText, color: amber),
                        _SpecChip(icon: Icons.graphic_eq_rounded, text: noiseText, color: teal),
                        if (defectLabel != null)
                          _SpecChip(icon: Icons.report_problem_outlined, text: defectLabel!, color: terra),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SpecChip extends StatelessWidget {
  const _SpecChip({required this.icon, required this.text, required this.color});

  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: 13, color: color),
        const SizedBox(width: 3),
        Text(
          text,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: color,
            fontFeatures: AppTheme.tabularFeatures,
          ),
        ),
      ],
    );
  }
}
