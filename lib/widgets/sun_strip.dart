import 'package:material_ui/material_ui.dart';

import '../core/solar_engine.dart';
import '../theme/app_theme.dart';

/// The day as a drawn ruler: daylight is outlined and the hours when the sun
/// comes in through a window are filled in yellow.
class SunStrip extends StatelessWidget {
  const SunStrip({
    super.key,
    required this.day,
    this.height = 16,
    this.showHours = false,
    this.nowMinutes,
    this.semanticLabel,
  });

  final SolarDay day;
  final double height;
  final bool showHours;
  final int? nowMinutes;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      child: SizedBox(
        height: height + (showHours ? 18 : 0),
        width: double.infinity,
        child: CustomPaint(
          painter: _SunStripPainter(
            day: day,
            barHeight: height,
            showHours: showHours,
            nowMinutes: nowMinutes,
            sun: FlatLensColors.sunOf(context),
            line: FlatLensColors.lineOf(context),
            ink: FlatLensColors.inkOf(context),
            muted: FlatLensColors.mutedOf(context),
            daylight: FlatLensColors.primaryOf(context).withValues(alpha: 0.10),
          ),
        ),
      ),
    );
  }
}

class _SunStripPainter extends CustomPainter {
  _SunStripPainter({
    required this.day,
    required this.barHeight,
    required this.showHours,
    required this.nowMinutes,
    required this.sun,
    required this.line,
    required this.ink,
    required this.muted,
    required this.daylight,
  });

  static const int _start = 5 * 60;
  static const int _end = 23 * 60;

  final SolarDay day;
  final double barHeight;
  final bool showHours;
  final int? nowMinutes;
  final Color sun;
  final Color line;
  final Color ink;
  final Color muted;
  final Color daylight;

  @override
  void paint(Canvas canvas, Size size) {
    double x(num minutes) =>
        ((minutes - _start) / (_end - _start)).clamp(0.0, 1.0) * size.width;

    if (day.sunrise != null) {
      canvas.drawRect(
        Rect.fromLTRB(x(day.sunrise!), 0, x(day.sunset!), barHeight),
        Paint()..color = daylight,
      );
    }
    for (final range in day.ranges) {
      canvas.drawRect(
        Rect.fromLTRB(x(range.startMinutes), 0, x(range.endMinutes), barHeight),
        Paint()..color = sun,
      );
    }

    final rule = Paint()
      ..color = line
      ..strokeWidth = 1;
    canvas.drawLine(Offset(0, barHeight), Offset(size.width, barHeight), rule);
    for (int h = 6; h <= 22; h += 2) {
      final major = h % 6 == 0;
      canvas.drawLine(
        Offset(x(h * 60), barHeight - (major ? barHeight : 4)),
        Offset(x(h * 60), barHeight),
        rule..color = major ? muted.withValues(alpha: 0.55) : line,
      );
      if (showHours && (h % 4 == 0 || h == 6)) {
        if (h == 8) continue;
        final tp = TextPainter(
          text: TextSpan(
            text: '$h',
            style: TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: 12,
              color: muted,
              fontFeatures: AppTheme.tabularFeatures,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(x(h * 60) - tp.width / 2, barHeight + 3));
      }
    }

    final now = nowMinutes;
    if (now != null && now > _start && now < _end) {
      canvas.drawLine(
        Offset(x(now), -3),
        Offset(x(now), barHeight + 3),
        Paint()
          ..color = ink
          ..strokeWidth = 2,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SunStripPainter old) =>
      old.day != day || old.sun != sun || old.line != line || old.nowMinutes != nowMinutes;
}
