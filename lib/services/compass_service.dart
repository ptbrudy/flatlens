import 'dart:async';
import 'dart:math' as math;

import 'package:sensors_plus/sensors_plus.dart';

class CompassReading {
  const CompassReading({
    required this.azimuthDegrees,
    required this.fieldStrengthMicroTesla,
    required this.hasMagneticInterference,
  });

  final double azimuthDegrees;
  final double fieldStrengthMicroTesla;
  final bool hasMagneticInterference;
}

class CompassService {
  StreamSubscription<AccelerometerEvent>? _accelSub;
  StreamSubscription<MagnetometerEvent>? _magSub;
  final _controller = StreamController<CompassReading>.broadcast();

  double _ax = 0, _ay = 0, _az = 9.81;
  double? _smoothedAzimuth;

  Stream<CompassReading> get readings => _controller.stream;

  void start() {
    stop();
    try {
      _accelSub = accelerometerEventStream().listen(
        (event) {
          _ax = event.x;
          _ay = event.y;
          _az = event.z;
        },
        onError: (_) {},
      );
      _magSub = magnetometerEventStream().listen(
        (event) {
          _processMagnetometer(event.x, event.y, event.z);
        },
        onError: (_) {},
      );
    } catch (_) {
      // Gracefully ignore missing sensors on emulators/desktop.
    }
  }

  void _processMagnetometer(double mx, double my, double mz) {
    final normG = math.sqrt(_ax * _ax + _ay * _ay + _az * _az);
    final fieldStrength = math.sqrt(mx * mx + my * my + mz * mz);
    final hasInterference = fieldStrength < 22.0 || fieldStrength > 68.0;

    if (normG > 1.0) {
      final ax = _ax / normG;
      final ay = _ay / normG;
      final az = _az / normG;

      // Cross product H = M x A gives East vector.
      final hx = my * az - mz * ay;
      final hy = mz * ax - mx * az;
      final hz = mx * ay - my * ax;
      final normH = math.sqrt(hx * hx + hy * hy + hz * hz);
      if (normH < 0.1) return;

      final invH = 1.0 / normH;
      final hxn = hx * invH;
      final hyn = hy * invH;
      final hzn = hz * invH;

      // North vector N = A x H
      final nx = ay * hzn - az * hyn;
      final ny = az * hxn - ax * hzn;
      // Project device top axis onto horizontal East/North frame.
      final degRaw = (math.atan2(hyn, ny) * 180.0 / math.pi + 360.0) % 360.0;
      // Blend upright/flat stability using standard horizontal projection when nearly upright.
      final upright = az.abs() < 0.5;
      final deg = upright
          ? (math.atan2(hxn, nx) * 180.0 / math.pi + 360.0) % 360.0
          : degRaw;
      _emitSmoothed(deg, fieldStrength, hasInterference);
      return;
    }

    final azimuthRad = math.atan2(-mx, my);
    final deg = (azimuthRad * 180.0 / math.pi + 360.0) % 360.0;
    _emitSmoothed(deg, fieldStrength, hasInterference);
  }

  void _emitSmoothed(double rawDegrees, double fieldStrength, bool hasInterference) {
    final prev = _smoothedAzimuth;
    if (prev == null) {
      _smoothedAzimuth = rawDegrees;
    } else {
      // Shortest angular delta prevents 359° -> 0° wrap jitter.
      var delta = rawDegrees - prev;
      if (delta > 180) delta -= 360;
      if (delta < -180) delta += 360;
      _smoothedAzimuth = (prev + delta * 0.22 + 360.0) % 360.0;
    }
    if (!_controller.isClosed) {
      _controller.add(
        CompassReading(
          azimuthDegrees: _smoothedAzimuth!,
          fieldStrengthMicroTesla: fieldStrength,
          hasMagneticInterference: hasInterference,
        ),
      );
    }
  }

  void stop() {
    _accelSub?.cancel();
    _magSub?.cancel();
    _accelSub = null;
    _magSub = null;
  }

  void dispose() {
    stop();
    _controller.close();
  }
}
