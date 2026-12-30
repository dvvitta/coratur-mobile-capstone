import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../models/cerita_model.dart';
import '../services/drawing_cutout.dart';
import '../services/story_props.dart';
import 'story_character.dart';
import 'story_prop_layer.dart';

/// Panggung cerita animasi interaktif untuk halaman [CeritaScreen].
///
/// Menampilkan latar belakang bertema [sceneTheme] dengan gerak ambient halus,
/// gambar anak dari [imageFile] tanpa kertasnya yang bergerak sesuai
/// [motionType], serta lompatan berputar + bintang saat diketuk.
class AnimatedStoryStage extends StatefulWidget {
  const AnimatedStoryStage({
    super.key,
    required this.imageFile,
    required this.sceneTheme,
    required this.motionType,
    this.isPlaying = false,
    this.sceneIndex = 0,
    this.totalScenes = 1,
    this.onCharacterTap,
    this.props = const [],
    this.onPropTap,
  });

  final File imageFile;
  final StorySceneTheme sceneTheme;
  final StoryMotionType motionType;
  final bool isPlaying;
  final int sceneIndex;
  final int totalScenes;
  final VoidCallback? onCharacterTap;

  /// Benda yang disebut di adegan ini.
  final List<StoryProp> props;
  final VoidCallback? onPropTap;

  @override
  State<AnimatedStoryStage> createState() => _AnimatedStoryStageState();
}

class _AnimatedStoryStageState extends State<AnimatedStoryStage>
    with TickerProviderStateMixin {
  late final AnimationController _ambientCtrl;
  late final AnimationController _motionCtrl;
  late final AnimationController _tapCtrl;
  late final AnimationController _enterCtrl;
  ui.Image? _character;
  bool _characterFailed = false;
  bool _tapped = false;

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
      duration: const Duration(milliseconds: 900),
    );
    _enterCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
    _loadCharacter();
  }

  Future<void> _loadCharacter() async {
    final file = widget.imageFile;
    final image = kIsWeb || file.path.isEmpty
        ? null
        : await DrawingCutout.load(file);
    if (!mounted || file.path != widget.imageFile.path) {
      image?.dispose();
      return;
    }
    setState(() {
      _character?.dispose();
      _character = image;
      _characterFailed = image == null;
    });
    _enterCtrl.forward(from: 0);
  }

  @override
  void didUpdateWidget(covariant AnimatedStoryStage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.motionType != widget.motionType) {
      _motionCtrl
        ..duration = _durationForMotion(widget.motionType)
        ..repeat();
    }
    if (oldWidget.imageFile.path != widget.imageFile.path) {
      _loadCharacter();
    } else if (oldWidget.sceneIndex != widget.sceneIndex &&
        !_enterCtrl.isAnimating) {
      // Muncul lagi dengan membal di adegan baru.
      _enterCtrl.forward(from: 0.12);
    }
  }

  Duration _durationForMotion(StoryMotionType motion) {
    return switch (motion) {
      StoryMotionType.idleBounce => const Duration(milliseconds: 3200),
      StoryMotionType.walkHop => const Duration(milliseconds: 4200),
      StoryMotionType.driveSlide => const Duration(milliseconds: 4200),
      StoryMotionType.flyFloat => const Duration(milliseconds: 4600),
      StoryMotionType.swimWave => const Duration(milliseconds: 4600),
      StoryMotionType.celebrateSpin => const Duration(milliseconds: 2400),
    };
  }

  void _handleCharacterTap() {
    if (!_tapped) setState(() => _tapped = true);
    _tapCtrl.forward(from: 0);
    widget.onCharacterTap?.call();
  }

  @override
  void dispose() {
    _ambientCtrl.dispose();
    _motionCtrl.dispose();
    _tapCtrl.dispose();
    _enterCtrl.dispose();
    _character?.dispose();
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
            animation: Listenable.merge([
              _ambientCtrl,
              _motionCtrl,
              _tapCtrl,
              _enterCtrl,
            ]),
            builder: (context, _) {
              final palette = _StagePalette.fromTheme(widget.sceneTheme);
              final pose = CharacterPose.at(
                motion: widget.motionType,
                t: _motionCtrl.value,
                tapT: _tapCtrl.value,
                enterT: _enterCtrl.value,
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

                  // Layer 2: Benda dari teks adegan
                  StoryPropLayer(
                    key: ValueKey('props_${widget.sceneIndex}'),
                    props: widget.props,
                    sceneTheme: widget.sceneTheme,
                    idle: _ambientCtrl,
                    onTap: widget.onPropTap,
                  ),

                  // Layer 3: Karakter dari gambar anak beserta efek geraknya
                  if (_character != null || _characterFailed)
                    LayoutBuilder(
                      builder: (context, constraints) =>
                          _buildCharacter(constraints.biggest, pose),
                    ),

                  // Layer 4: Badge adegan & petunjuk interaksi
                  Positioned(
                    top: 10,
                    left: 10,
                    child: _StageBadge(
                      label:
                          'Adegan ${widget.sceneIndex + 1}/${widget.totalScenes}',
                    ),
                  ),
                  // Petunjuk hilang setelah dicoba supaya panggungnya lega.
                  if (!_tapped)
                    const Positioned(
                      top: 10,
                      right: 10,
                      child: IgnorePointer(
                        child: _StageBadge(label: 'Ketuk gambar ✨'),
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

  Widget _buildCharacter(Size stage, CharacterPose pose) {
    final image = _character;
    final box = image == null
        ? Size.square(stage.height * 0.42)
        : characterSize(
            stage,
            Size(image.width.toDouble(), image.height.toDouble()),
          );
    final area = Rect.fromCenter(
      center: pose.centerIn(stage, box),
      width: box.width,
      height: box.height,
    );
    return Stack(
      children: [
        Positioned.fill(
          // Lukisannya selebar panggung; ketukan harus sampai ke benda.
          child: IgnorePointer(
            child: CustomPaint(
              painter: StoryTrailPainter(
                motion: widget.motionType,
                progress: _motionCtrl.value,
                tapProgress: _tapCtrl.value,
                character: area,
              ),
              foregroundPainter: image == null
                  ? null
                  : StoryCharacterPainter(image: image, pose: pose),
            ),
          ),
        ),
        Positioned.fromRect(
          // Gambar kecil tetap mudah diketuk jari anak.
          rect: area.inflate(14),
          child: GestureDetector(
            key: const Key('story_character'),
            behavior: HitTestBehavior.opaque,
            onTap: _handleCharacterTap,
            child: image == null
                ? FittedBox(
                    child: Icon(
                      Icons.auto_awesome_rounded,
                      color: const Color(0xFF7C4DFF).withValues(alpha: 0.9),
                    ),
                  )
                : null,
          ),
        ),
      ],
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
