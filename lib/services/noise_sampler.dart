import 'dart:async';

import 'package:noise_meter/noise_meter.dart';
import 'package:permission_handler/permission_handler.dart';

class NoiseSessionResult {
  const NoiseSessionResult({
    required this.averageDb,
    required this.peakDb,
    required this.samples,
  });

  final double averageDb;
  final double peakDb;
  final List<double> samples;
}

abstract class NoiseSampler {
  Future<bool> ensurePermission();
  Stream<double> startStream({double calibrationOffsetDb = 0});
  Future<void> stop();
}

class MicNoiseSampler implements NoiseSampler {
  NoiseMeter? _meter;
  StreamSubscription<NoiseReading>? _sub;
  StreamController<double>? _controller;

  @override
  Future<bool> ensurePermission() async {
    final status = await Permission.microphone.status;
    if (status.isGranted) return true;
    final requested = await Permission.microphone.request();
    return requested.isGranted;
  }

  @override
  Stream<double> startStream({double calibrationOffsetDb = 0}) {
    _controller?.close();
    final controller = StreamController<double>.broadcast();
    _controller = controller;
    _meter ??= NoiseMeter();

    try {
      _sub = _meter!.noise.listen(
        (reading) {
          final raw = reading.meanDecibel;
          if (!raw.isFinite || raw.isNaN) return;
          final adjusted = (raw + calibrationOffsetDb).clamp(20.0, 120.0);
          if (!controller.isClosed) {
            controller.add(adjusted);
          }
        },
        onError: (Object error) {
          if (!controller.isClosed) {
            controller.addError(error);
          }
        },
      );
    } catch (error) {
      if (!controller.isClosed) {
        controller.addError(error);
      }
    }

    return controller.stream;
  }

  @override
  Future<void> stop() async {
    await _sub?.cancel();
    _sub = null;
    await _controller?.close();
    _controller = null;
  }
}
