import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class NoiseWaveVisualizer extends StatelessWidget {
  const NoiseWaveVisualizer({
    super.key,
    required this.samples,
    this.height = 128,
  });

  final List<double> samples;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _NoiseWavePainter(
          samples: samples,
          teal: FlatLensColors.goodOf(context),
          amber: FlatLensColors.sunTextOf(context),
          terra: FlatLensColors.badOf(context),
          border: FlatLensColors.lineOf(context),
          muted: FlatLensColors.mutedOf(context),
        ),
      ),
    );
  }
}

class _NoiseWavePainter extends CustomPainter {
  _NoiseWavePainter({
    required this.samples,
    required this.teal,
    required this.amber,
    required this.terra,
    required this.border,
    required this.muted,
  });

  final List<double> samples;
  final Color teal;
  final Color amber;
  final Color terra;
  final Color border;
  final Color muted;

  static const double _minDb = 25;
  static const double _maxDb = 90;

  @override
  void paint(Canvas canvas, Size size) {
    // Reference guide lines (40 dB quiet, 55 dB moderate, 70 dB loud)
    for (final level in <double>[40, 55, 70]) {
      final y = size.height - ((level - _minDb) / (_maxDb - _minDb)).clamp(0, 1) * size.height;
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        Paint()
          ..color = border
          ..strokeWidth = 1,
      );
      final tp = TextPainter(
        text: TextSpan(
          text: '${level.round()}',
          style: TextStyle(fontFamily: AppTheme.fontFamily, fontSize: 12, color: muted, fontFeatures: AppTheme.tabularFeatures),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(2, y - tp.height - 1));
    }

    if (samples.isEmpty) return;

    const maxBars = 48;
    final visible = samples.length > maxBars
        ? samples.sublist(samples.length - maxBars)
        : samples;

    final leftPad = 24.0;
    final usableW = size.width - leftPad;
    final slotW = usableW / maxBars;
    final barW = (slotW * 0.62).clamp(2.0, 8.0);

    for (int i = 0; i < visible.length; i++) {
      final db = visible[i];
      final norm = ((db - _minDb) / (_maxDb - _minDb)).clamp(0.05, 1.0);
      final barH = norm * (size.height - 6);
      final x = leftPad + i * slotW + (slotW - barW) / 2;
      final y = size.height - barH;
      final color = db < 42
          ? teal
          : db < 60
              ? amber
              : terra;

      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, y, barW, barH),
          const Radius.circular(1),
        ),
        Paint()..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _NoiseWavePainter oldDelegate) =>
      oldDelegate.samples.length != samples.length ||
      (samples.isNotEmpty &&
          oldDelegate.samples.isNotEmpty &&
          oldDelegate.samples.last != samples.last);
}
