import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';

/// Piksel RGBA dengan alpha belum dikalikan (straight).
class RgbaPixels {
  const RgbaPixels(this.bytes, this.width, this.height);

  final Uint8List bytes;
  final int width;
  final int height;
}

/// Mengubah gambar anak menjadi karakter seperti stiker: kertas kosong di
/// sekelilingnya dibuang dan ukurannya dipas-kan dengan gambar.
class DrawingCutout {
  const DrawingCutout._();

  static const _maxSide = 1024;

  /// Null bila file tidak bisa dibaca sebagai gambar.
  static Future<ui.Image?> load(File file) async {
    ui.Image? source;
    try {
      final buffer = await ui.ImmutableBuffer.fromUint8List(
        await file.readAsBytes(),
      );
      final codec = await ui.instantiateImageCodecWithSize(
        buffer,
        getTargetSize: (width, height) {
          final scale = math.min(1.0, _maxSide / math.max(width, height));
          return ui.TargetImageSize(
            width: math.max(1, (width * scale).round()),
            height: math.max(1, (height * scale).round()),
          );
        },
      );
      source = (await codec.getNextFrame()).image;
      codec.dispose();
      final data = await source.toByteData(
        format: ui.ImageByteFormat.rawStraightRgba,
      );
      if (data == null) return null;
      final result = await compute(
        cutOut,
        RgbaPixels(data.buffer.asUint8List(), source.width, source.height),
      );
      return await _toImage(result);
    } on Object {
      return null;
    } finally {
      source?.dispose();
    }
  }

  static Future<ui.Image> _toImage(RgbaPixels pixels) {
    final bytes = Uint8List.fromList(pixels.bytes);
    for (var i = 0; i < bytes.length; i += 4) {
      final alpha = bytes[i + 3];
      for (var c = 0; c < 3; c++) {
        bytes[i + c] = bytes[i + c] * alpha ~/ 255;
      }
    }
    final completer = Completer<ui.Image>();
    ui.decodeImageFromPixels(
      bytes,
      pixels.width,
      pixels.height,
      ui.PixelFormat.rgba8888,
      completer.complete,
    );
    return completer.future;
  }

  @visibleForTesting
  static RgbaPixels cutOut(RgbaPixels input) {
    var source = input;
    var outside = _outside(source);
    var box = _contentBox(source, outside);

    // Foto selembar kertas di atas meja: yang tersisa adalah kertasnya, jadi
    // potong sedikit ke dalam kertas lalu buang kertasnya juga.
    if (box != null && _looksLikeSheet(source, outside, box)) {
      final inset = (math.min(box.width, box.height) * 0.04).ceil();
      final sheet = _crop(source, box.inflate(-inset));
      final sheetOutside = _outside(sheet);
      final sheetBox = _contentBox(sheet, sheetOutside);
      if (sheetBox != null) {
        source = sheet;
        outside = sheetOutside;
        box = sheetBox;
      }
    }

    final removed = outside.where((value) => value == 1).length;
    if (box == null || removed < outside.length * 0.08) {
      return _roundedPhoto(input);
    }
    return _sticker(source, outside, box);
  }

  /// 1 untuk latar yang tersambung ke tepi gambar.
  ///
  /// Warna latar mengikuti tetangganya sedikit demi sedikit, jadi bayangan
  /// halus di foto ikut terbuang tetapi garis gambar menghentikannya.
  static Uint8List _outside(RgbaPixels image) {
    const tolerance = 30;
    final RgbaPixels(:bytes, :width, :height) = image;
    final count = width * height;
    final outside = Uint8List(count);
    final paper = Float32List(count * 3);
    final queue = Int32List(count);
    var head = 0;
    var tail = 0;

    void add(int pixel, int from) {
      if (outside[pixel] == 1) return;
      final i = pixel * 4;
      final transparent = bytes[i + 3] < 24;
      if (!transparent && from >= 0) {
        for (var c = 0; c < 3; c++) {
          if ((bytes[i + c] - paper[from * 3 + c]).abs() > tolerance) return;
        }
      }
      for (var c = 0; c < 3; c++) {
        // Di kanvas transparan, coretan apa pun berbeda dari latarnya.
        paper[pixel * 3 + c] = transparent
            ? -1000
            : from < 0
            ? bytes[i + c].toDouble()
            : paper[from * 3 + c] * 0.92 + bytes[i + c] * 0.08;
      }
      outside[pixel] = 1;
      queue[tail++] = pixel;
    }

    // Titik awal di tepi hanya yang mirip warna tepi pada umumnya, supaya
    // gambar yang menyentuh pinggir kertas tidak ikut terbuang.
    final edge = <int>[
      for (var x = 0; x < width; x++) ...[x, (height - 1) * width + x],
      for (var y = 0; y < height; y++) ...[y * width, y * width + width - 1],
    ];
    int median(int channel) {
      final values = [for (final p in edge) bytes[p * 4 + channel]]..sort();
      return values[values.length ~/ 2];
    }

    final typical = [median(0), median(1), median(2), median(3)];
    for (final pixel in edge) {
      final i = pixel * 4;
      final similar = typical[3] < 24
          ? bytes[i + 3] < 24
          : [0, 1, 2].every((c) => (bytes[i + c] - typical[c]).abs() < 60);
      if (similar) add(pixel, -1);
    }

    while (head < tail) {
      final pixel = queue[head++];
      final x = pixel % width;
      if (x > 0) add(pixel - 1, pixel);
      if (x < width - 1) add(pixel + 1, pixel);
      if (pixel >= width) add(pixel - width, pixel);
      if (pixel < count - width) add(pixel + width, pixel);
    }
    _dropSpecks(outside, width, height, queue);
    return outside;
  }

  /// Membuang bintik kecil (debu, noise foto) yang tersisa.
  static void _dropSpecks(
    Uint8List outside,
    int width,
    int height,
    Int32List queue,
  ) {
    final seen = Uint8List(outside.length);
    final groups = <(int, int)>[];
    var tail = 0;
    var largest = 0;
    for (var start = 0; start < outside.length; start++) {
      if (outside[start] == 1 || seen[start] == 1) continue;
      final first = tail;
      var head = tail;
      seen[start] = 1;
      queue[tail++] = start;
      while (head < tail) {
        final pixel = queue[head++];
        final x = pixel % width;
        for (var dy = -1; dy <= 1; dy++) {
          for (var dx = -1; dx <= 1; dx++) {
            final next = pixel + dy * width + dx;
            if (x + dx < 0 || x + dx >= width) continue;
            if (next < 0 || next >= outside.length) continue;
            if (outside[next] == 1 || seen[next] == 1) continue;
            seen[next] = 1;
            queue[tail++] = next;
          }
        }
      }
      groups.add((first, tail));
      largest = math.max(largest, tail - first);
    }
    final minimum = math.min(largest, math.max(6, largest * 0.004));
    for (final (first, last) in groups) {
      if (last - first >= minimum) continue;
      for (var i = first; i < last; i++) {
        outside[queue[i]] = 1;
      }
    }
  }

  static math.Rectangle<int>? _contentBox(RgbaPixels image, Uint8List outside) {
    var left = image.width;
    var top = image.height;
    var right = -1;
    var bottom = -1;
    for (var y = 0; y < image.height; y++) {
      for (var x = 0; x < image.width; x++) {
        if (outside[y * image.width + x] == 1) continue;
        left = math.min(left, x);
        right = math.max(right, x);
        top = math.min(top, y);
        bottom = math.max(bottom, y);
      }
    }
    if (right < left) return null;
    return math.Rectangle(left, top, right - left + 1, bottom - top + 1);
  }

  /// Hampir memenuhi kotaknya dan tepinya berwarna kertas. Tepi sebuah
  /// gambar adalah garisnya, jadi rumah kotak tidak dikira selembar kertas.
  static bool _looksLikeSheet(
    RgbaPixels image,
    Uint8List outside,
    math.Rectangle<int> box,
  ) {
    if (box.width < 60 || box.height < 60) return false;
    var kept = 0;
    for (var y = box.top; y < box.top + box.height; y++) {
      for (var x = box.left; x < box.left + box.width; x++) {
        if (outside[y * image.width + x] == 0) kept++;
      }
    }
    if (kept < box.width * box.height * 0.72) return false;

    bool isPaper(int pixel) {
      final r = image.bytes[pixel * 4];
      final g = image.bytes[pixel * 4 + 1];
      final b = image.bytes[pixel * 4 + 2];
      final low = math.min(r, math.min(g, b));
      final high = math.max(r, math.max(g, b));
      return image.bytes[pixel * 4 + 3] > 200 && low > 140 && high - low < 48;
    }

    var samples = 0;
    var paper = 0;
    // Dari tiap sisi, masuk sampai bertemu isi lalu 3 piksel lagi untuk
    // melewati tepi foto yang buram.
    void probe(int start, int step, int length) {
      for (var i = 0; i < length - 3; i++) {
        if (outside[start + step * i] == 1) continue;
        samples++;
        if (isPaper(start + step * (i + 3))) paper++;
        return;
      }
    }

    final width = image.width;
    final right = box.left + box.width - 1;
    final bottom = box.top + box.height - 1;
    for (var i = 1; i < 40; i++) {
      final row = (box.top + box.height * i ~/ 40) * width;
      final column = box.left + box.width * i ~/ 40;
      probe(row + box.left, 1, box.width);
      probe(row + right, -1, box.width);
      probe(box.top * width + column, width, box.height);
      probe(bottom * width + column, -width, box.height);
    }
    return paper > samples * 0.7;
  }

  static RgbaPixels _crop(RgbaPixels image, math.Rectangle<int> box) {
    final bytes = Uint8List(box.width * box.height * 4);
    for (var y = 0; y < box.height; y++) {
      final from = ((box.top + y) * image.width + box.left) * 4;
      bytes.setRange(
        y * box.width * 4,
        (y + 1) * box.width * 4,
        image.bytes,
        from,
      );
    }
    return RgbaPixels(bytes, box.width, box.height);
  }

  /// Bagian dalam gambar tetap putih seperti kertas, dengan tepi putih tipis
  /// mengikuti bentuknya supaya jelas di latar mana pun.
  static RgbaPixels _sticker(
    RgbaPixels image,
    Uint8List outside,
    math.Rectangle<int> box,
  ) {
    final border = math.max(2.0, math.max(box.width, box.height) * 0.022);
    final pad = border.ceil() + 2;
    final width = box.width + pad * 2;
    final height = box.height + pad * 2;
    final distance = Float32List(width * height)
      ..fillRange(0, width * height, 1e6);
    final bytes = Uint8List(width * height * 4);

    for (var y = 0; y < box.height; y++) {
      for (var x = 0; x < box.width; x++) {
        final from = (box.top + y) * image.width + box.left + x;
        if (outside[from] == 1) continue;
        final to = (y + pad) * width + x + pad;
        distance[to] = 0;
        final alpha = image.bytes[from * 4 + 3];
        for (var c = 0; c < 3; c++) {
          final color = image.bytes[from * 4 + c];
          bytes[to * 4 + c] = (color * alpha + 255 * (255 - alpha)) ~/ 255;
        }
        bytes[to * 4 + 3] = 255;
      }
    }

    // Jarak ke gambar (chamfer dua arah) untuk membuat tepi yang halus.
    void relax(int pixel, int other, double step) {
      final value = distance[other] + step;
      if (value < distance[pixel]) distance[pixel] = value;
    }

    for (var y = 1; y < height - 1; y++) {
      for (var x = 1; x < width - 1; x++) {
        final p = y * width + x;
        relax(p, p - 1, 1);
        relax(p, p - width, 1);
        relax(p, p - width - 1, 1.414);
        relax(p, p - width + 1, 1.414);
      }
    }
    for (var y = height - 2; y > 0; y--) {
      for (var x = width - 2; x > 0; x--) {
        final p = y * width + x;
        relax(p, p + 1, 1);
        relax(p, p + width, 1);
        relax(p, p + width + 1, 1.414);
        relax(p, p + width - 1, 1.414);
      }
    }
    for (var p = 0; p < distance.length; p++) {
      if (distance[p] == 0) continue;
      final alpha = ((border + 0.5 - distance[p]).clamp(0.0, 1.0) * 255);
      if (alpha <= 0) continue;
      bytes.fillRange(p * 4, p * 4 + 3, 255);
      bytes[p * 4 + 3] = alpha.round();
    }
    return RgbaPixels(bytes, width, height);
  }

  /// Foto tanpa latar polos tidak bisa dipotong; sudutnya dibulatkan saja.
  static RgbaPixels _roundedPhoto(RgbaPixels image) {
    final RgbaPixels(:width, :height) = image;
    final bytes = Uint8List.fromList(image.bytes);
    final radius = math.min(width, height) * 0.16;
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        final dx = math.max(radius - x, x - (width - 1 - radius));
        final dy = math.max(radius - y, y - (height - 1 - radius));
        if (dx <= 0 || dy <= 0) continue;
        final cover = (radius + 0.5 - math.sqrt(dx * dx + dy * dy)).clamp(0, 1);
        final i = (y * width + x) * 4 + 3;
        bytes[i] = (bytes[i] * cover).round();
      }
    }
    return RgbaPixels(bytes, width, height);
  }
}

extension on math.Rectangle<int> {
  math.Rectangle<int> inflate(int amount) => math.Rectangle(
    left - amount,
    top - amount,
    math.max(1, width + amount * 2),
    math.max(1, height + amount * 2),
  );
}
