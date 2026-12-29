import 'dart:io';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/visit.dart';
import '../theme/app_theme.dart';

/// The flat's cover photo or, until there is one, an elevation of the building
/// with the lights on at the right floor.
class VisitCover extends StatelessWidget {
  const VisitCover({super.key, required this.visit});

  final FlatVisit visit;

  @override
  Widget build(BuildContext context) {
    final drawing = CustomPaint(
      painter: _ElevationPainter(
        floor: visit.floor,
        background: Color.alphaBlend(
          FlatLensColors.primaryOf(context).withValues(alpha: 0.12),
          FlatLensColors.sheetOf(context),
        ),
        grid: FlatLensColors.primaryOf(context).withValues(alpha: 0.12),
        stroke: FlatLensColors.primaryOf(context),
        wall: FlatLensColors.sheetOf(context),
        sun: FlatLensColors.sunOf(context),
      ),
      child: const SizedBox.expand(),
    );
    final photo = visit.coverPhoto;
    if (photo == null) return ExcludeSemantics(child: drawing);
    return Image.file(
      File(photo.filePath),
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      cacheWidth: 900,
      excludeFromSemantics: true,
      errorBuilder: (_, _, _) => drawing,
    );
  }
}

class _ElevationPainter extends CustomPainter {
  _ElevationPainter({
    required this.floor,
    required this.background,
    required this.grid,
    required this.stroke,
    required this.wall,
    required this.sun,
  });

  final int? floor;
  final Color background;
  final Color grid;
  final Color stroke;
  final Color wall;
  final Color sun;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, Paint()..color = background);
    final gridPaint = Paint()
      ..color = grid
      ..strokeWidth = 1;
    for (double x = 12; x < size.width; x += 12) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 12; y < size.height; y += 12) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final pen = Paint()
      ..color = stroke
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;

    // Ground floor plus up to six storeys; taller buildings show the top six.
    final level = floor;
    final storeys = math.max(4, math.min(6, (level ?? 2) + 1));
    final ground = size.height - 10;
    final height = math.min(size.height - 22, 230.0);
    final unit = height / (storeys + 1);
    final columns = size.width > 220 ? 5 : 3;
    final width = math.min(size.width * 0.74, columns * unit * 1.25);
    final left = (size.width - width) / 2;
    final top = ground - height;

    canvas.drawRect(Rect.fromLTRB(left, top, left + width, ground), Paint()..color = wall);
    canvas.drawRect(Rect.fromLTRB(left, top, left + width, ground), pen);
    canvas.drawLine(Offset(left - 5, top), Offset(left + width + 5, top), pen);
    canvas.drawLine(Offset(0, ground), Offset(size.width, ground), pen);

    final cell = width / columns;
    final litRow = level == null ? null : math.max(0, math.min(level, storeys));
    for (int row = 0; row <= storeys; row++) {
      final y = ground - (row + 1) * unit;
      for (int c = 0; c < columns; c++) {
        final x = left + c * cell;
        final isDoor = row == 0 && c == columns ~/ 2;
        final rect = isDoor
            ? Rect.fromLTRB(x + cell * 0.28, y + unit * 0.2, x + cell * 0.72, ground)
            : Rect.fromLTRB(x + cell * 0.24, y + unit * 0.26, x + cell * 0.76, y + unit * 0.82);
        if (!isDoor && row == litRow) canvas.drawRect(rect, Paint()..color = sun);
        canvas.drawRect(rect, pen..strokeWidth = 1.1);
        if (!isDoor) {
          canvas.drawLine(
            Offset(rect.center.dx, rect.top),
            Offset(rect.center.dx, rect.bottom),
            pen,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ElevationPainter old) =>
      old.floor != floor || old.stroke != stroke;
}
