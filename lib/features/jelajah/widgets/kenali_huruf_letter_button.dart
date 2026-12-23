import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';

class KenaliHurufLetterButton extends StatelessWidget {
  const KenaliHurufLetterButton({
    super.key,
    required this.letter,
    required this.scale,
    required this.onTap,
  });

  final String letter;
  final double scale;
  final VoidCallback onTap;

  static const _styles = {
    'A': _LetterStyle(
      fill: Color(0xFFFFE8EE),
      border: Color(0xFFFF8FA3),
      textTop: Color(0xFFF43F5E),
      textBottom: Color(0xFFBE123C),
    ),
    'B': _LetterStyle(
      fill: Color(0xFFE5F2FF),
      border: Color(0xFF8CC4FF),
      textTop: Color(0xFF2563EB),
      textBottom: Color(0xFF1E40AF),
    ),
    'C': _LetterStyle(
      fill: Color(0xFFEFE8FF),
      border: Color(0xFFC4A5FF),
      textTop: Color(0xFF7C3AED),
      textBottom: Color(0xFF5B21B6),
    ),
  };

  @override
  Widget build(BuildContext context) {
    final style = _styles[letter] ?? _styles['C']!;
    final radius = 26 * scale;
    final letterStyle = TextStyle(
      fontSize: 54 * scale,
      fontWeight: FontWeight.w900,
      height: 1,
    );

    return Material(
      color: style.fill,
      borderRadius: BorderRadius.circular(radius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(radius),
        child: CustomPaint(
          painter: _DashedRRectPainter(
            color: style.border,
            radius: radius,
            strokeWidth: 2.5 * scale,
            dashLength: 7 * scale,
            dashGap: 5 * scale,
          ),
          child: SizedBox(
            width: 107 * scale,
            height: 118 * scale,
            child: Center(
              child: Stack(
                children: [
                  Transform.translate(
                    offset: Offset(0, 4.5 * scale),
                    child: Text(
                      letter,
                      style: letterStyle.copyWith(color: style.textBottom),
                    ),
                  ),
                  Text(
                    letter,
                    style: letterStyle.copyWith(color: style.textTop),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LetterStyle {
  const _LetterStyle({
    required this.fill,
    required this.border,
    required this.textTop,
    required this.textBottom,
  });

  final Color fill;
  final Color border;
  final Color textTop;
  final Color textBottom;
}

class _DashedRRectPainter extends CustomPainter {
  const _DashedRRectPainter({
    required this.color,
    required this.radius,
    required this.strokeWidth,
    required this.dashLength,
    required this.dashGap,
  });

  final Color color;
  final double radius;
  final double strokeWidth;
  final double dashLength;
  final double dashGap;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final inset = strokeWidth / 2;
    final rect = Rect.fromLTWH(
      inset,
      inset,
      size.width - strokeWidth,
      size.height - strokeWidth,
    );
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(rect, Radius.circular(radius)));

    for (final PathMetric metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final end = (distance + dashLength).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance += dashLength + dashGap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRRectPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.radius != radius ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
