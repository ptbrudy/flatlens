import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class RadarSeries {
  const RadarSeries({
    required this.label,
    required this.values,
    required this.color,
  });

  final String label;

  /// One value per axis in 0..100; null if that area is not measured.
  final List<double?> values;
  final Color color;
}

class RadarChart extends StatelessWidget {
  const RadarChart({
    super.key,
    required this.axes,
    required this.series,
    this.size = 270,
  });

  final List<String> axes;
  final List<RadarSeries> series;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _RadarChartPainter(
          axes: axes,
          series: series,
          border: FlatLensColors.lineOf(context),
          ink: Theme.of(context).colorScheme.onSurface,
          muted: FlatLensColors.mutedOf(context),
        ),
      ),
    );
  }
}

class _RadarChartPainter extends CustomPainter {
  _RadarChartPainter({
    required this.axes,
    required this.series,
    required this.border,
    required this.ink,
    required this.muted,
  });

  final List<String> axes;
  final List<RadarSeries> series;
  final Color border;
  final Color ink;
  final Color muted;

  @override
  void paint(Canvas canvas, Size size) {
    if (axes.length < 3) return;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 34;
    final n = axes.length;

    Offset pointFor(int idx, double fraction) {
      final angle = (-math.pi / 2) + (2 * math.pi * idx / n);
      return Offset(
        center.dx + math.cos(angle) * radius * fraction,
        center.dy + math.sin(angle) * radius * fraction,
      );
    }

    // Concentric pentagon grid rings
    final gridPaint = Paint()
      ..color = border
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    for (final level in <double>[0.25, 0.5, 0.75, 1.0]) {
      final path = Path();
      for (int i = 0; i < n; i++) {
        final p = pointFor(i, level);
        if (i == 0) {
          path.moveTo(p.dx, p.dy);
        } else {
          path.lineTo(p.dx, p.dy);
        }
      }
      path.close();
      canvas.drawPath(path, gridPaint);
    }

    // Axis spokes & labels
    for (int i = 0; i < n; i++) {
      final outer = pointFor(i, 1.0);
      canvas.drawLine(center, outer, gridPaint);

      final labelPos = pointFor(i, 1.24);
      final tp = TextPainter(
        text: TextSpan(
          text: axes[i],
          style: TextStyle(
            fontFamily: AppTheme.fontFamily,
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: muted,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      // Side labels grow outwards, so they never cover the chart.
      final side = labelPos.dx - center.dx;
      final dx = side.abs() < radius * 0.8
          ? labelPos.dx - tp.width / 2
          : side > 0
              ? outer.dx + 8
              : outer.dx - 8 - tp.width;
      tp.paint(canvas, Offset(dx, labelPos.dy - tp.height / 2));
    }

    // Data polygons
    for (final s in series) {
      if (s.values.length != n) continue;
      final path = Path();
      for (int i = 0; i < n; i++) {
        final p = pointFor(i, ((s.values[i] ?? 0) / 100.0).clamp(0.05, 1.0));
        if (i == 0) {
          path.moveTo(p.dx, p.dy);
        } else {
          path.lineTo(p.dx, p.dy);
        }
      }
      path.close();

      canvas.drawPath(
        path,
        Paint()
          ..color = s.color.withValues(alpha: 0.16)
          ..style = PaintingStyle.fill,
      );
      canvas.drawPath(
        path,
        Paint()
          ..color = s.color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2
          ..strokeJoin = StrokeJoin.round,
      );
      for (int i = 0; i < n; i++) {
        final p = pointFor(i, ((s.values[i] ?? 0) / 100.0).clamp(0.05, 1.0));
        final measured = s.values[i] != null;
        canvas.drawCircle(
          p,
          3.8,
          Paint()
            ..color = s.color
            ..strokeWidth = 1.6
            ..style = measured ? PaintingStyle.fill : PaintingStyle.stroke,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _RadarChartPainter oldDelegate) =>
      oldDelegate.series != series || oldDelegate.border != border;
}
