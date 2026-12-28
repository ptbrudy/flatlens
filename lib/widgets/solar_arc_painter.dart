import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../core/solar_engine.dart';
import '../theme/app_theme.dart';

class SolarDial extends StatelessWidget {
  const SolarDial({
    super.key,
    required this.analysis,
    required this.onAzimuthDragged,
    required this.directionLabel,
    this.otherFacades = const <double>[],
    this.size = 280,
  });

  final SolarAnalysis analysis;
  final ValueChanged<double> onAzimuthDragged;

  /// Translates N, NE, E...
  final String Function(String direction) directionLabel;

  /// Remaining windows of the flat, drawn faintly for reference.
  final List<double> otherFacades;
  final double size;

  void _handleTouch(Offset localPosition, Size boxSize) {
    final center = Offset(boxSize.width / 2, boxSize.height / 2);
    final dx = localPosition.dx - center.dx;
    final dy = localPosition.dy - center.dy;
    // 0° = North (top), 90° = East (right)
    final deg = (math.atan2(dx, -dy) * 180.0 / math.pi + 360.0) % 360.0;
    onAzimuthDragged(deg);
  }

  @override
  Widget build(BuildContext context) {
    final amber = FlatLensColors.sunOf(context);
    final teal = FlatLensColors.primaryOf(context);
    final border = FlatLensColors.lineOf(context);
    final ink = Theme.of(context).colorScheme.onSurface;
    final muted = FlatLensColors.mutedOf(context);

    return GestureDetector(
      onTapDown: (d) => _handleTouch(d.localPosition, Size(size, size)),
      onPanStart: (d) => _handleTouch(d.localPosition, Size(size, size)),
      onPanUpdate: (d) => _handleTouch(d.localPosition, Size(size, size)),
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _SolarDialPainter(
            analysis: analysis,
            amber: amber,
            teal: teal,
            border: border,
            ink: ink,
            muted: muted,
            sheet: FlatLensColors.sheetOf(context),
            directionLabel: directionLabel,
            otherFacades: otherFacades,
          ),
        ),
      ),
    );
  }
}

class _SolarDialPainter extends CustomPainter {
  _SolarDialPainter({
    required this.analysis,
    required this.amber,
    required this.teal,
    required this.border,
    required this.ink,
    required this.muted,
    required this.sheet,
    required this.directionLabel,
    required this.otherFacades,
  });

  final Color sheet;
  final String Function(String direction) directionLabel;
  final List<double> otherFacades;
  final SolarAnalysis analysis;
  final Color amber;
  final Color teal;
  final Color border;
  final Color ink;
  final Color muted;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerRadius = math.min(size.width, size.height) / 2 - 22;
    final summerRadius = outerRadius - 18;
    final winterRadius = outerRadius - 36;

    // Subtle concentric blueprint rings
    final ringPaint = Paint()
      ..color = border
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    canvas.drawCircle(center, outerRadius, ringPaint);
    canvas.drawCircle(center, summerRadius, ringPaint);
    canvas.drawCircle(center, winterRadius, ringPaint);

    // Tick marks every 15 degrees
    for (int deg = 0; deg < 360; deg += 15) {
      final rad = _azToCanvasRad(deg.toDouble());
      final isMajor = deg % 90 == 0;
      final inner = outerRadius - (isMajor ? 10 : 5);
      final p1 = Offset(center.dx + math.cos(rad) * inner, center.dy + math.sin(rad) * inner);
      final p2 = Offset(center.dx + math.cos(rad) * outerRadius, center.dy + math.sin(rad) * outerRadius);
      canvas.drawLine(
        p1,
        p2,
        Paint()
          ..color = isMajor ? ink.withValues(alpha: 0.6) : border
          ..strokeWidth = isMajor ? 1.8 : 1.0,
      );
    }

    // Cardinal labels
    final cardinals = <(double, String)>[(0, 'N'), (90, 'E'), (180, 'S'), (270, 'W')];
    for (final item in cardinals) {
      final rad = _azToCanvasRad(item.$1);
      final pos = Offset(
        center.dx + math.cos(rad) * (outerRadius + 14),
        center.dy + math.sin(rad) * (outerRadius + 14),
      );
      final tp = TextPainter(
        text: TextSpan(
          text: directionLabel(item.$2),
          style: TextStyle(
            fontFamily: AppTheme.fontFamily,
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: item.$2 == (analysis.isSouthernHemisphere ? 'N' : 'S') ? ink : muted,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(pos.dx - tp.width / 2, pos.dy - tp.height / 2));
    }

    // Window acceptance cone (±75°)
    final coneStart = _azToCanvasRad(analysis.facadeAzimuth - SolarEngine.windowHalfAcceptanceAngle);
    final coneSweep = SolarEngine.windowHalfAcceptanceAngle * 2 * math.pi / 180.0;
    final conePaint = Paint()
      ..color = amber.withValues(alpha: 0.22)
      ..style = PaintingStyle.fill;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: outerRadius),
      coneStart,
      coneSweep,
      true,
      conePaint,
    );

    // Draw summer solar arc segments
    _drawArcPoints(canvas, center, summerRadius, analysis.summer.arc, amber, 5.5);
    // Draw winter solar arc segments
    _drawArcPoints(canvas, center, winterRadius, analysis.winter.arc, teal, 5.0);

    for (final azimuth in otherFacades) {
      final rad = _azToCanvasRad(azimuth);
      final end = Offset(
        center.dx + math.cos(rad) * (outerRadius - 2),
        center.dy + math.sin(rad) * (outerRadius - 2),
      );
      canvas.drawLine(
        center,
        end,
        Paint()
          ..color = muted.withValues(alpha: 0.6)
          ..strokeWidth = 1.4,
      );
      canvas.drawCircle(end, 4, Paint()..color = muted);
    }

    // Facade needle
    final facadeRad = _azToCanvasRad(analysis.facadeAzimuth);
    final tip = Offset(
      center.dx + math.cos(facadeRad) * (outerRadius - 2),
      center.dy + math.sin(facadeRad) * (outerRadius - 2),
    );
    canvas.drawLine(
      center,
      tip,
      Paint()
        ..color = ink
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(tip, 7, Paint()..color = amber);
    canvas.drawCircle(tip, 3.2, Paint()..color = Colors.white);

    // Center hub readout
    canvas.drawCircle(center, 34, Paint()..color = border.withValues(alpha: 0.35));
    canvas.drawCircle(center, 33, Paint()..color = sheet);
    final dirTp = TextPainter(
      text: TextSpan(
        text: directionLabel(analysis.cardinalDirection),
        style: TextStyle(
          fontFamily: AppTheme.fontFamily,
          fontSize: 19,
          fontWeight: FontWeight.w800,
          color: ink,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    dirTp.paint(canvas, Offset(center.dx - dirTp.width / 2, center.dy - dirTp.height / 2 - 7));

    final degTp = TextPainter(
      text: TextSpan(
        text: '${analysis.facadeAzimuth.round()}°',
        style: TextStyle(
          fontFamily: AppTheme.fontFamily,
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: muted,
          fontFeatures: AppTheme.tabularFeatures,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    degTp.paint(canvas, Offset(center.dx - degTp.width / 2, center.dy + 4));
  }

  void _drawArcPoints(
    Canvas canvas,
    Offset center,
    double radius,
    List<SolarPoint> points,
    Color activeColor,
    double strokeWidth,
  ) {
    final dimPaint = Paint()
      ..color = muted.withValues(alpha: 0.22)
      ..strokeWidth = strokeWidth * 0.65
      ..strokeCap = StrokeCap.round;
    final hitPaint = Paint()
      ..color = activeColor
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    for (final pt in points) {
      final rad = _azToCanvasRad(pt.azimuthDegrees);
      final pos = Offset(
        center.dx + math.cos(rad) * radius,
        center.dy + math.sin(rad) * radius,
      );
      canvas.drawCircle(pos, pt.hitsWindow ? strokeWidth * 0.52 : strokeWidth * 0.28, pt.hitsWindow ? hitPaint : dimPaint);
    }
  }

  double _azToCanvasRad(double azimuthDeg) {
    return (azimuthDeg - 90.0) * math.pi / 180.0;
  }

  @override
  bool shouldRepaint(covariant _SolarDialPainter oldDelegate) {
    return oldDelegate.analysis.facadeAzimuth != analysis.facadeAzimuth ||
        oldDelegate.analysis.obstruction != analysis.obstruction ||
        oldDelegate.analysis.latitude != analysis.latitude ||
        oldDelegate.otherFacades != otherFacades ||
        oldDelegate.amber != amber;
  }
}
