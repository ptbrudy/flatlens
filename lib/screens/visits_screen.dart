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
import '../widgets/score_ring.dart';
import '../widgets/sun_strip.dart';
import '../widgets/visit_cover.dart';
import 'visit_cockpit_screen.dart';

enum _SortMode { score, cost, recent }

class VisitsScreen extends StatefulWidget {
  const VisitsScreen({super.key, required this.controller, required this.onCreateVisit});

  final AppController controller;
  final VoidCallback onCreateVisit;

  @override
  State<VisitsScreen> createState() => _VisitsScreenState();
}

class _VisitsScreenState extends State<VisitsScreen> {
  final TextEditingController _search = TextEditingController();
  _SortMode _sortMode = _SortMode.score;
  VisitStatus? _status;
  bool _onlyFavorites = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _open(FlatVisit visit) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => VisitCockpitScreen(visitId: visit.id, controller: widget.controller),
      ),
    );
  }

  List<FlatVisit> _visible(List<FlatVisit> all, AppSettings settings) {
    final query = _search.text.trim().toLowerCase();
    final list = all.where((v) {
      if (_status != null && v.status != _status) return false;
      if (_onlyFavorites && !v.isFavorite) return false;
      return query.isEmpty ||
          v.title.toLowerCase().contains(query) ||
          v.neighborhood.toLowerCase().contains(query) ||
          v.address.toLowerCase().contains(query);
    }).toList();

    double cost(FlatVisit v) => v.realMonthlyCost <= 0 ? double.infinity : v.realMonthlyCost;
    switch (_sortMode) {
      case _SortMode.score:
        final scores = <String, VisitScores>{
          for (final v in list) v.id: ScoringEngine.evaluate(v, settings),
        };
        list.sort((a, b) => ScoringEngine.compare(scores[a.id]!, scores[b.id]!));
      case _SortMode.cost:
        list.sort((a, b) => cost(a).compareTo(cost(b)));
      case _SortMode.recent:
        list.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    }
    // Ruled-out flats stay at the end unless they are what is being looked at.
    if (_status == null) {
      return <FlatVisit>[
        ...list.where((v) => v.status != VisitStatus.discarded),
        ...list.where((v) => v.status == VisitStatus.discarded),
      ];
    }
    return list;
  }

  FlatVisit? _nextAppointment(List<FlatVisit> all) {
    final now = DateTime.now().subtract(const Duration(hours: 1));
    final upcoming = all
        .where((v) =>
            v.status == VisitStatus.toVisit &&
            v.appointmentAt != null &&
            v.appointmentAt!.isAfter(now))
        .toList()
      ..sort((a, b) => a.appointmentAt!.compareTo(b.appointmentAt!));
    return upcoming.isEmpty ? null : upcoming.first;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final all = widget.controller.visits;
        final settings = widget.controller.settings;
        if (all.isEmpty) {
          return _EmptyState(
            loadFailed: widget.controller.loadFailed,
            onCreate: widget.onCreateVisit,
            onLoadSamples: widget.controller.loadSampleVisits,
          );
        }

        final visible = _visible(all, settings);
        final next = _nextAppointment(all);

        return Scaffold(
          appBar: AppBar(
            title: Text(l10n.appTitle),
            actions: <Widget>[
              PopupMenuButton<_SortMode>(
                initialValue: _sortMode,
                onSelected: (mode) => setState(() => _sortMode = mode),
                itemBuilder: (_) => <PopupMenuEntry<_SortMode>>[
                  for (final mode in _SortMode.values)
                    PopupMenuItem<_SortMode>(value: mode, child: Text(_sortLabel(l10n, mode))),
                ],
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    children: <Widget>[
                      Icon(
                        Icons.swap_vert_rounded,
                        size: 20,
                        color: FlatLensColors.primaryOf(context),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _sortLabel(l10n, _sortMode),
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: FlatLensColors.primaryOf(context),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.only(bottom: 96),
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 2, 16, 10),
                child: TextField(
                  controller: _search,
                  decoration: InputDecoration(
                    hintText: l10n.searchHint,
                    prefixIcon: const Icon(Icons.search_rounded, size: 21),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: <Widget>[
                    FilterChip(
                      avatar: Icon(
                        Icons.favorite_rounded,
                        size: 16,
                        color: _onlyFavorites
                            ? Theme.of(context).colorScheme.onPrimary
                            : FlatLensColors.primaryOf(context),
                      ),
                      label: Text(l10n.filterFavorites),
                      selected: _onlyFavorites,
                      onSelected: (on) => setState(() => _onlyFavorites = on),
                    ),
                    for (final status in VisitStatus.values)
                      Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: FilterChip(
                          label: Text(l10n.statusLabelFor(status)),
                          selected: _status == status,
                          onSelected: (on) => setState(() => _status = on ? status : null),
                        ),
                      ),
                  ],
                ),
              ),
              if (next != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                  child: _NextVisitBanner(visit: next, onTap: () => _open(next)),
                ),
              const SizedBox(height: 10),
              if (visible.isEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(32, 40, 32, 0),
                  child: Column(
                    children: <Widget>[
                      Text(
                        l10n.noResults,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 16, height: 1.4),
                      ),
                      const SizedBox(height: 12),
                      TextButton(
                        onPressed: () => setState(() {
                          _search.clear();
                          _status = null;
                          _onlyFavorites = false;
                        }),
                        child: Text(l10n.clearFilters),
                      ),
                    ],
                  ),
                ),
              for (final visit in visible)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: _VisitCard(
                    key: ValueKey<String>(visit.id),
                    visit: visit,
                    settings: settings,
                    onTap: () => _open(visit),
                    onToggleFavorite: () => widget.controller.upsertVisit(
                      visit.copyWith(isFavorite: !visit.isFavorite),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  String _sortLabel(AppLocalizations l10n, _SortMode mode) => switch (mode) {
        _SortMode.score => l10n.sortScore,
        _SortMode.cost => l10n.sortCost,
        _SortMode.recent => l10n.sortRecent,
      };
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.loadFailed,
    required this.onCreate,
    required this.onLoadSamples,
  });

  final bool loadFailed;
  final VoidCallback onCreate;
  final VoidCallback onLoadSamples;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final now = DateTime.now();
    return Scaffold(
      appBar: AppBar(title: Text(l10n.appTitle)),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: loadFailed
                ? Text(l10n.loadError, style: const TextStyle(fontSize: 17, height: 1.4))
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Card(
                        clipBehavior: Clip.antiAlias,
                        child: SizedBox(
                          height: 210,
                          child: VisitCover(
                            visit: FlatVisit(
                              id: '',
                              title: '',
                              createdAt: now,
                              updatedAt: now,
                              floor: 3,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        l10n.emptyTitle,
                        style: const TextStyle(
                          fontSize: 28,
                          height: 1.12,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.8,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        l10n.emptySubtitle,
                        style: TextStyle(
                          fontSize: 16,
                          height: 1.4,
                          color: FlatLensColors.mutedOf(context),
                        ),
                      ),
                      const SizedBox(height: 24),
                      FilledButton(onPressed: onCreate, child: Text(l10n.startFirstVisit)),
                      const SizedBox(height: 10),
                      OutlinedButton(onPressed: onLoadSamples, child: Text(l10n.loadSampleFlats)),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class _NextVisitBanner extends StatelessWidget {
  const _NextVisitBanner({required this.visit, required this.onTap});

  final FlatVisit visit;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.primary,
      borderRadius: BorderRadius.circular(6),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: <Widget>[
              Icon(Icons.event_rounded, color: scheme.onPrimary),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      '${l10n.nextVisitTitle}: ${visit.title}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: scheme.onPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      formatAppointment(context, visit.appointmentAt!),
                      style: TextStyle(fontSize: 14, color: scheme.onPrimary),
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

String formatAppointment(BuildContext context, DateTime at) {
  final material = MaterialLocalizations.of(context);
  final time = material.formatTimeOfDay(
    TimeOfDay.fromDateTime(at),
    alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
  );
  return '${material.formatMediumDate(at)}, $time';
}

class _VisitCard extends StatelessWidget {
  const _VisitCard({
    super.key,
    required this.visit,
    required this.settings,
    required this.onTap,
    required this.onToggleFavorite,
  });

  final FlatVisit visit;
  final AppSettings settings;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final muted = FlatLensColors.mutedOf(context);
    final scores = ScoringEngine.evaluate(visit, settings);
    final solar = SolarEngine.forVisit(visit);
    final place = <String>[
      if (visit.neighborhood.isNotEmpty) visit.neighborhood,
      if (visit.areaSqm > 0) settings.formatArea(visit.areaSqm),
    ].join(', ');

    return Opacity(
      opacity: visit.status == VisitStatus.discarded ? 0.62 : 1,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    SizedBox(width: 104, child: VisitCover(visit: visit)),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(14, 12, 4, 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Text(
                                        visit.title,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 17,
                                          height: 1.15,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: -0.2,
                                        ),
                                      ),
                                      if (place.isNotEmpty)
                                        Padding(
                                          padding: const EdgeInsets.only(top: 3),
                                          child: Text(
                                            place,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(fontSize: 13.5, color: muted),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: ScoreRing(
                                    score: scores.total,
                                    provisional: scores.isProvisional,
                                    size: 48,
                                    strokeWidth: 4,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: <Widget>[
                                Expanded(
                                  child: Wrap(
                                    spacing: 12,
                                    runSpacing: 4,
                                    crossAxisAlignment: WrapCrossAlignment.end,
                                    children: <Widget>[
                                      if (visit.realMonthlyCost > 0)
                                        Text(
                                          '${settings.formatMoney(visit.realMonthlyCost)}${l10n.perMonthShort}',
                                          style: AppTheme.metricStyle(context, fontSize: 16),
                                        ),
                                      if (visit.closedWindowAvgDb != null)
                                        Text(
                                          '${visit.closedWindowAvgDb!.round()} dB',
                                          style: AppTheme.metricStyle(
                                            context,
                                            fontSize: 16,
                                            color: FlatLensColors.noiseColor(
                                              context,
                                              visit.closedWindowAvgDb,
                                            ),
                                          ),
                                        ),
                                      Text(
                                        l10n.statusLabelFor(visit.status),
                                        style: TextStyle(fontSize: 13.5, color: muted),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  tooltip: visit.isFavorite ? l10n.favoriteRemove : l10n.favoriteAdd,
                                  icon: Icon(
                                    visit.isFavorite
                                        ? Icons.favorite_rounded
                                        : Icons.favorite_border_rounded,
                                    size: 21,
                                    color: visit.isFavorite
                                        ? FlatLensColors.primaryOf(context)
                                        : muted,
                                  ),
                                  onPressed: onToggleFavorite,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (solar != null)
                SunStrip(
                  day: solar.today,
                  height: 10,
                  semanticLabel: '${l10n.todaySun}: ${Figures.hours(solar.todayHours)}',
                ),
            ],
          ),
        ),
      ),
    );
  }
}
