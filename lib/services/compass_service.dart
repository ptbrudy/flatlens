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
    final heading = headingFrom(ax: _ax, ay: _ay, az: _az, mx: mx, my: my, mz: mz);
    if (heading == null) return;
    final fieldStrength = math.sqrt(mx * mx + my * my + mz * mz);
    _emitSmoothed(heading, fieldStrength, fieldStrength < 22.0 || fieldStrength > 68.0);
  }

  /// Direction the phone points at, in degrees clockwise from magnetic north.
  ///
  /// Lying flat that is the top edge of the phone; held upright, as when
  /// filming, it is what the rear camera sees. Inputs use the Android axes:
  /// x to the right, y to the top edge, z out of the screen.
  static double? headingFrom({
    required double ax,
    required double ay,
    required double az,
    required double mx,
    required double my,
    required double mz,
  }) {
    final normA = math.sqrt(ax * ax + ay * ay + az * az);
    if (normA < 1.0) return null;
    final gx = ax / normA, gy = ay / normA, gz = az / normA;

    // East = magnetic field x up.
    var ex = my * gz - mz * gy;
    var ey = mz * gx - mx * gz;
    var ez = mx * gy - my * gx;
    final normE = math.sqrt(ex * ex + ey * ey + ez * ez);
    if (normE < 0.1) return null;
    ex /= normE;
    ey /= normE;
    ez /= normE;

    // North = up x east.
    final ny = gz * ex - gx * ez;
    final nz = gx * ey - gy * ex;

    final upright = gz.abs() < 0.7;
    final radians = upright ? math.atan2(-ez, -nz) : math.atan2(ey, ny);
    return (radians * 180.0 / math.pi + 360.0) % 360.0;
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
