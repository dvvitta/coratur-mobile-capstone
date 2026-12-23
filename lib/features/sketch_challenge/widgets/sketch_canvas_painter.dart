import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/sketch_challenge_models.dart';

class SketchCanvasPainter extends CustomPainter {
  const SketchCanvasPainter({required this.lines});

  final List<DrawnLine> lines;

  @override
  void paint(Canvas canvas, Size size) {
    for (final line in lines) {
      if (line.points.isEmpty) continue;

      if (line.brush == SketchBrush.neon) {
        _paintNeon(canvas, line);
        continue;
      }

      final paint = Paint()
        ..color = _resolveColor(line)
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = line.strokeWidth
        ..style = PaintingStyle.stroke;

      if (line.brush == SketchBrush.chalk) {
        paint.maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.9);
      }

      if (line.points.length == 1) {
        canvas.drawCircle(
          line.points.first,
          line.strokeWidth / 2,
          Paint()
            ..color = paint.color
            ..maskFilter = paint.maskFilter
            ..style = PaintingStyle.fill,
        );
        continue;
      }

      final path = _buildPath(line.points);
      canvas.drawPath(path, paint);

      if (line.brush == SketchBrush.arrow) {
        _paintArrowHead(canvas, line, paint);
      }
    }
  }

  Color _resolveColor(DrawnLine line) {
    return switch (line.brush) {
      SketchBrush.highlighter => line.color.withValues(alpha: 0.38),
      SketchBrush.chalk => line.color.withValues(alpha: 0.65),
      _ => line.color,
    };
  }

  void _paintNeon(Canvas canvas, DrawnLine line) {
    final glowColor = line.color.withValues(alpha: 0.68);
    final coreColor = Color.lerp(line.color, Colors.white, 0.78)!;
    final blurSigma = math.max(3.0, line.strokeWidth * 0.5);

    if (line.points.length == 1) {
      canvas.drawCircle(
        line.points.first,
        (line.strokeWidth * 1.55) / 2,
        Paint()
          ..color = glowColor
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, blurSigma)
          ..style = PaintingStyle.fill,
      );
      canvas.drawCircle(
        line.points.first,
        math.max(1.5, line.strokeWidth * 0.44) / 2,
        Paint()
          ..color = coreColor
          ..style = PaintingStyle.fill,
      );
      return;
    }

    final path = _buildPath(line.points);
    canvas.drawPath(
      path,
      Paint()
        ..color = glowColor
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = line.strokeWidth * 1.55
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, blurSigma)
        ..style = PaintingStyle.stroke,
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = coreColor
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = math.max(1.5, line.strokeWidth * 0.44)
        ..style = PaintingStyle.stroke,
    );
  }

  void _paintArrowHead(Canvas canvas, DrawnLine line, Paint basePaint) {
    final tip = line.points.last;
    Offset? anchor;
    for (var i = line.points.length - 2; i >= 0; i--) {
      if ((tip - line.points[i]).distance >= 6.0) {
        anchor = line.points[i];
        break;
      }
    }
    anchor ??= line.points.first;
    final delta = tip - anchor;
    if (delta.distance < 2.0) return;

    final angle = math.atan2(delta.dy, delta.dx);
    final headLength = math.max(12.0, line.strokeWidth * 2.4);
    const wingAngle = 0.54; // ~31 derajat

    final leftWing = Offset(
      tip.dx - headLength * math.cos(angle - wingAngle),
      tip.dy - headLength * math.sin(angle - wingAngle),
    );
    final rightWing = Offset(
      tip.dx - headLength * math.cos(angle + wingAngle),
      tip.dy - headLength * math.sin(angle + wingAngle),
    );

    final headPath = Path()
      ..moveTo(leftWing.dx, leftWing.dy)
      ..lineTo(tip.dx, tip.dy)
      ..lineTo(rightWing.dx, rightWing.dy);
    canvas.drawPath(headPath, basePaint);
  }

  Path _buildPath(List<Offset> points) {
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (int i = 1; i < points.length; i++) {
      path.lineTo(points[i].dx, points.dyAt(i));
    }
    return path;
  }

  @override
  bool shouldRepaint(covariant SketchCanvasPainter oldDelegate) {
    return true;
  }
}

extension on List<Offset> {
  double dyAt(int index) => this[index].dy;
}
