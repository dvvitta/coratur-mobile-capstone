import 'package:flutter/material.dart';

class DrawnLine {
  const DrawnLine({
    required this.points,
    required this.color,
    this.strokeWidth = 4.0,
  });

  final List<Offset> points;
  final Color color;
  final double strokeWidth;
}

/// Satu coretan yang sudah dinormalisasi terhadap kotak panduan.
///
/// Koordinat `[x, y]` memakai lebar panduan sebagai satuan, sehingga nilai
/// `y` bisa sedikit melewati 1 (aset panduan 600 × 650).
class SketchTrace {
  const SketchTrace(this.points);

  final List<List<double>> points;
}

class SketchChallengePrompt {
  const SketchChallengePrompt({
    required this.id,
    required this.title,
    required this.instruction,
    required this.stepText,
    this.guideAssetPath,
  });

  final String id;
  final String title;
  final String instruction;
  final String stepText;
  final String? guideAssetPath;
}
