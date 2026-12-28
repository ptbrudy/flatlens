import 'dart:async';

import 'package:geolocator/geolocator.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../core/l10n_helpers.dart';
import '../core/number_input.dart';
import '../core/solar_engine.dart';
import '../l10n/app_localizations.dart';
import '../models/visit.dart';
import '../services/compass_service.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/solar_arc_painter.dart';
import '../widgets/sun_strip.dart';

class SolarVisorScreen extends StatefulWidget {
  const SolarVisorScreen({
    super.key,
    required this.visit,
    required this.onSave,
    this.compass,
  });

  final CompassService? compass;

  final FlatVisit visit;
  final Future<void> Function(FlatVisit updated) onSave;

  @override
  State<SolarVisorScreen> createState() => _SolarVisorScreenState();
}

class _SolarVisorScreenState extends State<SolarVisorScreen> {
  late final CompassService _compass = widget.compass ?? CompassService();
  StreamSubscription<CompassReading>? _sub;

  late List<FlatWindow> _windows;
  int _selected = 0;
  late double _latitude;
  late double _longitude;
  bool _followCompass = false;
  bool _magneticWarning = false;
  bool _locating = false;
  String? _statusMessage;

  @override
  void initState() {
    super.initState();
    _windows = widget.visit.windows.isEmpty
        ? <FlatWindow>[_newWindow()]
        : <FlatWindow>[...widget.visit.windows];
    _latitude = widget.visit.latitude;
    _longitude = widget.visit.longitude;
    _compass.start();
    _sub = _compass.readings.listen((reading) {
      if (!mounted) return;
      setState(() {
        _magneticWarning = reading.hasMagneticInterference;
        if (_followCompass) {
          _change(_window.copyWith(azimuth: reading.azimuthDegrees));
        }
      });
    });
  }

  FlatWindow get _window => _windows[_selected];

  FlatWindow _newWindow() => FlatWindow(id: const Uuid().v4(), azimuth: 180);

  void _change(FlatWindow window) => _windows[_selected] = window;

  void _addWindow() => setState(() {
        _windows.add(_newWindow());
        _selected = _windows.length - 1;
        _followCompass = false;
      });

  void _removeWindow() => setState(() {
        _windows.removeAt(_selected);
        _selected = 0;
        _followCompass = false;
      });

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
        if (mounted) setState(() => _statusMessage = l10n.gpsUnavailable);
        return;
      }
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) {
        if (mounted) setState(() => _statusMessage = l10n.gpsUnavailable);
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
        windows: _windows,
        latitude: _latitude,
        longitude: _longitude,
      ),
    );
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final window = _window;
    final selected = SolarEngine.analyzeWindows(
      latitude: _latitude,
      longitude: _longitude,
      windows: <FlatWindow>[window],
    );
    final home = _windows.length == 1
        ? selected
        : SolarEngine.analyzeWindows(
            latitude: _latitude,
            longitude: _longitude,
            windows: _windows,
          );
    final bad = FlatLensColors.badOf(context);
    final muted = FlatLensColors.mutedOf(context);
    final now = DateTime.now();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.solarVisorTitle),
        actions: <Widget>[TextButton(onPressed: _save, child: Text(l10n.save))],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: <Widget>[
          Wrap(
            spacing: 8,
            children: <Widget>[
              for (final (index, w) in _windows.indexed)
                ChoiceChip(
                  label: Text(
                    '${l10n.windowLabel(w, index)} (${l10n.direction(SolarEngine.cardinalFromDegrees(w.azimuth))})',
                  ),
                  selected: index == _selected,
                  onSelected: (_) => setState(() {
                    _selected = index;
                    _followCompass = false;
                  }),
                ),
              ActionChip(
                avatar: const Icon(Icons.add_rounded, size: 18),
                label: Text(l10n.windowAdd),
                onPressed: _addWindow,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            l10n.solarHint,
            style: TextStyle(fontSize: 14.5, height: 1.35, color: muted),
          ),
          if (_magneticWarning && _followCompass)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Icon(Icons.warning_amber_rounded, color: bad, size: 21),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.magneticWarning,
                      style: TextStyle(fontSize: 14, height: 1.35, color: bad),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 8),
          Center(
            child: SolarDial(
              analysis: selected,
              size: 300,
              directionLabel: l10n.direction,
              otherFacades: <double>[
                for (final (index, w) in _windows.indexed)
                  if (index != _selected) w.azimuth,
              ],
              onAzimuthDragged: (deg) => setState(() {
                _followCompass = false;
                _change(window.copyWith(azimuth: deg));
              }),
            ),
          ),
          const SizedBox(height: 4),
          SegmentedButton<bool>(
            segments: <ButtonSegment<bool>>[
              ButtonSegment<bool>(
                value: false,
                icon: const Icon(Icons.touch_app_rounded, size: 18),
                label: Text(l10n.manualDial),
              ),
              ButtonSegment<bool>(
                value: true,
                icon: const Icon(Icons.explore_rounded, size: 18),
                label: Text(l10n.followCompass),
              ),
            ],
            showSelectedIcon: false,
            selected: <bool>{_followCompass},
            onSelectionChanged: (sel) => setState(() => _followCompass = sel.first),
          ),
          const SizedBox(height: 24),
          Section(
            title: _windows.length > 1 ? l10n.homeSun : l10n.sunProfileLabel(home.sunProfile),
            note: l10n.clockNote,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: <Widget>[
                    _SeasonBlock(label: l10n.summerSun, day: home.summer),
                    const SizedBox(height: 16),
                    _SeasonBlock(
                      label: l10n.todaySun,
                      day: home.today,
                      nowMinutes: now.hour * 60 + now.minute,
                    ),
                    const SizedBox(height: 16),
                    _SeasonBlock(label: l10n.winterSun, day: home.winter),
                  ],
                ),
              ),
            ),
          ),
          Section(
            title: l10n.obstructionLabel,
            child: SegmentedButton<ObstructionLevel>(
              showSelectedIcon: false,
              segments: <ButtonSegment<ObstructionLevel>>[
                for (final level in ObstructionLevel.values)
                  ButtonSegment<ObstructionLevel>(
                    value: level,
                    label: Text(l10n.obstructionLabelFor(level)),
                  ),
              ],
              selected: <ObstructionLevel>{window.obstruction},
              onSelectionChanged: (sel) =>
                  setState(() => _change(window.copyWith(obstruction: sel.first))),
            ),
          ),
          SavedTextField(
            key: ValueKey<String>(window.id),
            label: l10n.windowName,
            hint: l10n.windowDefaultName('${_selected + 1}'),
            value: window.name,
            onChanged: (text) => setState(() => _change(_window.copyWith(name: text.trim()))),
          ),
          if (_windows.length > 1)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                style: TextButton.styleFrom(foregroundColor: bad),
                onPressed: _removeWindow,
                icon: const Icon(Icons.delete_outline_rounded, size: 20),
                label: Text(l10n.windowRemove),
              ),
            ),
          const SizedBox(height: 24),
          Section(
            title: l10n.locationLatLabel,
            action: TextButton.icon(
              onPressed: _locating ? null : _fetchGps,
              icon: _locating
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.my_location_rounded, size: 18),
              label: Text(l10n.useGps),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                if (_statusMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text(_statusMessage!, style: TextStyle(fontSize: 14, color: bad)),
                  ),
                Wrap(
                  spacing: 8,
                  children: <Widget>[
                    for (final city in kCityPresets)
                      ChoiceChip(
                        label: Text(city.name),
                        selected: (_latitude - city.latitude).abs() < 0.3 &&
                            (_longitude - city.longitude).abs() < 0.3,
                        onSelected: (_) => setState(() {
                          _latitude = city.latitude;
                          _longitude = city.longitude;
                          _statusMessage = null;
                        }),
                      ),
                  ],
                ),
              ],
            ),
          ),
          FilledButton(onPressed: _save, child: Text(l10n.saveSolar)),
        ],
      ),
    );
  }
}

class _SeasonBlock extends StatelessWidget {
  const _SeasonBlock({required this.label, required this.day, this.nowMinutes});

  final String label;
  final SolarDay day;
  final int? nowMinutes;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: <Widget>[
            Text(label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                day.formatted ?? l10n.sunNone,
                textAlign: TextAlign.right,
                style: TextStyle(
                  fontSize: 14,
                  color: FlatLensColors.mutedOf(context),
                  fontFeatures: AppTheme.tabularFeatures,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              Figures.hours(day.hours),
              style: AppTheme.metricStyle(context, fontSize: 20),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SunStrip(day: day, height: 20, showHours: true, nowMinutes: nowMinutes),
      ],
    );
  }
}
