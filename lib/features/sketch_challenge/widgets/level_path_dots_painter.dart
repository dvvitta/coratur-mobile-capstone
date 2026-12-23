import 'package:flutter/material.dart';

class LevelPathDotsPainter extends CustomPainter {
  const LevelPathDotsPainter({required this.nodeCenters, this.scale = 1.0});

  final List<Offset> nodeCenters;

  /// Skala titik jalur, disamakan dengan skala node level.
  final double scale;

  @override
  void paint(Canvas canvas, Size size) {
    if (nodeCenters.length < 2) return;
    final dotPaint = Paint()
      ..color = const Color(0xFFBCA7FB)
      ..style = PaintingStyle.fill;

    final dotRadius = 4.5 * scale;
    final step = 18 * scale;
    final edgePadding = 44 * scale;
    final curveOffset = 20 * scale;

    for (int i = 0; i < nodeCenters.length - 1; i++) {
      final p1 = nodeCenters[i];
      final p2 = nodeCenters[i + 1];
      final path = Path();
      path.moveTo(p1.dx, p1.dy);
      final midY = (p1.dy + p2.dy) / 2;
      final controlPoint = Offset(
        (p1.dx + p2.dx) / 2 + ((i.isEven ? 1 : -1) * curveOffset),
        midY,
      );
      path.quadraticBezierTo(controlPoint.dx, controlPoint.dy, p2.dx, p2.dy);

      for (final metric in path.computeMetrics()) {
        final totalLength = metric.length;
        for (double d = edgePadding; d < totalLength - edgePadding; d += step) {
          final tangent = metric.getTangentForOffset(d);
          if (tangent != null) {
            canvas.drawCircle(tangent.position, dotRadius, dotPaint);
          }
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant LevelPathDotsPainter oldDelegate) =>
      oldDelegate.nodeCenters != nodeCenters || oldDelegate.scale != scale;
}
