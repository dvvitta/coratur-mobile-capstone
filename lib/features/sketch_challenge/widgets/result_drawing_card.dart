import 'package:flutter/material.dart';

import '../models/sketch_challenge_models.dart';

class ResultDrawingCard extends StatelessWidget {
  const ResultDrawingCard({
    super.key,
    required this.lines,
    required this.canvasSize,
    this.height,
  });

  final List<DrawnLine> lines;
  final Size canvasSize;

  /// Tinggi eksplisit dari layar hasil. Jika null, dihitung dari tinggi layar.
  final double? height;

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    // Keep card height proportional — ~26% of screen, min 190, max 245
    final cardHeight = height ?? (screenHeight * 0.26).clamp(190.0, 245.0);
    return Container(
      width: double.infinity,
      height: cardHeight,
      color: Colors.transparent,
      child: lines.isNotEmpty
          ? CustomPaint(
              painter: ResultPainter(lines: lines, sourceSize: canvasSize),
            )
          : const SizedBox(),
    );
  }
}

class ResultPainter extends CustomPainter {
  const ResultPainter({required this.lines, required this.sourceSize});

  final List<DrawnLine> lines;
  final Size sourceSize;

  @override
  void paint(Canvas canvas, Size size) {
    final sx = sourceSize.width > 0 ? size.width / sourceSize.width : 1.0;
    final sy = sourceSize.height > 0 ? size.height / sourceSize.height : 1.0;
    final scale = sx < sy ? sx : sy;
    final dx = (size.width - sourceSize.width * scale) / 2;
    final dy = (size.height - sourceSize.height * scale) / 2;
    canvas.translate(dx, dy);
    canvas.scale(scale);

    for (final line in lines) {
      if (line.points.isEmpty) continue;
      final paint = Paint()
        ..color = line.brush == SketchBrush.neon
            ? line.color.withValues(alpha: 0.72)
            : line.color
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = line.strokeWidth
        ..style = PaintingStyle.stroke;
      if (line.brush == SketchBrush.neon) {
        paint.maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
      } else if (line.brush == SketchBrush.chalk) {
        paint.color = line.color.withValues(alpha: 0.55);
      }

      if (line.points.length == 1) {
        canvas.drawCircle(
          line.points.first,
          line.strokeWidth / 2,
          paint..style = PaintingStyle.fill,
        );
        continue;
      }

      final path = Path()..moveTo(line.points.first.dx, line.points.first.dy);
      for (int i = 1; i < line.points.length; i++) {
        path.lineTo(line.points[i].dx, line.points[i].dy);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant ResultPainter old) => old.lines != lines;
}
