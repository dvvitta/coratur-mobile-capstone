import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart' show Size;
import 'package:sketchoo/features/sketch_to_story/models/cerita_model.dart';
import 'package:sketchoo/features/sketch_to_story/services/drawing_cutout.dart';
import 'package:sketchoo/features/sketch_to_story/widgets/story_character.dart';

typedef _Rgba = (int, int, int, int);

RgbaPixels _image(int width, int height, _Rgba Function(int x, int y) color) {
  final bytes = Uint8List(width * height * 4);
  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x++) {
      final (r, g, b, a) = color(x, y);
      bytes.setAll((y * width + x) * 4, [r, g, b, a]);
    }
  }
  return RgbaPixels(bytes, width, height);
}

_Rgba _at(RgbaPixels image, int x, int y) {
  final i = (y * image.width + x) * 4;
  return (
    image.bytes[i],
    image.bytes[i + 1],
    image.bytes[i + 2],
    image.bytes[i + 3],
  );
}

/// Lingkaran bergaris dengan isi kosong, jari-jari 40.
bool _onRing(int x, int y, int cx, int cy) {
  final distance = math.sqrt(math.pow(x - cx, 2) + math.pow(y - cy, 2));
  return (distance - 40).abs() < 4;
}

void main() {
  void expectRingSticker(RgbaPixels result) {
    // Dipas-kan dengan gambarnya: 88 px ditambah tepi tipis.
    expect(result.width, inInclusiveRange(86, 102));
    expect(result.height, inInclusiveRange(86, 102));
    // Sudut kotaknya transparan: tidak ada lagi kartu putih.
    for (final (x, y) in [
      (0, 0),
      (result.width - 1, 0),
      (0, result.height - 1),
      (result.width - 1, result.height - 1),
      (8, 8),
    ]) {
      expect(_at(result, x, y).$4, 0, reason: 'sudut $x,$y');
    }
    // Bagian dalam gambar tetap terisi.
    expect(_at(result, result.width ~/ 2, result.height ~/ 2).$4, 255);
  }

  test('coretan kanvas transparan dipotong mengikuti bentuknya', () {
    expectRingSticker(
      DrawingCutout.cutOut(
        _image(
          300,
          400,
          (x, y) => _onRing(x, y, 90, 250) ? (20, 20, 40, 255) : (0, 0, 0, 0),
        ),
      ),
    );
  });

  test('foto kertas dengan bayangan dan bintik dipotong', () {
    final random = math.Random(1);
    expectRingSticker(
      DrawingCutout.cutOut(
        _image(300, 400, (x, y) {
          if (_onRing(x, y, 150, 200)) return (40, 60, 160, 255);
          if (x == 30 && y == 30) return (0, 0, 0, 255);
          // Terang di kiri atas, redup di kanan bawah.
          final light = 245 - (x + y) * 80 ~/ 700 + random.nextInt(7) - 3;
          return (light, light, light - 8, 255);
        }),
      ),
    );
  });

  test('kertas di atas meja: meja dan kertasnya sama-sama dibuang', () {
    expectRingSticker(
      DrawingCutout.cutOut(
        _image(300, 400, (x, y) {
          if (_onRing(x, y, 150, 200)) return (200, 40, 40, 255);
          final paper = x > 30 && x < 270 && y > 40 && y < 360;
          return paper ? (240, 240, 235, 255) : (110, 70, 40, 255);
        }),
      ),
    );
  });

  test('gambar kotak di foto tidak dikira selembar kertas', () {
    final result = DrawingCutout.cutOut(
      _image(300, 400, (x, y) {
        final outer = x >= 100 && x < 200 && y >= 150 && y < 250;
        final inner = x >= 107 && x < 193 && y >= 157 && y < 243;
        return outer && !inner ? (30, 30, 30, 255) : (240, 240, 236, 255);
      }),
    );
    expect(result.width, inInclusiveRange(100, 112));
    expect(_at(result, result.width ~/ 2, 8), (30, 30, 30, 255));
  });

  test('foto tanpa latar polos tetap ditampilkan utuh', () {
    final random = math.Random(2);
    final result = DrawingCutout.cutOut(
      _image(
        120,
        90,
        (x, y) => (
          random.nextInt(256),
          random.nextInt(256),
          random.nextInt(256),
          255,
        ),
      ),
    );
    expect((result.width, result.height), (120, 90));
    expect(_at(result, 0, 0).$4, 0);
    expect(_at(result, 60, 45).$4, 255);
  });

  test('file rusak tidak membuat error', () async {
    expect(await DrawingCutout.load(File('/tidak/ada.png')), isNull);
  });

  test('karakter selalu di dalam panggung pada semua gerakan', () {
    const stage = Size(360, 202);
    for (final image in const [Size(100, 100), Size(400, 80), Size(60, 300)]) {
      final box = characterSize(stage, image);
      for (final motion in StoryMotionType.values) {
        for (var i = 0; i <= 60; i++) {
          final pose = CharacterPose.at(
            motion: motion,
            t: i / 60,
            isPlaying: true,
          );
          final center = pose.centerIn(stage, box);
          final reason = '$motion $image t=${i / 60}';
          expect(center.dx - box.width / 2, greaterThanOrEqualTo(0), reason: reason);
          expect(center.dx + box.width / 2, lessThanOrEqualTo(360), reason: reason);
          expect(center.dy, inInclusiveRange(40, 190), reason: reason);
        }
      }
    }
  });
}
