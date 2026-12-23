import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sketchoo/features/sketch_challenge/models/sketch_challenge_models.dart';
import 'package:sketchoo/features/sketch_challenge/models/sketch_guide_layout.dart';

void main() {
  test('guideRect mengikuti padding dan BoxFit.contain', () {
    const layout = SketchGuideLayout(boardSize: Size(360, 400));
    final rect = layout.guideRect;

    expect(rect.left, closeTo(12, 0.001));
    expect(rect.top, closeTo(18, 0.001));
    expect(rect.width, closeTo(336, 0.001));
    expect(rect.height, closeTo(364, 0.001));
  });

  test('normalize mengikuti viewport crop panduan', () {
    const layout = SketchGuideLayout(
      boardSize: Size(300, 300),
      viewport: Rect.fromLTWH(100, 200, 200, 100),
    );
    final rect = layout.guideRect;

    expect(rect.left, closeTo(12, 0.001));
    expect(rect.top, closeTo(81, 0.001));
    expect(rect.width, closeTo(276, 0.001));
    expect(rect.height, closeTo(138, 0.001));

    final topLeft = layout.normalize(rect.topLeft);
    expect(topLeft.dx, closeTo(100 / 600, 0.0001));
    expect(topLeft.dy, closeTo(200 / 600, 0.0001));

    final bottomRight = layout.normalize(rect.bottomRight);
    expect(bottomRight.dx, closeTo(300 / 600, 0.0001));
    expect(bottomRight.dy, closeTo(300 / 600, 0.0001));
  });

  test('normalize memakai lebar panduan untuk kedua sumbu', () {
    const layout = SketchGuideLayout(boardSize: Size(360, 400));

    final topLeft = layout.normalize(const Offset(12, 18));
    expect(topLeft.dx, closeTo(0, 0.0001));
    expect(topLeft.dy, closeTo(0, 0.0001));

    final topRight = layout.normalize(const Offset(348, 18));
    expect(topRight.dx, closeTo(1, 0.0001));
    expect(topRight.dy, closeTo(0, 0.0001));

    final bottomLeft = layout.normalize(const Offset(12, 382));
    expect(bottomLeft.dx, closeTo(0, 0.0001));
    expect(bottomLeft.dy, closeTo(650 / 600, 0.0001));
  });

  test('normalizeLines membuang stroke kosong dan mempertahankan bentuk', () {
    const layout = SketchGuideLayout(boardSize: Size(360, 400));
    final traces = layout.normalizeLines([
      const DrawnLine(points: [Offset(12, 18)], color: Colors.purple),
      const DrawnLine(
        points: [Offset(12, 18), Offset(348, 18)],
        color: Colors.purple,
      ),
    ]);

    expect(traces, hasLength(1));
    expect(traces.single.points, [
      [0.0, 0.0],
      [1.0, 0.0],
    ]);
  });

  test('payload dibatasi agar request tetap kecil', () {
    const layout = SketchGuideLayout(boardSize: Size(360, 400));
    final denseLine = List<Offset>.generate(
      1000,
      (index) => Offset(12 + index * 2, 18),
    );
    final traces = layout.normalizeLines([
      for (var i = 0; i < 10; i += 1)
        DrawnLine(points: denseLine, color: Colors.purple),
    ]);

    final total = traces.fold<int>(
      0,
      (sum, trace) => sum + trace.points.length,
    );
    expect(total, lessThanOrEqualTo(2500));
    expect(traces.first.points.length, lessThanOrEqualTo(400));
  });

  test('custom insets memberi ruang aman untuk toolbar atas dan slider kiri', () {
    const layout = SketchGuideLayout(
      boardSize: Size(460, 285),
      insets: EdgeInsets.fromLTRB(46, 58, 18, 16),
      viewport: Rect.fromLTWH(60, 175, 485, 350),
    );
    final rect = layout.guideRect;

    expect(rect.top, greaterThanOrEqualTo(58));
    expect(rect.left, greaterThanOrEqualTo(46));
    expect(rect.right, lessThanOrEqualTo(460 - 18));
    expect(rect.bottom, lessThanOrEqualTo(285 - 16));
  });
}
