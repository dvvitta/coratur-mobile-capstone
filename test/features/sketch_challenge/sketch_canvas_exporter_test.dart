import 'package:sketchoo/features/sketch_challenge/models/sketch_challenge_models.dart';
import 'package:sketchoo/features/sketch_challenge/services/sketch_canvas_exporter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SketchCanvasExporter', () {
    test('returns null when lines are empty', () async {
      final bytes = await SketchCanvasExporter.exportToPngBytes(
        lines: const [],
        canvasSize: const Size(300, 300),
      );
      expect(bytes, isNull);
    });

    test('exports DrawnLine strokes to valid PNG bytes', () async {
      final bytes = await SketchCanvasExporter.exportToPngBytes(
        lines: [
          DrawnLine(
            points: const [Offset(20, 20), Offset(120, 120)],
            color: const Color(0xFFE53935),
            strokeWidth: 6,
          ),
        ],
        canvasSize: const Size(200, 200),
        pixelRatio: 1.0,
      );

      expect(bytes, isNotNull);
      expect(bytes!.length, greaterThan(8));
      // PNG signature: 89 50 4E 47 0D 0A 1A 0A
      expect(bytes.sublist(0, 4), [137, 80, 78, 71]);
    });

    test('exports DrawnLine strokes to temporary PNG file', () async {
      final file = await SketchCanvasExporter.exportToPngFile(
        lines: [
          DrawnLine(
            points: const [Offset(20, 20), Offset(120, 120)],
            color: const Color(0xFF7C4DFF),
            strokeWidth: 5,
          ),
        ],
        canvasSize: const Size(200, 200),
        pixelRatio: 1.0,
      );

      expect(file, isNotNull);
      addTearDown(() {
        if (file!.existsSync()) file.deleteSync();
      });
      expect(file!.existsSync(), isTrue);
      expect(file.path, endsWith('.png'));
      expect(file.lengthSync(), greaterThan(8));
    });
  });
}
