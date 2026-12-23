import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../models/sketch_challenge_models.dart';
import '../widgets/sketch_canvas_painter.dart';

/// Mengekspor coretan [DrawnLine] dari canvas menjadi gambar PNG berlatar
/// transparan agar siap dipakai di panggung [AnimatedStoryStage].
class SketchCanvasExporter {
  const SketchCanvasExporter._();

  /// Merender [lines] ke dalam byte PNG transparan.
  static Future<Uint8List?> exportToPngBytes({
    required List<DrawnLine> lines,
    required Size canvasSize,
    double pixelRatio = 2.0,
  }) async {
    if (lines.isEmpty) return null;

    final safeSize = (canvasSize.width > 1 && canvasSize.height > 1)
        ? canvasSize
        : const Size(400, 400);

    final widthPx = (safeSize.width * pixelRatio).round().clamp(1, 2048);
    final heightPx = (safeSize.height * pixelRatio).round().clamp(1, 2048);

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(
      recorder,
      Rect.fromLTWH(0, 0, widthPx.toDouble(), heightPx.toDouble()),
    );

    canvas.scale(pixelRatio, pixelRatio);
    SketchCanvasPainter(lines: lines).paint(canvas, safeSize);

    final picture = recorder.endRecording();
    final image = await picture.toImage(widthPx, heightPx);
    try {
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      return byteData?.buffer.asUint8List();
    } finally {
      image.dispose();
    }
  }

  /// Menyimpan hasil render PNG transparan ke file sementara.
  static Future<File?> exportToPngFile({
    required List<DrawnLine> lines,
    required Size canvasSize,
    double pixelRatio = 2.0,
  }) async {
    final bytes = await exportToPngBytes(
      lines: lines,
      canvasSize: canvasSize,
      pixelRatio: pixelRatio,
    );
    if (bytes == null || bytes.isEmpty) return null;

    final file = File(
      '${Directory.systemTemp.path}/sketch_canvas_'
      '${DateTime.now().millisecondsSinceEpoch}.png',
    );
    await file.writeAsBytes(bytes, flush: true);
    return file;
  }
}
