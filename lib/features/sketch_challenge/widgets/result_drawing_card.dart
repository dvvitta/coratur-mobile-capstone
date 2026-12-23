import 'package:flutter/material.dart';

import '../models/sketch_challenge_models.dart';
import 'sketch_canvas_painter.dart';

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

    SketchCanvasPainter(lines: lines).paint(canvas, sourceSize);
  }

  @override
  bool shouldRepaint(covariant ResultPainter old) => old.lines != lines;
}
