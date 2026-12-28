import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../core/acoustics.dart';
import '../core/l10n_helpers.dart';
import '../core/scoring_engine.dart';
import '../l10n/app_localizations.dart';
import '../models/visit.dart';
import '../services/noise_sampler.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/noise_wave_painter.dart';

/// Readings are saved as soon as they are taken, so leaving the screen never
/// loses one.
class NoiseMeterScreen extends StatefulWidget {
  const NoiseMeterScreen({
    super.key,
    required this.visit,
    required this.calibrationOffsetDb,
    required this.onSave,
    this.sampler,
  });

  final FlatVisit visit;
  final double calibrationOffsetDb;
  final Future<void> Function(FlatVisit updated) onSave;
  final NoiseSampler? sampler;

  @override
  State<NoiseMeterScreen> createState() => _NoiseMeterScreenState();
}

class _NoiseMeterScreenState extends State<NoiseMeterScreen> {
  static const int _seconds = 10;

  late final NoiseSampler _sampler = widget.sampler ?? MicNoiseSampler();
  late FlatVisit _visit = widget.visit;
  DaySlot _slot = DaySlot.forHour(DateTime.now().hour);
  StreamSubscription<double>? _sub;
  Timer? _countdown;

  bool _closed = true;
  bool _starting = false;
  bool _measuring = false;
  int _secondsLeft = _seconds;
  String? _error;
  double? _dragging;
  final List<double> _samples = <double>[];

  NoiseReading get _reading => _visit.readingFor(_slot);

  @override
  void dispose() {
    _countdown?.cancel();
    _sub?.cancel();
    _sampler.stop();
    super.dispose();
  }

  Future<void> _start() async {
    if (_starting || _measuring) return;
    final denied = AppLocalizations.of(context)!.micPermissionDenied;
    _starting = true;
    final granted = await _sampler.ensurePermission();
    _starting = false;
    if (!mounted) return;
    if (!granted) {
      setState(() => _error = denied);
      return;
    }

    setState(() {
      _error = null;
      _samples.clear();
      _measuring = true;
      _secondsLeft = _seconds;
    });
    _sub = _sampler.startStream(calibrationOffsetDb: widget.calibrationOffsetDb).listen(
      (db) {
        if (mounted) setState(() => _samples.add(db));
      },
      onError: (Object _) {
        if (!mounted) return;
        setState(() => _error = denied);
        _stop();
      },
    );
    _countdown = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_secondsLeft <= 1) {
        _stop();
      } else {
        setState(() => _secondsLeft -= 1);
      }
    });
  }

  Future<void> _stop() async {
    if (!_measuring) return;
    _countdown?.cancel();
    setState(() => _measuring = false);
    await _sub?.cancel();
    _sub = null;
    await _sampler.stop();
    final average = equivalentLevel(_samples);
    if (average != null) await _record(average, _samples.reduce(math.max));
  }

  Future<void> _record(double? average, double? peak) async {
    final r = _reading;
    _visit = _visit.withReading(
      _closed
          ? NoiseReading(
              slot: _slot,
              closedAvg: average,
              closedPeak: peak,
              openAvg: r.openAvg,
              openPeak: r.openPeak,
            )
          : NoiseReading(
              slot: _slot,
              closedAvg: r.closedAvg,
              closedPeak: r.closedPeak,
              openAvg: average,
              openPeak: peak,
            ),
    );
    if (mounted) setState(() {});
    await widget.onSave(_visit);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final muted = FlatLensColors.mutedOf(context);
    final saved = _closed ? _reading.closedAvg : _reading.openAvg;
    final savedPeak = _closed ? _reading.closedPeak : _reading.openPeak;
    final live = _measuring;
    final average = _dragging ?? (live ? equivalentLevel(_samples) : saved);
    final peak = live ? (_samples.isEmpty ? null : _samples.reduce(math.max)) : savedPeak;
    final color = FlatLensColors.noiseColor(context, average);
    final insulation = _reading.insulation;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.noiseMeterTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: <Widget>[
          Section(
            title: l10n.slotLabel,
            note: l10n.slotWorstNote,
            child: Wrap(
              spacing: 8,
              children: <Widget>[
                for (final slot in DaySlot.values)
                  ChoiceChip(
                    avatar: _visit.readingFor(slot).isEmpty
                        ? null
                        : Icon(
                            Icons.check_rounded,
                            size: 17,
                            color: slot == _slot
                                ? Theme.of(context).colorScheme.onPrimary
                                : FlatLensColors.goodOf(context),
                          ),
                    label: Text(l10n.slotLabelFor(slot)),
                    selected: slot == _slot,
                    onSelected: live
                        ? null
                        : (_) => setState(() {
                              _slot = slot;
                              _samples.clear();
                            }),
                  ),
              ],
            ),
          ),
          SegmentedButton<bool>(
            showSelectedIcon: false,
            segments: <ButtonSegment<bool>>[
              ButtonSegment<bool>(value: true, label: Text(l10n.windowClosed)),
              ButtonSegment<bool>(value: false, label: Text(l10n.windowOpen)),
            ],
            selected: <bool>{_closed},
            onSelectionChanged: live
                ? null
                : (sel) => setState(() {
                      _closed = sel.first;
                      _samples.clear();
                    }),
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      Expanded(
                        child: Text.rich(
                          TextSpan(
                            text: average == null ? '—' : '${average.round()}',
                            style: AppTheme.metricStyle(
                              context,
                              fontSize: 68,
                              fontWeight: FontWeight.w800,
                              color: color,
                            ),
                            children: <InlineSpan>[
                              TextSpan(
                                text: ' dB',
                                style: AppTheme.metricStyle(context, fontSize: 20, color: muted),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: <Widget>[
                          if (average != null)
                            Text(
                              l10n.noiseBandLabel(ScoringEngine.noiseBandKey(average)),
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: color,
                              ),
                            ),
                          const SizedBox(height: 4),
                          Text(
                            peak == null ? '' : '${l10n.peakLabel}: ${peak.round()} dB',
                            style: TextStyle(fontSize: 14.5, color: muted),
                          ),
                          const SizedBox(height: 10),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  NoiseWaveVisualizer(samples: List<double>.of(_samples), height: 110),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: live ? _stop : _start,
                    icon: Icon(live ? Icons.stop_rounded : Icons.mic_rounded),
                    label: Text(
                      live ? '${l10n.stopMeasure} ($_secondsLeft s)' : l10n.measure10s,
                    ),
                  ),
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Text(
                        _error!,
                        style: TextStyle(fontSize: 14, color: FlatLensColors.badOf(context)),
                      ),
                    ),
                  const SizedBox(height: 16),
                  Text(l10n.manualDbOverride, style: TextStyle(fontSize: 14, color: muted)),
                  Slider(
                    min: 25,
                    max: 85,
                    divisions: 60,
                    label: '${(average ?? 42).round()} dB',
                    value: (average ?? 42).clamp(25.0, 85.0),
                    onChanged: live ? null : (value) => setState(() => _dragging = value),
                    onChangeEnd: (value) {
                      _dragging = null;
                      // Entered by hand, so there is no measured peak.
                      _record(value, null);
                    },
                  ),
                  if (saved != null && !live)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton(
                        onPressed: () {
                          _samples.clear();
                          _record(null, null);
                        },
                        child: Text(l10n.clearReading),
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (insulation != null)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Text(l10n.insulationLabel, style: const TextStyle(fontSize: 16)),
                  ),
                  Text(
                    '${insulation.round()} dB',
                    style: AppTheme.metricStyle(
                      context,
                      fontSize: 22,
                      color: insulation >= 10
                          ? FlatLensColors.goodOf(context)
                          : FlatLensColors.sunTextOf(context),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 18),
          Text(
            l10n.noiseDisclaimer,
            style: TextStyle(fontSize: 13.5, height: 1.4, color: muted),
          ),
          const SizedBox(height: 20),
          OutlinedButton(
            onPressed: live ? null : () => Navigator.of(context).pop(),
            child: Text(l10n.done),
          ),
        ],
      ),
    );
  }
}
