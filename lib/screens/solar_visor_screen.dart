import 'dart:async';

import 'package:geolocator/geolocator.dart';
import 'package:material_ui/material_ui.dart';

import '../core/l10n_helpers.dart';
import '../core/solar_engine.dart';
import '../l10n/app_localizations.dart';
import '../models/visit.dart';
import '../services/compass_service.dart';
import '../theme/app_theme.dart';
import '../widgets/solar_arc_painter.dart';

class SolarVisorScreen extends StatefulWidget {
  const SolarVisorScreen({
    super.key,
    required this.visit,
    required this.onSave,
  });

  final FlatVisit visit;
  final Future<void> Function(FlatVisit updated) onSave;

  @override
  State<SolarVisorScreen> createState() => _SolarVisorScreenState();
}

class _SolarVisorScreenState extends State<SolarVisorScreen> {
  final CompassService _compass = CompassService();
  StreamSubscription<CompassReading>? _sub;

  late double _azimuth;
  late double _latitude;
  late double _longitude;
  late ObstructionLevel _obstruction;
  bool _followCompass = false;
  bool _magneticWarning = false;
  bool _locating = false;
  String? _statusMessage;

  @override
  void initState() {
    super.initState();
    _azimuth = widget.visit.facadeAzimuth ?? 180.0;
    _latitude = widget.visit.latitude;
    _longitude = widget.visit.longitude;
    _obstruction = widget.visit.obstruction;
    _compass.start();
    _sub = _compass.readings.listen((reading) {
      if (!mounted) return;
      setState(() {
        _magneticWarning = reading.hasMagneticInterference;
        if (_followCompass) {
          _azimuth = reading.azimuthDegrees;
        }
      });
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    _compass.dispose();
    super.dispose();
  }

  Future<void> _fetchGps() async {
    final l10n = AppLocalizations.of(context)!;
    setState(() {
      _locating = true;
      _statusMessage = null;
    });
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) {
        setState(() => _statusMessage = l10n.gpsUnavailable);
        return;
      }
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) {
        setState(() => _statusMessage = l10n.gpsUnavailable);
        return;
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 8),
        ),
      );
      if (!mounted) return;
      setState(() {
        _latitude = pos.latitude;
        _longitude = pos.longitude;
      });
    } catch (_) {
      if (mounted) {
        setState(() => _statusMessage = l10n.gpsUnavailable);
      }
    } finally {
      if (mounted) {
        setState(() => _locating = false);
      }
    }
  }

  Future<void> _save() async {
    await widget.onSave(
      widget.visit.copyWith(
        facadeAzimuth: _azimuth,
        latitude: _latitude,
        longitude: _longitude,
        obstruction: _obstruction,
      ),
    );
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final analysis = SolarEngine.analyze(
      latitude: _latitude,
      facadeAzimuth: _azimuth,
      obstruction: _obstruction,
    );
    final amber = FlatLensColors.amberOf(context);
    final teal = FlatLensColors.tealOf(context);
    final terra = FlatLensColors.terraOf(context);
    final muted = FlatLensColors.mutedOf(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.solarVisorTitle),
        actions: <Widget>[
          TextButton(
            onPressed: _save,
            child: Text(l10n.save, style: const TextStyle(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: <Widget>[
          // Hemisphere pill & hint
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: amber.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                analysis.isSouthernHemisphere
                    ? l10n.southHemisphereBadge
                    : l10n.northHemisphereBadge,
                style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: amber),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.solarHint,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12.5, color: muted),
          ),
          if (_magneticWarning && _followCompass) ...<Widget>[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: terra.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: terra.withValues(alpha: 0.4)),
              ),
              child: Row(
                children: <Widget>[
                  Icon(Icons.warning_amber_rounded, color: terra, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.magneticWarning,
                      style: TextStyle(fontSize: 12, color: terra, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),

          // Interactive Dual-Solstice Solar Dial
          Center(
            child: SolarDial(
              analysis: analysis,
              size: 290,
              onAzimuthDragged: (deg) {
                setState(() {
                  _followCompass = false;
                  _azimuth = deg;
                });
              },
            ),
          ),
          const SizedBox(height: 12),

          // Live Compass vs Manual toggle
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              ChoiceChip(
                avatar: const Icon(Icons.touch_app_rounded, size: 16),
                label: Text(l10n.manualDial),
                selected: !_followCompass,
                onSelected: (_) => setState(() => _followCompass = false),
              ),
              const SizedBox(width: 10),
              ChoiceChip(
                avatar: const Icon(Icons.explore_rounded, size: 16),
                label: Text(l10n.followCompass),
                selected: _followCompass,
                onSelected: (_) => setState(() => _followCompass = true),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Summer / Winter Direct Sun Readout Cards
          Row(
            children: <Widget>[
              Expanded(
                child: _SunStatCard(
                  label: l10n.summerSun,
                  hours: analysis.summerHours,
                  window: analysis.summerWindow?.formatted,
                  color: amber,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _SunStatCard(
                  label: l10n.winterSun,
                  hours: analysis.winterHours,
                  window: analysis.winterWindow?.formatted,
                  color: teal,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Center(
            child: Text(
              '${l10n.sunProfileLabel(analysis.sunProfile)} · ${l10n.todaySun}: ${analysis.todayHours.toStringAsFixed(1)} h',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.onSurface,
                fontFeatures: AppTheme.tabularFeatures,
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Obstruction level selector
          Text(
            l10n.obstructionLabel.toUpperCase(),
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1.0, color: muted),
          ),
          const SizedBox(height: 8),
          SegmentedButton<ObstructionLevel>(
            segments: ObstructionLevel.values
                .map(
                  (level) => ButtonSegment<ObstructionLevel>(
                    value: level,
                    label: Text(l10n.obstructionLabelFor(level)),
                  ),
                )
                .toList(),
            selected: <ObstructionLevel>{_obstruction},
            onSelectionChanged: (sel) => setState(() => _obstruction = sel.first),
          ),
          const SizedBox(height: 20),

          // Latitude / City preset picker
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(
                l10n.locationLatLabel.toUpperCase(),
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1.0, color: muted),
              ),
              TextButton.icon(
                onPressed: _locating ? null : _fetchGps,
                icon: _locating
                    ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.my_location_rounded, size: 16),
                label: Text(l10n.useGps),
              ),
            ],
          ),
          if (_statusMessage != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(_statusMessage!, style: TextStyle(fontSize: 12, color: terra)),
            ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: kCityPresets.map((city) {
              final selected = (_latitude - city.latitude).abs() < 0.05;
              return ChoiceChip(
                label: Text(city.name),
                selected: selected,
                onSelected: (_) => setState(() {
                  _latitude = city.latitude;
                  _longitude = city.longitude;
                  _statusMessage = null;
                }),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.check_rounded),
            label: Text(l10n.saveSolar),
          ),
        ],
      ),
    );
  }
}

class _SunStatCard extends StatelessWidget {
  const _SunStatCard({
    required this.label,
    required this.hours,
    required this.window,
    required this.color,
  });

  final String label;
  final double hours;
  final String? window;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final muted = FlatLensColors.mutedOf(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                ),
                const SizedBox(width: 6),
                Text(
                  label.toUpperCase(),
                  style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, letterSpacing: 0.8, color: muted),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              '${hours.toStringAsFixed(1)} h',
              style: AppTheme.metricStyle(context, fontSize: 28, color: color),
            ),
            const SizedBox(height: 2),
            Text(
              window ?? '—',
              style: TextStyle(
                fontSize: 12,
                color: muted,
                fontFeatures: AppTheme.tabularFeatures,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
