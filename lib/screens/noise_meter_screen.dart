import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../core/l10n_helpers.dart';
import '../core/scoring_engine.dart';
import '../l10n/app_localizations.dart';
import '../models/visit.dart';
import '../services/noise_sampler.dart';
import '../theme/app_theme.dart';
import '../widgets/noise_wave_painter.dart';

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
  late final NoiseSampler _sampler;
  StreamSubscription<double>? _sub;
  Timer? _countdownTimer;

  bool _isClosedMode = true;
  bool _isMeasuring = false;
  int _secondsLeft = 10;
  String? _errorText;
  final List<double> _samples = <double>[];

  double? _closedAvg;
  double? _closedPeak;
  double? _openAvg;
  double? _openPeak;

  @override
  void initState() {
    super.initState();
    _sampler = widget.sampler ?? MicNoiseSampler();
    _closedAvg = widget.visit.closedWindowAvgDb;
    _closedPeak = widget.visit.closedWindowPeakDb;
    _openAvg = widget.visit.openWindowAvgDb;
    _openPeak = widget.visit.openWindowPeakDb;
  }

  @override
  void dispose() {
    _stopMeasurement();
    super.dispose();
  }

  Future<void> _startMeasurement() async {
    final l10n = AppLocalizations.of(context)!;
    setState(() {
      _errorText = null;
    });

    final granted = await _sampler.ensurePermission();
    if (!granted) {
      if (mounted) {
        setState(() => _errorText = l10n.micPermissionDenied);
      }
      return;
    }

    _samples.clear();
    setState(() {
      _isMeasuring = true;
      _secondsLeft = 10;
    });

    _sub = _sampler
        .startStream(calibrationOffsetDb: widget.calibrationOffsetDb)
        .listen(
          (db) {
            if (!mounted) return;
            setState(() {
              _samples.add(db);
              _updateActiveReadingFromSamples();
            });
          },
          onError: (_) {
            if (mounted) {
              setState(() => _errorText = l10n.micPermissionDenied);
              _stopMeasurement();
            }
          },
        );

    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_secondsLeft <= 1) {
        _stopMeasurement();
      } else {
        setState(() => _secondsLeft -= 1);
      }
    });
  }

  void _updateActiveReadingFromSamples() {
    if (_samples.isEmpty) return;
    final avg = _samples.reduce((a, b) => a + b) / _samples.length;
    final peak = _samples.reduce((a, b) => a > b ? a : b);
    if (_isClosedMode) {
      _closedAvg = avg;
      _closedPeak = peak;
    } else {
      _openAvg = avg;
      _openPeak = peak;
    }
  }

  Future<void> _stopMeasurement() async {
    _countdownTimer?.cancel();
    _countdownTimer = null;
    await _sub?.cancel();
    _sub = null;
    await _sampler.stop();
    if (mounted) {
      setState(() => _isMeasuring = false);
    }
  }

  Future<void> _save() async {
    await _stopMeasurement();
    await widget.onSave(
      widget.visit.copyWith(
        closedWindowAvgDb: _closedAvg,
        closedWindowPeakDb: _closedPeak,
        openWindowAvgDb: _openAvg,
        openWindowPeakDb: _openPeak,
      ),
    );
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final activeAvg = _isClosedMode ? _closedAvg : _openAvg;
    final activePeak = _isClosedMode ? _closedPeak : _openPeak;
    final delta = (_openAvg != null && _closedAvg != null) ? (_openAvg! - _closedAvg!) : null;
    final muted = FlatLensColors.mutedOf(context);
    final teal = FlatLensColors.tealOf(context);
    final amber = FlatLensColors.amberOf(context);
    final terra = FlatLensColors.terraOf(context);

    final activeColor = activeAvg == null
        ? muted
        : activeAvg < 42
            ? teal
            : activeAvg < 60
                ? amber
                : terra;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.noiseMeterTitle),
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
          // Closed vs Open window segmented switch
          SegmentedButton<bool>(
            segments: <ButtonSegment<bool>>[
              ButtonSegment<bool>(
                value: true,
                icon: const Icon(Icons.sensor_window_rounded, size: 18),
                label: Text(l10n.windowClosed),
              ),
              ButtonSegment<bool>(
                value: false,
                icon: const Icon(Icons.air_rounded, size: 18),
                label: Text(l10n.windowOpen),
              ),
            ],
            selected: <bool>{_isClosedMode},
            onSelectionChanged: _isMeasuring
                ? null
                : (sel) => setState(() {
                      _isClosedMode = sel.first;
                      _samples.clear();
                    }),
          ),
          const SizedBox(height: 16),

          // Live instrument readout card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: <Widget>[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            l10n.avgLabel,
                            style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, letterSpacing: 1.0, color: muted),
                          ),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: <Widget>[
                              Text(
                                activeAvg != null ? activeAvg.round().toString() : '--',
                                style: AppTheme.metricStyle(context, fontSize: 52, color: activeColor),
                              ),
                              const SizedBox(width: 4),
                              Text('dB', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: muted)),
                            ],
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: <Widget>[
                          Text(
                            l10n.peakLabel,
                            style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, letterSpacing: 1.0, color: muted),
                          ),
                          Text(
                            activePeak != null ? '${activePeak.round()} dB' : '--',
                            style: AppTheme.metricStyle(context, fontSize: 22),
                          ),
                          if (activeAvg != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Text(
                                l10n.noiseBandLabel(ScoringEngine.noiseBandKey(activeAvg)),
                                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: activeColor),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  NoiseWaveVisualizer(samples: _samples, height: 120),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _isMeasuring ? _stopMeasurement : _startMeasurement,
                      style: FilledButton.styleFrom(
                        backgroundColor: _isMeasuring ? terra : teal,
                      ),
                      icon: Icon(_isMeasuring ? Icons.stop_rounded : Icons.mic_rounded),
                      label: Text(
                        _isMeasuring
                            ? '${l10n.measuring} (${_secondsLeft}s) · ${l10n.stopMeasure}'
                            : l10n.measure10s,
                      ),
                    ),
                  ),
                  if (_errorText != null) ...<Widget>[
                    const SizedBox(height: 10),
                    Text(_errorText!, style: TextStyle(fontSize: 12, color: terra)),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Manual fallback slider (useful in quiet demo/denied mic/manual entry)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Text(
                        l10n.manualDbOverride,
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                      ),
                      Text(
                        activeAvg != null ? '${activeAvg.round()} dB' : '—',
                        style: AppTheme.metricStyle(context, fontSize: 14, color: activeColor),
                      ),
                    ],
                  ),
                  Slider(
                    min: 25,
                    max: 85,
                    divisions: 60,
                    value: (activeAvg ?? 42).clamp(25.0, 85.0),
                    onChanged: _isMeasuring
                        ? null
                        : (val) {
                            setState(() {
                              if (_isClosedMode) {
                                _closedAvg = val;
                                _closedPeak = (_closedPeak ?? val) < val ? val : _closedPeak;
                              } else {
                                _openAvg = val;
                                _openPeak = (_openPeak ?? val) < val ? val : _openPeak;
                              }
                            });
                          },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Summary row for both measurements + insulation delta
          Row(
            children: <Widget>[
              Expanded(
                child: _NoiseMiniSummary(
                  label: l10n.windowClosed,
                  avg: _closedAvg,
                  peak: _closedPeak,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _NoiseMiniSummary(
                  label: l10n.windowOpen,
                  avg: _openAvg,
                  peak: _openPeak,
                ),
              ),
            ],
          ),
          if (delta != null) ...<Widget>[
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                leading: Icon(Icons.shield_outlined, color: teal),
                title: Text(l10n.insulationLabel, style: const TextStyle(fontWeight: FontWeight.w700)),
                trailing: Text(
                  '-${delta.round()} dB',
                  style: AppTheme.metricStyle(context, fontSize: 20, color: delta >= 10 ? teal : amber),
                ),
              ),
            ),
          ],
          const SizedBox(height: 14),
          Text(
            l10n.noiseDisclaimer,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11.5, color: muted),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.check_rounded),
            label: Text(l10n.saveNoise),
          ),
        ],
      ),
    );
  }
}

class _NoiseMiniSummary extends StatelessWidget {
  const _NoiseMiniSummary({
    required this.label,
    required this.avg,
    required this.peak,
  });

  final String label;
  final double? avg;
  final double? peak;

  @override
  Widget build(BuildContext context) {
    final muted = FlatLensColors.mutedOf(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: muted)),
            const SizedBox(height: 4),
            Text(
              avg != null ? '${avg!.round()} dB' : '—',
              style: AppTheme.metricStyle(context, fontSize: 22),
            ),
            Text(
              peak != null ? 'max ${peak!.round()} dB' : '—',
              style: TextStyle(fontSize: 11, color: muted, fontFeatures: AppTheme.tabularFeatures),
            ),
          ],
        ),
      ),
    );
  }
}
