import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../models/cerita_model.dart';

/// Posisi dan bentuk karakter pada satu saat. Jarak memakai satuan tinggi
/// panggung supaya geraknya sama di semua ukuran layar.
class CharacterPose {
  const CharacterPose({
    this.dx = 0,
    this.lift = 0,
    this.rotation = 0,
    this.stretch = 0,
    this.bend = 0,
    this.wave = 0,
    this.flap = 0,
    this.phase = 0,
    this.scale = 1,
    this.grounded = true,
  });

  final double dx;

  /// Tinggi dari tempat berpijak.
  final double lift;
  final double rotation;

  /// Positif memanjang ke atas, negatif gepeng.
  final double stretch;

  /// Bagian atas condong ke samping sementara kaki tetap di tempat.
  final double bend;

  /// Lengkungan tubuh seperti ikan berenang.
  final double wave;

  /// Sisi kiri dan kanan naik turun seperti sayap.
  final double flap;
  final double phase;
  final double scale;

  /// False untuk karakter yang melayang di tengah panggung.
  final bool grounded;

  /// [t] dan [tapT] 0..1; [enterT] 0..1 saat karakter muncul.
  factory CharacterPose.at({
    required StoryMotionType motion,
    required double t,
    double tapT = 0,
    double enterT = 1,
    bool isPlaying = false,
  }) {
    final phase = t * 2 * math.pi;
    final energy = isPlaying ? 1.0 : 0.75;
    var dx = 0.0;
    var lift = 0.0;
    var rotation = 0.0;
    var stretch = 0.0;
    var bend = 0.0;
    var wave = 0.0;
    var flap = 0.0;

    /// Lompatan [count] kali per putaran: gepeng saat mendarat, memanjang
    /// saat melayang.
    void hop(int count, double height) {
      final step = (t * count) % 1;
      final air = 4 * step * (1 - step);
      lift = air * height * energy;
      stretch = (air - 0.35) * 0.22 * energy;
    }

    switch (motion) {
      case StoryMotionType.idleBounce:
        stretch = math.sin(phase * 2) * 0.05;
        bend = math.sin(phase) * 0.12 * energy;
      case StoryMotionType.walkHop:
        hop(6, 0.13);
        dx = math.sin(phase) * 0.52 * energy;
        bend = math.cos(phase) * 0.14;
        rotation = math.sin(phase * 6) * 0.05;
      case StoryMotionType.driveSlide:
        dx = math.sin(phase) * 0.62 * energy;
        // Condong ke belakang saat melaju, dengan guncangan jalan.
        bend = -math.cos(phase) * 0.13;
        stretch = math.sin(phase * 14) * 0.025;
        lift = math.sin(phase * 14).abs() * 0.012;
      case StoryMotionType.flyFloat:
        dx = math.sin(phase) * 0.5 * energy;
        lift = math.sin(phase * 2) * 0.11 * energy;
        rotation = math.cos(phase) * 0.13;
        flap = math.sin(phase * 5) * 0.09;
      case StoryMotionType.swimWave:
        dx = math.sin(phase) * 0.55 * energy;
        lift = math.sin(phase * 2) * 0.07;
        rotation = math.cos(phase * 2) * 0.06;
        wave = 0.05;
      case StoryMotionType.celebrateSpin:
        hop(3, 0.2);
        // Berputar penuh pada lompatan ketiga.
        final spin = ((t * 3) - 2).clamp(0.0, 1.0);
        rotation = Curves.easeInOut.transform(spin) * 2 * math.pi;
        bend = spin > 0 ? 0 : math.sin(phase * 3) * 0.12;
    }

    if (tapT > 0 && tapT < 1) {
      final air = math.sin(tapT * math.pi);
      lift += air * 0.2;
      stretch += math.sin(tapT * math.pi * 3) * 0.2 * (1 - tapT);
      rotation += Curves.easeInOut.transform(tapT) * 2 * math.pi;
    }

    return CharacterPose(
      dx: dx,
      lift: lift,
      rotation: rotation,
      stretch: stretch,
      bend: bend,
      wave: wave,
      flap: flap,
      phase: phase * 3,
      scale: Curves.elasticOut.transform(enterT.clamp(0.0, 1.0)),
      grounded:
          motion != StoryMotionType.flyFloat &&
          motion != StoryMotionType.swimWave,
    );
  }

  /// Titik tengah karakter berukuran [character] di panggung [stage].
  Offset centerIn(Size stage, Size character) {
    final base = grounded
        ? stage.height * 0.9 - character.height * scale / 2
        : stage.height * 0.5;
    // Karakter lebar tetap berada di dalam panggung.
    final room = math.max(0.0, (stage.width - character.width) / 2 - 6);
    return Offset(
      stage.width / 2 + (dx * stage.height).clamp(-room, room),
      base - lift * stage.height,
    );
  }
}

/// Ukuran karakter yang pas di panggung tanpa mengubah perbandingannya.
Size characterSize(Size stage, Size image) {
  final scale = math.min(
    stage.width * 0.42 / image.width,
    stage.height * 0.62 / image.height,
  );
  return image * scale;
}

/// Menggambar karya anak di atas jaring elastis, sehingga gambarnya sendiri
/// yang menekuk dan memantul, bukan hanya bergeser.
class StoryCharacterPainter extends CustomPainter {
  const StoryCharacterPainter({required this.image, required this.pose});

  final ui.Image image;
  final CharacterPose pose;

  static const _columns = 10;
  static const _rows = 10;

  @override
  void paint(Canvas canvas, Size size) {
    final box = characterSize(
      size,
      Size(image.width.toDouble(), image.height.toDouble()),
    );
    final center = pose.centerIn(size, box);

    if (pose.grounded) {
      // Makin tinggi melompat, bayangannya makin kecil.
      final near = (1 - pose.lift * 2.2).clamp(0.35, 1.0) * pose.scale;
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(center.dx, size.height * 0.905),
          width: box.width * 0.82 * near,
          height: size.height * 0.05 * near,
        ),
        Paint()..color = Colors.black.withValues(alpha: 0.18 * near),
      );
    }

    final positions = Float32List((_columns + 1) * (_rows + 1) * 2);
    final texture = Float32List(positions.length);
    var i = 0;
    for (var row = 0; row <= _rows; row++) {
      for (var column = 0; column <= _columns; column++) {
        final u = column / _columns;
        final v = row / _rows;
        final point = _deform(u - 0.5, v, box);
        positions[i] = point.dx;
        positions[i + 1] = point.dy;
        texture[i] = u * image.width;
        texture[i + 1] = v * image.height;
        i += 2;
      }
    }

    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..rotate(pose.rotation)
      ..scale(pose.scale);
    canvas.drawVertices(
      ui.Vertices.raw(
        VertexMode.triangles,
        positions,
        textureCoordinates: texture,
        indices: _indices,
      ),
      BlendMode.srcOver,
      Paint()
        ..isAntiAlias = true
        ..shader = ui.ImageShader(
          image,
          TileMode.clamp,
          TileMode.clamp,
          Matrix4.identity().storage,
          filterQuality: FilterQuality.medium,
        ),
    );
    canvas.restore();
  }

  Offset _deform(double u, double v, Size box) {
    final up = 1 - v;
    final tall = 1 + pose.stretch;
    // Saat memanjang ia menipis, saat gepeng ia melebar.
    final wide = 1 / math.sqrt(tall);
    final x = u * wide + pose.bend * up * up;
    final y =
        0.5 -
        up * tall +
        math.sin(u * math.pi * 2 - pose.phase) * pose.wave -
        math.pow(u.abs() * 2, 1.6) * pose.flap;
    return Offset(x * box.width, y * box.height);
  }

  static final _indices = Uint16List.fromList([
    for (var row = 0; row < _rows; row++)
      for (var column = 0; column < _columns; column++)
        ...() {
          final a = row * (_columns + 1) + column;
          final b = a + _columns + 1;
          return [a, a + 1, b, a + 1, b + 1, b];
        }(),
  ]);

  @override
  bool shouldRepaint(StoryCharacterPainter oldDelegate) => true;
}

/// Efek kecil di sekitar karakter: debu, gelembung, atau kilau.
class StoryTrailPainter extends CustomPainter {
  const StoryTrailPainter({
    required this.motion,
    required this.progress,
    required this.tapProgress,
    required this.character,
  });

  final StoryMotionType motion;
  final double progress;
  final double tapProgress;

  /// Area karakter di panggung.
  final Rect character;

  static const _confetti = [
    Color(0xFFFFC928),
    Color(0xFFFF6B8A),
    Color(0xFF7C4DFF),
    Color(0xFF38BDF8),
    Color(0xFF34D399),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    switch (motion) {
      case StoryMotionType.walkHop || StoryMotionType.driveSlide:
        _drift(canvas, count: 5, speed: 9, (life, seed) {
          final side = math.cos(progress * 2 * math.pi) >= 0 ? -1 : 1;
          canvas.drawCircle(
            Offset(
              character.center.dx +
                  side * (character.width * 0.4 + life * size.height * 0.16),
              size.height * 0.9 - life * size.height * (0.03 + seed * 0.05),
            ),
            size.height * (0.012 + life * 0.022),
            Paint()..color = Colors.white.withValues(alpha: 0.6 * (1 - life)),
          );
        });
      case StoryMotionType.swimWave:
        _drift(canvas, count: 7, speed: 3, (life, seed) {
          canvas.drawCircle(
            Offset(
              character.center.dx +
                  (seed - 0.5) * character.width +
                  math.sin(life * 9 + seed * 6) * 4,
              character.center.dy - life * size.height * 0.45,
            ),
            size.height * (0.012 + seed * 0.018),
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.6
              ..color = Colors.white.withValues(alpha: 0.9 * (1 - life)),
          );
        });
      case StoryMotionType.flyFloat || StoryMotionType.celebrateSpin:
        _drift(canvas, count: 8, speed: 3, (life, seed) {
          final angle = seed * 2 * math.pi;
          _star(
            canvas,
            character.center +
                Offset(
                  math.cos(angle) * character.width * (0.5 + life * 0.35),
                  math.sin(angle) * character.height * (0.5 + life * 0.35),
                ),
            size.height * 0.026 * math.sin(life * math.pi),
            const Color(0xFFFFD54F),
          );
        });
      case StoryMotionType.idleBounce:
        break;
    }

    if (tapProgress > 0 && tapProgress < 1) {
      final reach = Curves.easeOut.transform(tapProgress);
      for (var i = 0; i < 16; i++) {
        final angle = i / 16 * 2 * math.pi;
        _star(
          canvas,
          character.center +
              Offset(math.cos(angle), math.sin(angle) + reach * 0.35) *
                  (size.height * (0.2 + (i.isEven ? 0.34 : 0.22) * reach)),
          size.height * 0.036 * (1 - tapProgress * 0.5),
          _confetti[i % _confetti.length].withValues(alpha: 1 - tapProgress),
        );
      }
    }
  }

  void _drift(
    Canvas canvas,
    void Function(double life, double seed) draw, {
    required int count,
    required int speed,
  }) {
    for (var i = 0; i < count; i++) {
      draw((progress * speed + i / count) % 1, (i * 0.618) % 1);
    }
  }

  void _star(Canvas canvas, Offset center, double radius, Color color) {
    final path = Path();
    for (var i = 0; i < 8; i++) {
      final reach = i.isEven ? radius : radius * 0.42;
      final angle = i * math.pi / 4;
      final point =
          center + Offset(math.cos(angle) * reach, math.sin(angle) * reach);
      i == 0 ? path.moveTo(point.dx, point.dy) : path.lineTo(point.dx, point.dy);
    }
    canvas.drawPath(path..close(), Paint()..color = color);
  }

  @override
  bool shouldRepaint(StoryTrailPainter oldDelegate) => true;
}
