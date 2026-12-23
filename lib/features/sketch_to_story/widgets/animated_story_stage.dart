import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../models/cerita_model.dart';

/// Panggung cerita animasi interaktif untuk halaman [CeritaScreen].
///
/// Menampilkan latar belakang bertema [sceneTheme] dengan gerak ambient halus,
/// gambar anak (dari [cutoutImageUrl] atau [imageFile]) yang bergerak sesuai
/// [motionType], serta reaksi membal + partikel bintang saat diketuk.
class AnimatedStoryStage extends StatefulWidget {
  const AnimatedStoryStage({
    super.key,
    required this.imageFile,
    required this.sceneTheme,
    required this.motionType,
    this.cutoutImageUrl,
    this.isPlaying = false,
    this.sceneIndex = 0,
    this.totalScenes = 1,
    this.onCharacterTap,
  });

  final File imageFile;
  final String? cutoutImageUrl;
  final StorySceneTheme sceneTheme;
  final StoryMotionType motionType;
  final bool isPlaying;
  final int sceneIndex;
  final int totalScenes;
  final VoidCallback? onCharacterTap;

  @override
  State<AnimatedStoryStage> createState() => _AnimatedStoryStageState();
}

class _AnimatedStoryStageState extends State<AnimatedStoryStage>
    with TickerProviderStateMixin {
  late final AnimationController _ambientCtrl;
  late final AnimationController _motionCtrl;
  late final AnimationController _tapCtrl;

  @override
  void initState() {
    super.initState();
    _ambientCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();

    _motionCtrl = AnimationController(
      vsync: this,
      duration: _durationForMotion(widget.motionType),
    )..repeat();

    _tapCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
  }

  @override
  void didUpdateWidget(covariant AnimatedStoryStage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.motionType != widget.motionType) {
      _motionCtrl
        ..duration = _durationForMotion(widget.motionType)
        ..repeat();
    }
  }

  Duration _durationForMotion(StoryMotionType motion) {
    return switch (motion) {
      StoryMotionType.idleBounce => const Duration(milliseconds: 2200),
      StoryMotionType.walkHop => const Duration(milliseconds: 1400),
      StoryMotionType.driveSlide => const Duration(milliseconds: 3000),
      StoryMotionType.flyFloat => const Duration(milliseconds: 2600),
      StoryMotionType.swimWave => const Duration(milliseconds: 2400),
      StoryMotionType.celebrateSpin => const Duration(milliseconds: 1500),
    };
  }

  void _handleCharacterTap() {
    _tapCtrl.forward(from: 0);
    widget.onCharacterTap?.call();
  }

  @override
  void dispose() {
    _ambientCtrl.dispose();
    _motionCtrl.dispose();
    _tapCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: AspectRatio(
          aspectRatio: 16 / 9,
          child: AnimatedBuilder(
            animation: Listenable.merge([_ambientCtrl, _motionCtrl, _tapCtrl]),
            builder: (context, _) {
              final palette = _StagePalette.fromTheme(widget.sceneTheme);
              final motionPose = _computeMotionPose(
                motion: widget.motionType,
                t: _motionCtrl.value,
                tapT: _tapCtrl.value,
                isPlaying: widget.isPlaying,
              );

              return Stack(
                fit: StackFit.expand,
                children: [
                  // Layer 1: Background bertema & gerak ambient
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.easeOut,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: palette.skyGradient,
                      ),
                    ),
                    child: CustomPaint(
                      painter: _StageBackgroundPainter(
                        theme: widget.sceneTheme,
                        palette: palette,
                        progress: _ambientCtrl.value,
                      ),
                    ),
                  ),

                  // Layer 2: Bayangan lembut di bawah karakter
                  Align(
                    alignment: const Alignment(0, 0.72),
                    child: Transform.translate(
                      offset: Offset(motionPose.dx, 0),
                      child: Transform.scale(
                        scaleX: motionPose.shadowScale,
                        scaleY: 0.35,
                        child: Container(
                          width: 96,
                          height: 36,
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(48),
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Layer 3: Karakter gambar anak yang bergerak & interaktif
                  Center(
                    child: GestureDetector(
                      onTap: _handleCharacterTap,
                      behavior: HitTestBehavior.opaque,
                      child: Transform.translate(
                        offset: Offset(motionPose.dx, motionPose.dy),
                        child: Transform.rotate(
                          angle: motionPose.rotation,
                          child: Transform.scale(
                            scaleX: motionPose.scaleX,
                            scaleY: motionPose.scaleY,
                            child: _CharacterArtwork(
                              imageFile: widget.imageFile,
                              cutoutImageUrl: widget.cutoutImageUrl,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Layer 4: Partikel bintang saat diketuk / celebrate
                  if (_tapCtrl.isAnimating ||
                      widget.motionType == StoryMotionType.celebrateSpin)
                    IgnorePointer(
                      child: CustomPaint(
                        painter: _SparkleBurstPainter(
                          progress: _tapCtrl.isAnimating
                              ? _tapCtrl.value
                              : _motionCtrl.value,
                          isTapBurst: _tapCtrl.isAnimating,
                        ),
                      ),
                    ),

                  // Layer 5: Badge adegan & petunjuk interaksi
                  Positioned(
                    top: 10,
                    left: 10,
                    child: _StageBadge(
                      label:
                          'Adegan ${widget.sceneIndex + 1}/${widget.totalScenes}',
                    ),
                  ),
                  const Positioned(
                    bottom: 10,
                    right: 10,
                    child: _StageBadge(
                      label: 'Ketuk gambar ✨',
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _CharacterArtwork extends StatelessWidget {
  const _CharacterArtwork({
    required this.imageFile,
    this.cutoutImageUrl,
  });

  final File imageFile;
  final String? cutoutImageUrl;

  @override
  Widget build(BuildContext context) {
    final hasCutout = cutoutImageUrl != null && cutoutImageUrl!.isNotEmpty;
    final hasLocalFile =
        !kIsWeb && imageFile.path.isNotEmpty && imageFile.existsSync();

    if (hasCutout) {
      return ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 150, maxHeight: 130),
        child: Image.network(
          cutoutImageUrl!,
          fit: BoxFit.contain,
          errorBuilder: (_, _, _) => _buildLocalOrPlaceholder(hasLocalFile),
        ),
      );
    }

    return _buildLocalOrPlaceholder(hasLocalFile);
  }

  Widget _buildLocalOrPlaceholder(bool hasLocalFile) {
    if (!hasLocalFile) {
      return Container(
        width: 112,
        height: 112,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white, width: 4),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF4B32A8).withValues(alpha: 0.16),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: const Center(
          child: Icon(
            Icons.auto_awesome_rounded,
            size: 50,
            color: Color(0xFF7C4DFF),
          ),
        ),
      );
    }

    return Container(
      constraints: const BoxConstraints(maxWidth: 146, maxHeight: 126),
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF4B32A8).withValues(alpha: 0.18),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(15),
        child: Image.file(
          imageFile,
          fit: BoxFit.contain,
          errorBuilder: (_, _, _) => const SizedBox(
            width: 96,
            height: 96,
            child: Icon(
              Icons.broken_image_rounded,
              size: 42,
              color: Color(0xFFDDD5FF),
            ),
          ),
        ),
      ),
    );
  }
}

class _StageBadge extends StatelessWidget {
  const _StageBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.86),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: Color(0xFF2B1E70),
          fontFamily: 'Poppins',
        ),
      ),
    );
  }
}

class _MotionPose {
  const _MotionPose({
    this.dx = 0,
    this.dy = 0,
    this.rotation = 0,
    this.scaleX = 1,
    this.scaleY = 1,
    this.shadowScale = 1,
  });

  final double dx;
  final double dy;
  final double rotation;
  final double scaleX;
  final double scaleY;
  final double shadowScale;
}

_MotionPose _computeMotionPose({
  required StoryMotionType motion,
  required double t,
  required double tapT,
  required bool isPlaying,
}) {
  final phase = t * 2 * math.pi;
  final energy = isPlaying ? 1.15 : 0.85;

  double dx = 0;
  double dy = 0;
  double rotation = 0;
  double scaleX = 1;
  double scaleY = 1;

  switch (motion) {
    case StoryMotionType.idleBounce:
      dy = -math.sin(phase) * 5 * energy;
      final breath = math.sin(phase) * 0.03;
      scaleX = 1 + breath;
      scaleY = 1 - breath * 0.7;
    case StoryMotionType.walkHop:
      final hop = math.sin(phase * 2).abs();
      dx = math.sin(phase) * 26 * energy;
      dy = -hop * 16 * energy;
      rotation = math.cos(phase * 2) * 0.07;
    case StoryMotionType.driveSlide:
      dx = math.sin(phase) * 44 * energy;
      dy = -math.sin(phase * 6).abs() * 3.0;
      rotation = math.cos(phase) * 0.04;
    case StoryMotionType.flyFloat:
      dx = math.sin(phase) * 22 * energy;
      dy = -12 - math.sin(phase * 2) * 12 * energy;
      rotation = math.cos(phase) * 0.08;
    case StoryMotionType.swimWave:
      dx = math.sin(phase) * 30 * energy;
      dy = math.sin(phase * 2) * 8 * energy;
      rotation = math.sin(phase * 2) * 0.09;
    case StoryMotionType.celebrateSpin:
      final jump = math.sin(phase * 2).abs();
      dy = -jump * 18 * energy;
      rotation = math.sin(phase * 2) * 0.14;
      scaleX = 1 + jump * 0.07;
      scaleY = 1 + jump * 0.07;
  }

  // Reaksi ekstra saat anak mengetuk gambar karakter.
  if (tapT > 0 && tapT < 1) {
    final pop = math.sin(tapT * math.pi);
    dy -= pop * 22;
    scaleX += pop * 0.18;
    scaleY += pop * 0.18;
    rotation += math.sin(tapT * math.pi * 4) * 0.12 * (1 - tapT);
  }

  final heightRatio = (-dy / 36).clamp(0.0, 0.45);
  final shadowScale = (1 - heightRatio).clamp(0.55, 1.05);

  return _MotionPose(
    dx: dx,
    dy: dy,
    rotation: rotation,
    scaleX: scaleX,
    scaleY: scaleY,
    shadowScale: shadowScale,
  );
}

class _StagePalette {
  const _StagePalette({
    required this.skyGradient,
    required this.hillBack,
    required this.hillFront,
    required this.accent,
    this.isNight = false,
  });

  final List<Color> skyGradient;
  final Color hillBack;
  final Color hillFront;
  final Color accent;
  final bool isNight;

  static _StagePalette fromTheme(StorySceneTheme theme) {
    return switch (theme) {
      StorySceneTheme.village => const _StagePalette(
        skyGradient: [Color(0xFFB3E5FC), Color(0xFFE1F5FE)],
        hillBack: Color(0xFFA5D6A7),
        hillFront: Color(0xFF81C784),
        accent: Color(0xFFFFD54F),
      ),
      StorySceneTheme.forest => const _StagePalette(
        skyGradient: [Color(0xFFC8E6C9), Color(0xFFE8F5E9)],
        hillBack: Color(0xFF81C784),
        hillFront: Color(0xFF4CAF50),
        accent: Color(0xFFA5D6A7),
      ),
      StorySceneTheme.ocean => const _StagePalette(
        skyGradient: [Color(0xFFB2EBF2), Color(0xFFE0F7FA)],
        hillBack: Color(0xFF4DD0E1),
        hillFront: Color(0xFF26C6DA),
        accent: Color(0xFFFFFFFF),
      ),
      StorySceneTheme.sky => const _StagePalette(
        skyGradient: [Color(0xFF90CAF9), Color(0xFFE3F2FD)],
        hillBack: Color(0xFFBBDEFB),
        hillFront: Color(0xFFE3F2FD),
        accent: Color(0xFFFFE082),
      ),
      StorySceneTheme.home => const _StagePalette(
        skyGradient: [Color(0xFFFFECB3), Color(0xFFFFF8E1)],
        hillBack: Color(0xFFFFCC80),
        hillFront: Color(0xFFFFB74D),
        accent: Color(0xFFCE93D8),
      ),
      StorySceneTheme.space => const _StagePalette(
        skyGradient: [Color(0xFF1A1446), Color(0xFF311B92)],
        hillBack: Color(0xFF4527A0),
        hillFront: Color(0xFF512DA8),
        accent: Color(0xFFFFE082),
        isNight: true,
      ),
      StorySceneTheme.defaultStage => const _StagePalette(
        skyGradient: [Color(0xFFEDE7F6), Color(0xFFF5F3FF)],
        hillBack: Color(0xFFD1C4E9),
        hillFront: Color(0xFFB39DDB),
        accent: Color(0xFFFFD54F),
      ),
    };
  }
}

class _StageBackgroundPainter extends CustomPainter {
  const _StageBackgroundPainter({
    required this.theme,
    required this.palette,
    required this.progress,
  });

  final StorySceneTheme theme;
  final _StagePalette palette;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    if (palette.isNight) {
      _paintStars(canvas, size);
    } else {
      _paintSunAndClouds(canvas, size);
    }

    // Bukit belakang
    final backHillPaint = Paint()..color = palette.hillBack;
    final backPath = Path()
      ..moveTo(0, h * 0.72)
      ..quadraticBezierTo(w * 0.25, h * 0.58, w * 0.55, h * 0.70)
      ..quadraticBezierTo(w * 0.82, h * 0.80, w, h * 0.65)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(backPath, backHillPaint);

    // Lapisan depan (gelombang laut atau bukit/lantai)
    final frontPaint = Paint()..color = palette.hillFront;
    if (theme == StorySceneTheme.ocean) {
      final waveShift = math.sin(progress * 2 * math.pi) * 8;
      final wavePath = Path()
        ..moveTo(0, h * 0.76 + waveShift)
        ..quadraticBezierTo(
          w * 0.25,
          h * 0.70 - waveShift,
          w * 0.5,
          h * 0.76 + waveShift,
        )
        ..quadraticBezierTo(
          w * 0.75,
          h * 0.82 - waveShift,
          w,
          h * 0.75 + waveShift,
        )
        ..lineTo(w, h)
        ..lineTo(0, h)
        ..close();
      canvas.drawPath(wavePath, frontPaint);
    } else {
      final frontPath = Path()
        ..moveTo(0, h * 0.80)
        ..quadraticBezierTo(w * 0.35, h * 0.72, w * 0.68, h * 0.82)
        ..quadraticBezierTo(w * 0.88, h * 0.88, w, h * 0.78)
        ..lineTo(w, h)
        ..lineTo(0, h)
        ..close();
      canvas.drawPath(frontPath, frontPaint);
    }

    // Jalan kecil untuk tema desa
    if (theme == StorySceneTheme.village) {
      final roadPaint = Paint()..color = const Color(0xFFFFE0B2);
      final roadPath = Path()
        ..moveTo(0, h * 0.86)
        ..quadraticBezierTo(w * 0.5, h * 0.80, w, h * 0.87)
        ..lineTo(w, h)
        ..lineTo(0, h)
        ..close();
      canvas.drawPath(roadPath, roadPaint);
    }
  }

  void _paintSunAndClouds(Canvas canvas, Size size) {
    final sunPaint = Paint()..color = palette.accent.withValues(alpha: 0.9);
    canvas.drawCircle(
      Offset(size.width * 0.84, size.height * 0.22),
      18,
      sunPaint,
    );

    final cloudPaint = Paint()..color = Colors.white.withValues(alpha: 0.78);
    final drift1 = ((progress * (size.width + 120)) % (size.width + 120)) - 60;
    final drift2 =
        (((progress + 0.5) * (size.width + 120)) % (size.width + 120)) - 60;

    _drawCloud(canvas, Offset(drift1, size.height * 0.24), 1.0, cloudPaint);
    _drawCloud(canvas, Offset(drift2, size.height * 0.38), 0.75, cloudPaint);
  }

  void _drawCloud(Canvas canvas, Offset center, double scale, Paint paint) {
    canvas.drawCircle(center, 14 * scale, paint);
    canvas.drawCircle(
      center + Offset(14 * scale, -4 * scale),
      16 * scale,
      paint,
    );
    canvas.drawCircle(
      center + Offset(28 * scale, 1 * scale),
      13 * scale,
      paint,
    );
  }

  void _paintStars(Canvas canvas, Size size) {
    final starPaint = Paint()..color = Colors.white;
    const starPositions = [
      Offset(0.15, 0.22),
      Offset(0.32, 0.14),
      Offset(0.54, 0.26),
      Offset(0.76, 0.16),
      Offset(0.88, 0.34),
      Offset(0.24, 0.42),
    ];

    for (var i = 0; i < starPositions.length; i++) {
      final twinkle =
          0.4 + 0.6 * math.sin((progress + i * 0.17) * 2 * math.pi).abs();
      starPaint.color = Colors.white.withValues(alpha: twinkle);
      canvas.drawCircle(
        Offset(
          size.width * starPositions[i].dx,
          size.height * starPositions[i].dy,
        ),
        2.5 + (i % 2),
        starPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _StageBackgroundPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.theme != theme;
  }
}

class _SparkleBurstPainter extends CustomPainter {
  const _SparkleBurstPainter({
    required this.progress,
    required this.isTapBurst,
  });

  final double progress;
  final bool isTapBurst;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = isTapBurst ? 36 + progress * 58 : 66.0;
    final opacity = isTapBurst
        ? (1 - progress).clamp(0.0, 1.0)
        : (0.4 + 0.4 * math.sin(progress * 2 * math.pi).abs());

    final paint = Paint()
      ..color = const Color(0xFFFFD54F).withValues(alpha: opacity);

    const count = 8;
    for (var i = 0; i < count; i++) {
      final angle = (i / count) * 2 * math.pi + (isTapBurst ? 0 : progress * 2);
      final pos = Offset(
        center.dx + math.cos(angle) * radius,
        center.dy + math.sin(angle) * radius * 0.72,
      );
      canvas.drawCircle(pos, isTapBurst ? 4.5 * (1 - progress * 0.4) : 3.5, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SparkleBurstPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.isTapBurst != isTapBurst;
  }
}
