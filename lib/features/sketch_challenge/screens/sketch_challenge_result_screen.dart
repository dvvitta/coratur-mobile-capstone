import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/constants/asset_paths.dart';
import '../../../core/responsive/app_layout_mode.dart';
import '../../../core/services/sfx_service.dart';
import '../../../core/widgets/sfx_widgets.dart';
import '../../../core/widgets/success_celebration.dart';
import '../models/sketch_challenge_models.dart';
import '../services/sketch_canvas_exporter.dart';
import '../widgets/result_drawing_card.dart';

/// Layar hasil Sketch Challenge.
///
/// Proporsi mengikuti desain 412 x 891:
/// - kartu gambar 225 px, margin 20
/// - bintang menempel di tepi bawah kartu
/// - badge skor & tombol aksi selebar 292 / 322 px
class SketchChallengeResultScreen extends StatelessWidget {
  const SketchChallengeResultScreen({
    super.key,
    required this.prompt,
    required this.lines,
    required this.canvasSize,
    required this.scoreAdded,
    required this.starsEarned,
    required this.feedbackMessage,
    this.onNext,
    this.onRetry,
  });

  static const _designWidth = 412.0;

  final SketchChallengePrompt prompt;
  final List<DrawnLine> lines;
  final Size canvasSize;
  /// EXP baru; 0 bila bintangnya tidak lebih baik dari sebelumnya.
  final int scoreAdded;
  final int starsEarned;
  final String feedbackMessage;
  final VoidCallback? onNext;
  final VoidCallback? onRetry;

  bool get _hasStars => starsEarned > 0;

  String get _title {
    if (!_hasStars) return 'Belum Tepat';
    if (starsEarned == 1) return 'Semangat!';
    return 'Hebat!';
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: Color(0xFFEFE3FE),
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFE9DDFC),
        body: SfxOnAppear(
          sfx: Sfx.forStars(starsEarned),
          child: Stack(
          fit: StackFit.expand,
          children: [
            LayoutBuilder(
          builder: (context, constraints) {
            if (resolveAppLayoutMode(constraints.biggest).isLandscape) {
              return _buildLandscapeLayout(context, constraints);
            }

            final bottomInset = MediaQuery.paddingOf(context).bottom;
            final widthScale = (constraints.maxWidth / _designWidth).clamp(
              0.8,
              1.3,
            );
            final heightScale =
                (constraints.maxHeight - topInset - bottomInset) / 917.0;
            final scale = math.min(widthScale, heightScale).clamp(0.72, 1.3);
            double s(double value) => value * scale;

            final contentWidth = math.min(
              constraints.maxWidth,
              _designWidth * scale,
            );

            // Desain memakai 40 px dari atas layar. SafeArea sudah menambah
            // status bar, jadi sisanya kita hitung sendiri.
            final headerTop = math.max(0.0, s(40) - topInset);

            return Stack(
              children: [
                const Positioned.fill(child: _ResultBackdrop()),
                SafeArea(
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: SizedBox(
                      width: contentWidth,
                      child: SingleChildScrollView(
                        physics: const NeverScrollableScrollPhysics(),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            SizedBox(height: headerTop),
                            SizedBox(
                              height: s(290),
                              child: OverflowBox(
                                minWidth: constraints.maxWidth,
                                maxWidth: constraints.maxWidth,
                                alignment: Alignment.topCenter,
                                child: SizedBox(
                                  width: constraints.maxWidth,
                                  height: s(290),
                                  child: Stack(
                                    clipBehavior: Clip.none,
                                    children: [
                                      // Back button
                                      Positioned(
                                        top: s(4),
                                        left: s(30),
                                        child: _BackButton(scale: scale),
                                      ),

                                      // Maskot gajah
                                      Positioned(
                                        top: s(47),
                                        left: 0,
                                        right: 0,
                                        child: Center(
                                          child: Image.asset(
                                            AssetPaths.gajahResult,
                                            width: s(279),
                                            height: s(185),
                                            fit: BoxFit.fill,
                                          ),
                                        ),
                                      ),

                                      // Awan depan — menutupi badan bawah gajah
                                      Positioned(
                                        top: s(150),
                                        left: 0,
                                        right: 0,
                                        height: s(200),
                                        child: const CustomPaint(
                                          painter: _FrontCloudPainter(),
                                        ),
                                      ),

                                      // Judul
                                      Positioned(
                                        top: s(196),
                                        left: 0,
                                        right: 0,
                                        child: FittedBox(
                                          fit: BoxFit.scaleDown,
                                          child: Text(
                                            _title,
                                            maxLines: 1,
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              fontSize: s(60),
                                              fontWeight: FontWeight.w900,
                                              color: const Color(0xFF5324B6),
                                              letterSpacing: s(-1.2),
                                              height: 1.02,
                                            ),
                                          ),
                                        ),
                                      ),

                                      // Subjudul
                                      Positioned(
                                        top: s(258),
                                        left: s(24),
                                        right: s(24),
                                        child: FittedBox(
                                          fit: BoxFit.scaleDown,
                                          child: Text(
                                            feedbackMessage,
                                            maxLines: 1,
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              fontSize: s(21),
                                              fontWeight: FontWeight.w700,
                                              color: const Color(0xFF5324B6),
                                              height: 1.25,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            _DrawingWithStars(
                              lines: lines,
                              canvasSize: canvasSize,
                              starsEarned: starsEarned,
                              scale: scale,
                              cardHeight: s(220),
                            ),
                            SizedBox(height: s(43)),
                            Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: s(59.5),
                              ),
                              child: _hasStars
                                  ? _buildScoreBadge(s)
                                  : _buildNoScoreBadge(s),
                            ),
                            SizedBox(height: s(18)),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: s(45)),
                              child: Column(
                                children: [
                                  if (_hasStars) ...[
                                    _buildNextButton(context, s),
                                    SizedBox(height: s(17)),
                                  ],
                                  _buildRetryButton(context, s),
                                  if (lines.isNotEmpty) ...[
                                    SizedBox(height: s(12)),
                                    _buildCreateStoryButton(context, s),
                                  ],
                                ],
                              ),
                            ),
                            SizedBox(height: s(24)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
            // Makin banyak bintang, makin meriah.
            if (_hasStars) SuccessConfetti(pieces: 50 * starsEarned),
          ],
        ),
        ),
      ),
    );
  }

  Widget _buildLandscapeLayout(
    BuildContext context,
    BoxConstraints constraints,
  ) {
    final isPhoneLandscape =
        resolveAppLayoutMode(constraints.biggest) ==
        AppLayoutMode.phoneLandscape;
    final scale = (constraints.maxHeight / 820.0).clamp(
      isPhoneLandscape ? 0.55 : 0.8,
      1.05,
    );
    double s(double value) => value * scale;

    return Stack(
      children: [
        const Positioned.fill(child: _ResultBackdrop(landscape: true)),
        SafeArea(
          child: Stack(
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1120),
                  child: Padding(
                    padding: isPhoneLandscape
                        ? const EdgeInsets.fromLTRB(24, 12, 24, 12)
                        : const EdgeInsets.fromLTRB(32, 24, 32, 24),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          flex: 5,
                          child: SingleChildScrollView(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SizedBox(
                                  height: s(280),
                                  child: Stack(
                                    clipBehavior: Clip.none,
                                    children: [
                                      Positioned(
                                        top: 0,
                                        left: 0,
                                        right: 0,
                                        height: s(250),
                                        child: Center(
                                          child: Container(
                                            width: s(310),
                                            height: s(235),
                                            decoration: BoxDecoration(
                                              gradient: RadialGradient(
                                                colors: [
                                                  Colors.white.withValues(
                                                    alpha: 0.8,
                                                  ),
                                                  Colors.white.withValues(
                                                    alpha: 0,
                                                  ),
                                                ],
                                                stops: const [0.35, 1.0],
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      Positioned(
                                        top: s(4),
                                        left: 0,
                                        right: 0,
                                        child: Center(
                                          child: Image.asset(
                                            AssetPaths.gajahResult,
                                            width: s(300),
                                            height: s(198),
                                            fit: BoxFit.fill,
                                          ),
                                        ),
                                      ),
                                      Positioned(
                                        top: s(112),
                                        left: 0,
                                        right: 0,
                                        height: s(168),
                                        child: const CustomPaint(
                                          painter: _FrontCloudPainter(),
                                        ),
                                      ),
                                      Positioned(
                                        top: s(156),
                                        left: 0,
                                        right: 0,
                                        child: FittedBox(
                                          fit: BoxFit.scaleDown,
                                          child: Text(
                                            _title,
                                            maxLines: 1,
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              fontSize: s(56),
                                              fontWeight: FontWeight.w900,
                                              color: const Color(0xFF5324B6),
                                              letterSpacing: s(-1.1),
                                              height: 1.02,
                                            ),
                                          ),
                                        ),
                                      ),
                                      Positioned(
                                        top: s(216),
                                        left: s(16),
                                        right: s(16),
                                        child: Text(
                                          feedbackMessage,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontSize: s(19),
                                            fontWeight: FontWeight.w700,
                                            color: const Color(0xFF5324B6),
                                            height: 1.25,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(height: s(18)),
                                ConstrainedBox(
                                  constraints: BoxConstraints(maxWidth: s(330)),
                                  child: _hasStars
                                      ? _buildScoreBadge(s)
                                      : _buildNoScoreBadge(s),
                                ),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(width: s(28)),
                        Expanded(
                          flex: 5,
                          child: SingleChildScrollView(
                            child: Center(
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 460,
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    _DrawingWithStars(
                                      lines: lines,
                                      canvasSize: canvasSize,
                                      starsEarned: starsEarned,
                                      scale: scale,
                                      cardHeight: s(240),
                                    ),
                                    SizedBox(height: s(74)),
                                    Padding(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: s(28),
                                      ),
                                      child: Column(
                                        children: [
                                          if (_hasStars) ...[
                                            _buildNextButton(context, s),
                                            SizedBox(height: s(14)),
                                          ],
                                          _buildRetryButton(context, s),
                                          if (lines.isNotEmpty) ...[
                                            SizedBox(height: s(12)),
                                            _buildCreateStoryButton(context, s),
                                          ],
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(top: 16, left: 28, child: _BackButton(scale: scale)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildScoreBadge(double Function(double) s) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: s(13), horizontal: s(16)),
      decoration: BoxDecoration(
        color: const Color(0xFFFCE3B3),
        borderRadius: BorderRadius.circular(s(28)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFE2A500).withValues(alpha: 0.16),
            blurRadius: s(16),
            offset: Offset(0, s(5)),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Kamu mendapatkan',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: s(22),
              fontWeight: FontWeight.w800,
              color: const Color(0xFF5324B6),
              height: 1.18,
            ),
          ),
          Text(
            '$starsEarned bintang!',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: s(30),
              fontWeight: FontWeight.w900,
              color: const Color(0xFF5324B6),
              height: 1.12,
            ),
          ),
          Text(
            scoreAdded > 0
                ? '+$scoreAdded EXP'
                : 'EXP level ini sudah kamu dapat',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: s(17),
              fontWeight: FontWeight.w700,
              color: const Color(0xFF7C4DFF),
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoScoreBadge(double Function(double) s) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: s(16), horizontal: s(16)),
      decoration: BoxDecoration(
        color: const Color(0xFFF0EBFA),
        borderRadius: BorderRadius.circular(s(28)),
        border: Border.all(color: const Color(0xFFD8CCF2), width: s(1.5)),
      ),
      child: Text(
        'Belum dapat skor',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: s(18),
          fontWeight: FontWeight.w800,
          color: const Color(0xFF7B6AAD),
        ),
      ),
    );
  }

  Future<void> _handleCreateStory(BuildContext context) async {
    final pngFile = await SketchCanvasExporter.exportToPngFile(
      lines: lines,
      canvasSize: canvasSize,
    );
    if (!context.mounted || pngFile == null) return;
    Navigator.of(context)
        .pushNamed(AppRoutes.memprosesGambar, arguments: pngFile);
  }

  Widget _buildCreateStoryButton(
    BuildContext context,
    double Function(double) s,
  ) {
    return SizedBox(
      width: double.infinity,
      height: s(48),
      child: TextButton.icon(
        key: const Key('result_create_story_button'),
        onPressed: () => _handleCreateStory(context),
        style: TextButton.styleFrom(
          backgroundColor: Colors.white.withValues(alpha: 0.78),
          foregroundColor: const Color(0xFF5324B6),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(s(24)),
            side: BorderSide(color: const Color(0xFFD8CCF2), width: s(1.5)),
          ),
        ),
        icon: Icon(Icons.auto_stories_rounded, size: s(20)),
        label: Text(
          'Jadikan Cerita ✨',
          style: TextStyle(fontSize: s(15), fontWeight: FontWeight.w800),
        ),
      ),
    );
  }

  Widget _buildNextButton(BuildContext context, double Function(double) s) {
    return SizedBox(
      width: double.infinity,
      height: s(60),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(s(30)),
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF926AFF), Color(0xFF6F49EF)],
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF6F49EF).withValues(alpha: 0.28),
              blurRadius: s(12),
              offset: Offset(0, s(4)),
            ),
          ],
        ),
        child: ElevatedButton(
          key: const Key('result_next_button'),
          onPressed: onNext ?? () => Navigator.of(context).pop(),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            foregroundColor: Colors.white,
            padding: EdgeInsets.zero,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(s(30)),
            ),
          ),
          child: SizedBox(
            width: double.infinity,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Text(
                  'Gambar Berikutnya',
                  style: TextStyle(
                    fontSize: s(18),
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                Positioned(
                  right: s(20),
                  top: 0,
                  bottom: 0,
                  child: Icon(
                    Icons.arrow_forward,
                    size: s(24),
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRetryButton(BuildContext context, double Function(double) s) {
    final onPressed = onRetry ?? () => Navigator.of(context).pop();

    if (_hasStars) {
      return SizedBox(
        width: double.infinity,
        height: s(60),
        child: OutlinedButton(
          key: const Key('result_retry_button'),
          onPressed: onPressed,
          style: OutlinedButton.styleFrom(
            side: BorderSide(color: const Color(0xFF8D62EF), width: s(2.2)),
            backgroundColor: const Color(0xFFF5F1FB),
            foregroundColor: const Color(0xFF5324B6),
            padding: EdgeInsets.zero,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(s(30)),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.sync_rounded,
                size: s(24),
                color: const Color(0xFF5324B6),
              ),
              SizedBox(width: s(9)),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'Ulangi Gambar Ini',
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: s(19.5),
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF5324B6),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return SizedBox(
      width: double.infinity,
      height: s(56),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(s(30)),
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF926AFF), Color(0xFF6F49EF)],
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF6F49EF).withValues(alpha: 0.28),
              blurRadius: s(12),
              offset: Offset(0, s(4)),
            ),
          ],
        ),
        child: ElevatedButton(
          key: const Key('result_retry_button'),
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            foregroundColor: Colors.white,
            padding: EdgeInsets.zero,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(s(30)),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.refresh_rounded, size: s(21), color: Colors.white),
              SizedBox(width: s(8)),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'Coba Lagi',
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: s(18),
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Back button
// ─────────────────────────────────────────────────────────────────────────────

class _BackButton extends StatelessWidget {
  const _BackButton({required this.scale});

  final double scale;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.of(context).pop(),
      child: Container(
        width: 52 * scale,
        height: 52 * scale,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF7C5CF6).withValues(alpha: 0.18),
              blurRadius: 12 * scale,
              offset: Offset(0, 3 * scale),
            ),
          ],
        ),
        child: Icon(
          Icons.arrow_back_rounded,
          size: 30 * scale,
          color: const Color(0xFF5324B6),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Drawing card + stars
// ─────────────────────────────────────────────────────────────────────────────

class _DrawingWithStars extends StatelessWidget {
  const _DrawingWithStars({
    required this.lines,
    required this.canvasSize,
    required this.starsEarned,
    required this.scale,
    required this.cardHeight,
  });

  final List<DrawnLine> lines;
  final Size canvasSize;
  final int starsEarned;
  final double scale;
  final double cardHeight;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    final radius = 26 * s;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20 * s),
      child: SizedBox(
        height: cardHeight,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // Kartu hasil gambar
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFF4EEFF),
                  borderRadius: BorderRadius.circular(radius),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF5B3DC8).withValues(alpha: 0.18),
                      blurRadius: 16 * s,
                      offset: Offset(0, 6 * s),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(radius),
                  child: ResultDrawingCard(
                    lines: lines,
                    canvasSize: canvasSize,
                    height: cardHeight,
                  ),
                ),
              ),
            ),

            // Glow lembut di belakang bintang
            Positioned(
              left: -10 * s,
              right: -10 * s,
              bottom: -58 * s,
              height: 120 * s,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      colors: [
                        Colors.white.withValues(alpha: 0.75),
                        Colors.white.withValues(alpha: 0),
                      ],
                      stops: const [0.35, 1.0],
                    ),
                  ),
                ),
              ),
            ),

            // Tiga bintang
            Positioned(
              left: 0,
              right: 0,
              bottom: -61 * s,
              child: Center(
                child: _AnimatedStarBand(starsEarned: starsEarned, scale: s),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Bintang dengan animasi pop
// ─────────────────────────────────────────────────────────────────────────────

/// Tiga bintang hasil dengan animasi "pop" berurutan (tengah → kiri → kanan).
/// Posisi dan ukuran bintang tidak berubah, hanya kemunculannya dianimasikan.
/// Bintang ke-1 muncul di tengah, bintang ke-2 di kiri, bintang ke-3 melengkapi
/// semuanya.
class _AnimatedStarBand extends StatefulWidget {
  const _AnimatedStarBand({required this.starsEarned, required this.scale});

  final int starsEarned;
  final double scale;

  @override
  State<_AnimatedStarBand> createState() => _AnimatedStarBandState();
}

class _AnimatedStarBandState extends State<_AnimatedStarBand>
    with SingleTickerProviderStateMixin {
  // Kotak gambar 80/92 px dengan padding transparan ±30%.
  static const _bandWidth = 280.0;
  static const _bandHeight = 96.0;

  static const _stagger = 0.16;
  static const _popSpan = 0.46;
  static const _fadeSpan = 0.18;

  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1300),
    )..forward();
  }

  @override
  void didUpdateWidget(covariant _AnimatedStarBand oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.starsEarned != widget.starsEarned) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  double _progress(int index, double span) {
    final start = index * _stagger;
    final end = (start + span).clamp(0.0, 1.0);
    return ((_controller.value - start) / (end - start)).clamp(0.0, 1.0);
  }

  Widget _star({
    required int index,
    required double size,
    required bool earned,
  }) {
    final image = Image.asset(
      AssetPaths.star,
      width: size,
      height: size,
      fit: BoxFit.contain,
    );

    // Bintang yang belum didapat tetap redup dan diam sebagai placeholder.
    if (!earned) {
      return Opacity(opacity: 0.22, child: image);
    }

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = _progress(index, _popSpan);
        final pop = Curves.easeOutBack.transform(t);
        final fade = Curves.easeOut.transform(_progress(index, _fadeSpan));
        return Opacity(
          opacity: fade,
          child: Transform.translate(
            offset: Offset(0, (1 - t) * size * 0.06),
            child: Transform.rotate(
              angle: (1 - t) * -0.18,
              child: Transform.scale(scale: pop.clamp(0.0, 1.25), child: child),
            ),
          ),
        );
      },
      child: image,
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.scale;
    return SizedBox(
      width: _bandWidth * s,
      height: _bandHeight * s,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Bintang tengah muncul pertama (bintang ke-1).
          Positioned(
            left: 87 * s,
            top: -6.6 * s,
            child: _star(
              index: 0,
              size: 105 * s,
              earned: widget.starsEarned >= 1,
            ),
          ),
          // Bintang kiri muncul kedua (bintang ke-2).
          Positioned(
            left: 5.5 * s,
            top: 0,
            child: _star(
              index: 1,
              size: 87 * s,
              earned: widget.starsEarned >= 2,
            ),
          ),
          // Bintang kanan melengkapi saat dapat 3 bintang.
          Positioned(
            left: 186.5 * s,
            top: 0,
            child: _star(
              index: 2,
              size: 87 * s,
              earned: widget.starsEarned >= 3,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Background — gradient + awan
// ─────────────────────────────────────────────────────────────────────────────

class _ResultBackdrop extends StatelessWidget {
  const _ResultBackdrop({this.landscape = false});

  final bool landscape;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFDCC7FD), Color(0xFFE7DAFC), Color(0xFFEFE3FE)],
              stops: [0.0, 0.5, 1.0],
            ),
          ),
        ),

        if (!landscape) ...[
          // Glow putih berbentuk elips di belakang maskot.
          Positioned(
            top: 0,
            left: 56,
            width: 300,
            height: 300,
            child: IgnorePointer(
              child: Transform.scale(
                scaleY: 0.73,
                alignment: Alignment.center,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: Alignment.center,
                      radius: 0.5,
                      colors: [
                        Colors.white.withValues(alpha: 0.8),
                        Colors.white.withValues(alpha: 0.8),
                        Colors.white.withValues(alpha: 0),
                      ],
                      stops: const [0.0, 0.35, 1.0],
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Sorotan tambahan di sisi kanan maskot.
          Positioned(
            top: 60,
            left: 225,
            width: 180,
            height: 180,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment.center,
                    radius: 0.5,
                    colors: [
                      Colors.white.withValues(alpha: 0.35),
                      Colors.white.withValues(alpha: 0.35),
                      Colors.white.withValues(alpha: 0),
                    ],
                    stops: const [0.0, 0.35, 1.0],
                  ),
                ),
              ),
            ),
          ),
        ],

        const CustomPaint(painter: _BottomCloudPainter()),
      ],
    );
  }
}

/// Awan depan yang menutupi badan bawah maskot dan menjadi alas judul.
class _FrontCloudPainter extends CustomPainter {
  const _FrontCloudPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final bounds = Offset.zero & size;

    // Gumpalan lingkaran empuk (sama halusnya dengan awan bawah).
    // Tinggi tiap gumpalan dibuat berdekatan supaya cekungan antar
    // gumpalan tetap landai, bukan menyudut.
    const puffs = <List<double>>[
      [0.00, 0.26, 0.145],
      [0.13, 0.20, 0.155],
      [0.27, 0.22, 0.150],
      [0.41, 0.16, 0.160],
      [0.56, 0.14, 0.165],
      [0.70, 0.17, 0.160],
      [0.84, 0.21, 0.150],
      [0.97, 0.25, 0.145],
    ];

    Path buildPath({double dy = 0}) {
      var path = Path()..addRect(Rect.fromLTRB(0, h * 0.40 + dy, w, h + 2));
      for (final p in puffs) {
        final r = w * p[2];
        final puff = Path()
          ..addOval(
            Rect.fromCircle(
              center: Offset(w * p[0], h * p[1] + r + dy),
              radius: r,
            ),
          );
        path = Path.combine(PathOperation.union, path, puff);
      }
      return path;
    }

    // Semua digambar di dalam satu layer agar gumpalan yang melewati tepi
    // kotak ikut terpotong rapi dan bisa diberi fade horizontal.
    canvas.saveLayer(bounds, Paint());

    // Bayangan lavender lembut di tepi atas awan.
    canvas.drawPath(
      buildPath(dy: -4),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFF7C5CF6).withValues(alpha: 0.13),
            const Color(0xFF7C5CF6).withValues(alpha: 0.0),
          ],
          stops: const [0.0, 0.65],
        ).createShader(bounds)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );

    // Isi awan pink-putih yang melebur ke latar di bagian bawah.
    canvas.drawPath(
      buildPath(),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFF9F2FF),
            Color(0xFFF7E7FD),
            Color(0xFFF1E4FE),
            Color(0x00F1E4FE),
          ],
          stops: [0.0, 0.18, 0.55, 0.85],
        ).createShader(bounds),
    );

    // Fade kiri-kanan tipis supaya ujung awan tidak berhenti dengan garis
    // lurus, tanpa menghilangkan bentuk gumpalannya.
    canvas.drawRect(
      bounds,
      Paint()
        ..blendMode = BlendMode.dstIn
        ..shader = const LinearGradient(
          colors: [
            Colors.transparent,
            Colors.white,
            Colors.white,
            Colors.transparent,
          ],
          stops: [0.0, 0.12, 0.88, 1.0],
        ).createShader(bounds),
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(_FrontCloudPainter old) => false;
}

/// Awan empuk di bagian bawah layar.
class _BottomCloudPainter extends CustomPainter {
  const _BottomCloudPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final radiusBase = math.min(w, 600.0);

    void drawLayer({
      required List<List<double>> bubbles,
      required Color color,
      double baseTop = 1.0,
      double shift = 0,
    }) {
      final path = Path();
      if (baseTop < 1.0) {
        path.addRect(Rect.fromLTRB(0, h * baseTop, w, h));
      }
      for (final b in bubbles) {
        path.addOval(
          Rect.fromCircle(
            center: Offset(w * b[0], h * b[1] + shift),
            radius: radiusBase * b[2],
          ),
        );
      }
      canvas.drawPath(path, Paint()..color = color);
    }

    // Dua gumpalan awan di kiri dan kanan, dengan cekungan di tengah.
    const bubbles = <List<double>>[
      [0.00, 0.955, 0.130],
      [0.14, 0.980, 0.150],
      [0.30, 1.000, 0.140],
      [0.70, 1.000, 0.140],
      [0.86, 0.980, 0.150],
      [1.00, 0.955, 0.130],
    ];

    // Bayangan lavender lembut di balik awan.
    drawLayer(
      bubbles: bubbles,
      color: const Color(0xFFA578F5).withValues(alpha: 0.20),
      shift: 8,
    );

    // Awan putih dengan celah di tengah bawah.
    drawLayer(bubbles: bubbles, color: Colors.white.withValues(alpha: 0.65));
  }

  @override
  bool shouldRepaint(_BottomCloudPainter old) => false;
}
