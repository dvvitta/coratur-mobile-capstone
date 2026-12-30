import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../services/sfx_service.dart';
import 'sfx_widgets.dart';

/// Warna confetti; cerah tetapi tetap senada dengan tema aplikasi.
const _confettiColors = [
  Color(0xFFFFC928),
  Color(0xFFFF6B8A),
  Color(0xFF7C4DFF),
  Color(0xFF2EC46B),
  Color(0xFF3EC5F0),
  Color(0xFFF58B3C),
];

/// Panggung popup keberhasilan: sinar berputar di belakang, kartu melompat
/// masuk, lalu confetti di depan. Animasinya sekali jalan dan berhenti sendiri.
///
/// Dengan [celebrate] false hanya kartunya yang melompat masuk, misalnya untuk
/// popup jawaban salah.
class SuccessStage extends StatelessWidget {
  const SuccessStage({
    super.key,
    required this.child,
    required this.sfx,
    this.celebrate = true,
  });

  final Widget child;

  /// Diputar sekali saat panggung muncul.
  final Sfx sfx;
  final bool celebrate;

  @override
  Widget build(BuildContext context) {
    return SfxOnAppear(
      sfx: sfx,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (celebrate) const _OneShot(painter: _RaysPainter.new),
          Center(child: _PopIn(child: child)),
          if (celebrate) const SuccessConfetti(),
        ],
      ),
    );
  }
}

/// Ledakan confetti dan bintang satu kali. Tidak menghalangi sentuhan.
class SuccessConfetti extends StatelessWidget {
  const SuccessConfetti({super.key, this.pieces = 110});

  final int pieces;

  @override
  Widget build(BuildContext context) => _OneShot(
    painter: (progress) => _ConfettiPainter(progress, pieces: pieces),
  );
}

/// Percikan kecil dari titik tengah, untuk keberhasilan kecil di tengah
/// permainan (contoh: satu kepingan puzzle terpasang).
class SuccessSparkle extends StatelessWidget {
  const SuccessSparkle({super.key});

  @override
  Widget build(BuildContext context) => const _OneShot(
    duration: Duration(milliseconds: 750),
    painter: _SparklePainter.new,
  );
}

class _PopIn extends StatelessWidget {
  const _PopIn({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.4, end: 1),
      duration: const Duration(milliseconds: 800),
      curve: Curves.elasticOut,
      builder: (context, scale, child) =>
          Transform.scale(scale: scale, child: child),
      child: child,
    );
  }
}

/// Menjalankan [painter] dari 0 ke 1 sekali, lalu diam.
class _OneShot extends StatefulWidget {
  const _OneShot({
    required this.painter,
    this.duration = const Duration(milliseconds: 2600),
  });

  final CustomPainter Function(Animation<double> progress) painter;
  final Duration duration;

  @override
  State<_OneShot> createState() => _OneShotState();
}

class _OneShotState extends State<_OneShot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  )..forward();
  late final CustomPainter _painter = widget.painter(_controller);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Hormati pengaturan "kurangi gerakan" di perangkat.
    if (MediaQuery.disableAnimationsOf(context)) return const SizedBox.shrink();
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(painter: _painter, size: Size.infinite),
      ),
    );
  }
}

Path _starPath(double radius) {
  final path = Path();
  for (var i = 0; i < 10; i++) {
    final r = i.isEven ? radius : radius * 0.48;
    final angle = -math.pi / 2 + i * math.pi / 5;
    final x = math.cos(angle) * r;
    final y = math.sin(angle) * r;
    i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
  }
  return path..close();
}

class _RaysPainter extends CustomPainter {
  _RaysPainter(this.progress) : super(repaint: progress);

  final Animation<double> progress;

  static const _count = 14;

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.value;
    final center = size.center(Offset.zero);
    final grow = Curves.easeOutCubic.transform((t * 3).clamp(0.0, 1.0));
    final radius = size.longestSide * 0.62 * grow;
    if (radius <= 0) return;
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFFFE27A).withValues(alpha: 0.75 - 0.35 * t),
          const Color(0x00FFE27A),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius));

    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..rotate(Curves.easeOut.transform(t) * 0.9)
      ..translate(-center.dx, -center.dy);
    const sweep = math.pi / _count;
    final rays = Path();
    for (var i = 0; i < _count; i++) {
      rays
        ..moveTo(center.dx, center.dy)
        ..arcTo(
          Rect.fromCircle(center: center, radius: radius),
          i * 2 * sweep,
          sweep,
          false,
        )
        ..close();
    }
    canvas
      ..drawPath(rays, paint)
      ..restore();
  }

  @override
  bool shouldRepaint(_RaysPainter oldDelegate) => false;
}

/// Satu kepingan; kecepatan dalam satuan tinggi layar per durasi animasi.
class _Piece {
  _Piece(math.Random random, int index)
    : fromLeft = index.isEven,
      velocity = Offset(
        0.15 + random.nextDouble() * 1.0,
        -(1.5 + random.nextDouble() * 1.7),
      ),
      delay = random.nextDouble() * 0.12,
      size = 7 + random.nextDouble() * 8,
      spin = (random.nextDouble() - 0.5) * 22,
      flip = 8 + random.nextDouble() * 16,
      isStar = index % 5 == 0,
      color = _confettiColors[index % _confettiColors.length];

  final bool fromLeft;
  final Offset velocity;
  final double delay;
  final double size;
  final double spin;
  final double flip;
  final bool isStar;
  final Color color;
}

/// Dua meriam confetti dari sudut kiri dan kanan bawah.
class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.progress, {required int pieces})
    : _pieces = _build(pieces),
      super(repaint: progress);

  final Animation<double> progress;
  final List<_Piece> _pieces;

  static const _gravity = 3.4;

  static List<_Piece> _build(int count) {
    final random = math.Random();
    return List.generate(count, (i) => _Piece(random, i));
  }

  @override
  void paint(Canvas canvas, Size size) {
    final value = progress.value;
    if (value >= 1) return;
    final fade = ((1 - value) / 0.25).clamp(0.0, 1.0);
    final paint = Paint();
    for (final piece in _pieces) {
      final t = value - piece.delay;
      if (t <= 0) continue;
      final dx = piece.velocity.dx * t * size.width;
      final x = piece.fromLeft ? dx : size.width - dx;
      final y =
          size.height * (1.02 + piece.velocity.dy * t + 0.5 * _gravity * t * t);
      if (y > size.height + 30) continue;
      paint.color = piece.color.withValues(alpha: fade);
      canvas
        ..save()
        ..translate(x, y)
        ..rotate(piece.spin * t);
      if (piece.isStar) {
        canvas.drawPath(_starPath(piece.size), paint);
      } else {
        // Lebar berubah-ubah supaya kertasnya tampak berputar di udara.
        canvas
          ..scale(math.cos(piece.flip * t), 1)
          ..drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(
                center: Offset.zero,
                width: piece.size,
                height: piece.size * 1.5,
              ),
              const Radius.circular(2),
            ),
            paint,
          );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter oldDelegate) => false;
}

class _SparklePainter extends CustomPainter {
  _SparklePainter(this.progress) : super(repaint: progress);

  final Animation<double> progress;

  static const _count = 12;

  @override
  void paint(Canvas canvas, Size size) {
    final value = progress.value;
    if (value >= 1) return;
    final t = Curves.easeOutCubic.transform(value);
    final center = size.center(Offset.zero);
    final reach = size.shortestSide / 2;
    final fade = 1 - value;

    canvas.drawCircle(
      center,
      reach * 0.8 * t,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8 * fade
        ..color = const Color(0xFFFFC928).withValues(alpha: fade),
    );
    final paint = Paint();
    for (var i = 0; i < _count; i++) {
      final angle = i * 2 * math.pi / _count;
      final distance = reach * t * (i.isEven ? 0.92 : 0.66);
      paint.color = _confettiColors[i % _confettiColors.length].withValues(
        alpha: fade,
      );
      canvas
        ..save()
        ..translate(
          center.dx + math.cos(angle) * distance,
          center.dy + math.sin(angle) * distance,
        )
        ..rotate(t * 3)
        ..drawPath(_starPath(reach * (i.isEven ? 0.13 : 0.09)), paint)
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_SparklePainter oldDelegate) => false;
}
