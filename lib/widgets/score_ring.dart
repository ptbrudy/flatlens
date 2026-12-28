import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class ScoreRing extends StatelessWidget {
  const ScoreRing({
    super.key,
    required this.score,
    this.provisional = false,
    this.size = 64,
    this.strokeWidth = 5.5,
    this.caption,
  });

  /// Null when nothing has been measured.
  final double? score;

  /// Drawn dashed: too few measurements to trust it.
  final bool provisional;
  final double size;
  final double strokeWidth;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    final clamped = (score ?? 0).clamp(0.0, 100.0);
    final activeColor = FlatLensColors.scoreColor(context, score);
    final trackColor = FlatLensColors.lineOf(context);

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: clamped),
      duration: const Duration(milliseconds: 520),
      curve: Curves.easeOutCubic,
      builder: (context, value, _) {
        return SizedBox(
          width: size,
          height: size,
          child: CustomPaint(
            painter: _ScoreRingPainter(
              progress: value / 100.0,
              activeColor: activeColor,
              trackColor: trackColor,
              strokeWidth: strokeWidth,
              dashed: provisional,
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    score == null ? '—' : value.round().toString(),
                    style: TextStyle(
                      fontSize: size * 0.34,
                      fontWeight: FontWeight.w800,
                      height: 1.0,
                      color: Theme.of(context).colorScheme.onSurface,
                      fontFeatures: AppTheme.tabularFeatures,
                    ),
                  ),
                  if (caption != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 1),
                      child: Text(
                        caption!,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: FlatLensColors.mutedOf(context),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ScoreRingPainter extends CustomPainter {
  _ScoreRingPainter({
    required this.progress,
    required this.activeColor,
    required this.trackColor,
    required this.strokeWidth,
    required this.dashed,
  });

  final bool dashed;
  final double progress;
  final Color activeColor;
  final Color trackColor;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final activePaint = Paint()
      ..color = activeColor
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.butt
      ..strokeWidth = strokeWidth;

    canvas.drawCircle(center, radius, trackPaint);
    final sweep = 2 * math.pi * progress.clamp(0.0, 1.0);
    final rect = Rect.fromCircle(center: center, radius: radius);
    if (!dashed) {
      canvas.drawArc(rect, -math.pi / 2, sweep, false, activePaint);
      return;
    }
    const step = 2 * math.pi / 30;
    activePaint.strokeCap = StrokeCap.butt;
    for (double at = 0; at < sweep; at += step) {
      canvas.drawArc(rect, -math.pi / 2 + at, math.min(step * 0.55, sweep - at), false, activePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _ScoreRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.dashed != dashed ||
        oldDelegate.activeColor != activeColor ||
        oldDelegate.trackColor != trackColor;
  }
}
