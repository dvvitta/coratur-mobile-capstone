import 'package:flutter/material.dart';

import '../../../core/constants/asset_paths.dart';
import '../../../core/responsive/app_layout_mode.dart';
import '../../../core/services/tts_service.dart';
import '../controllers/cerita_controller.dart';
import '../models/cerita_model.dart';
import '../services/story_props.dart';
import '../services/story_sfx_service.dart';
import '../widgets/animated_story_stage.dart';

/// Halaman "Cerita dari Gambarmu".
///
/// Menampilkan:
/// - Back header
/// - Hero image (gambar yang diunggah user)
/// - Judul cerita
/// - Paragraf isi cerita
/// - Card Pesan Moral dengan gajah cerita
/// - Tombol "Mulai Sekarang" (TTS)
///
/// Flow: HasilSketchToStory → **CeritaScreen**
class CeritaScreen extends StatefulWidget {
  const CeritaScreen({super.key, required this.cerita});

  final CeritaModel cerita;

  @override
  State<CeritaScreen> createState() => _CeritaScreenState();
}

class _CeritaScreenState extends State<CeritaScreen> {
  late final CeritaController _controller;
  final _tts = TtsService.instance;
  final _sfx = StorySfxService();

  @override
  void initState() {
    super.initState();
    _controller = CeritaController(cerita: widget.cerita)
      ..onStartTts = _startTts
      ..onStopTts = _stopTts
      ..onPlaySfx = _playSfx;
    // Judulnya siap saat "Mulai Sekarang" ditekan.
    _tts.prefetch(widget.cerita.judul);
  }

  void _playSfx(StorySfxType sfx) {
    _sfx.play(sfx);
  }

  // ── TTS handlers ─────────────────────────────────────────────────────────

  Future<void> _startTts() async {
    final cerita = _controller.cerita;
    // Teks dan adegannya; judul dan pesan moral tidak mengganti adegan.
    final lines = <(String, int?)>[
      if (cerita.judul.isNotEmpty) (cerita.judul, null),
      for (final (i, scene) in cerita.scenes.indexed) (scene.teks, i),
      if (cerita.pesanMoral.isNotEmpty)
        ('Pesan moral: ${cerita.pesanMoral}', null),
    ];
    for (final (i, (text, scene)) in lines.indexed) {
      if (!mounted || !_controller.isPlaying) return;
      if (scene != null) _controller.selectScene(scene);
      final spoken = _tts.speak(text);
      if (i + 1 < lines.length) _tts.prefetch(lines[i + 1].$1);
      await spoken;
    }
    if (!mounted || !_controller.isPlaying) return;
    if (mounted) {
      _controller.onTtsCompleted();
    }
  }

  void _stopTts() {
    _tts.stop();
  }

  @override
  void dispose() {
    _tts.stop();
    _sfx.dispose();
    _controller
      ..onStartTts = null
      ..onStopTts = null
      ..onPlaySfx = null
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            ListenableBuilder(
              listenable: _controller,
              builder: (context, _) => _CeritaHeader(
                onBack: () => Navigator.of(context).pop(),
                isSfxMuted: _controller.isSfxMuted,
                onToggleSfx: _controller.toggleSfxMute,
              ),
            ),
            Expanded(
              child: ListenableBuilder(
                listenable: _controller,
                builder: (context, _) => _CeritaBody(controller: _controller),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// _CeritaHeader
// ─────────────────────────────────────────────────────────────────────────────

class _CeritaHeader extends StatelessWidget {
  const _CeritaHeader({
    required this.onBack,
    required this.isSfxMuted,
    required this.onToggleSfx,
  });

  final VoidCallback onBack;
  final bool isSfxMuted;
  final VoidCallback onToggleSfx;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 12, 16, 4),
      child: Row(
        children: [
          IconButton(
            onPressed: onBack,
            icon: const Icon(
              Icons.chevron_left_rounded,
              size: 28,
              color: Color(0xFF1A1A2E),
            ),
          ),
          const Expanded(
            child: Text(
              'Cerita dari gambarmu',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: Color(0xFF1A1A2E),
                fontFamily: 'Poppins',
              ),
            ),
          ),
          IconButton(
            key: const Key('cerita_sfx_toggle_button'),
            tooltip: isSfxMuted ? 'Nyalakan Efek Suara' : 'Matikan Efek Suara',
            onPressed: onToggleSfx,
            icon: Icon(
              isSfxMuted
                  ? Icons.music_off_rounded
                  : Icons.music_note_rounded,
              size: 24,
              color: isSfxMuted
                  ? const Color(0xFF9E9EB8)
                  : const Color(0xFF7C4DFF),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// _CeritaBody — scrollable content
// ─────────────────────────────────────────────────────────────────────────────

class _CeritaBody extends StatelessWidget {
  const _CeritaBody({required this.controller});

  final CeritaController controller;

  @override
  Widget build(BuildContext context) {
    final cerita = controller.cerita;
    final landscape = resolveAppLayoutMode(MediaQuery.sizeOf(context))
        .isLandscape;

    if (landscape) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(28, 12, 28, 28),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 5,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AnimatedStoryStage(
                      imageFile: cerita.imageFile,
                      sceneTheme: controller.activeScene.sceneTheme,
                      motionType: controller.activeScene.motionType,
                      isPlaying: controller.isPlaying,
                      sceneIndex: controller.activeSceneIndex,
                      totalScenes: cerita.scenes.length,
                      onCharacterTap: controller.tappedCharacter,
                      props: storyPropsIn(
                        controller.activeScene.teks,
                        mainCharacter: cerita.detectedObject,
                      ),
                      onPropTap: controller.tappedProp,
                    ),
                    const SizedBox(height: 16),
                    _PesanMoralCard(pesanMoral: cerita.pesanMoral),
                    const SizedBox(height: 20),
                    _TtsButton(controller: controller, inline: true),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 28),
            Expanded(
              flex: 6,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _JudulSection(judul: cerita.judul),
                    const SizedBox(height: 16),
                    _ParagrafSection(
                      paragraf: cerita.paragraf,
                      activeIndex: controller.activeSceneIndex,
                      onTapParagraf: controller.selectScene,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Stack(
      children: [
        // Scrollable content
        SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AnimatedStoryStage(
                imageFile: cerita.imageFile,
                sceneTheme: controller.activeScene.sceneTheme,
                motionType: controller.activeScene.motionType,
                isPlaying: controller.isPlaying,
                sceneIndex: controller.activeSceneIndex,
                totalScenes: cerita.scenes.length,
                onCharacterTap: controller.tappedCharacter,
                props: storyPropsIn(
                  controller.activeScene.teks,
                  mainCharacter: cerita.detectedObject,
                ),
                onPropTap: controller.tappedProp,
              ),
              const SizedBox(height: 24),
              _JudulSection(judul: cerita.judul),
              const SizedBox(height: 16),
              _ParagrafSection(
                paragraf: cerita.paragraf,
                activeIndex: controller.activeSceneIndex,
                onTapParagraf: controller.selectScene,
              ),
              const SizedBox(height: 24),
              _PesanMoralCard(pesanMoral: cerita.pesanMoral),
              const SizedBox(height: 8),
            ],
          ),
        ),
        // Tombol TTS fixed di bawah
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: _TtsButton(controller: controller),
        ),
      ],
    );
  }
}

class _JudulSection extends StatelessWidget {
  const _JudulSection({required this.judul});

  final String judul;

  @override
  Widget build(BuildContext context) {
    return Text(
      judul,
      style: const TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w800,
        color: Color(0xFF1A1A2E),
        fontFamily: 'Poppins',
        height: 1.3,
      ),
    );
  }
}

class _ParagrafSection extends StatelessWidget {
  const _ParagrafSection({
    required this.paragraf,
    required this.activeIndex,
    required this.onTapParagraf,
  });

  final List<String> paragraf;
  final int activeIndex;
  final ValueChanged<int> onTapParagraf;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: List.generate(paragraf.length, (index) {
        final isActive = index == activeIndex;
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: InkWell(
            onTap: () => onTapParagraf(index),
            borderRadius: BorderRadius.circular(14),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: isActive
                    ? const Color(0xFFF5F3FF)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isActive
                      ? const Color(0xFFD9CCFF)
                      : Colors.transparent,
                ),
              ),
              child: Text(
                paragraf[index],
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: isActive ? FontWeight.w500 : FontWeight.w400,
                  color: isActive
                      ? const Color(0xFF1A1A2E)
                      : const Color(0xFF3D3D5C),
                  height: 1.65,
                  fontFamily: 'Poppins',
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// _PesanMoralCard — card abu-abu muda dengan ikon bintang + gajah cerita
// ─────────────────────────────────────────────────────────────────────────────

class _PesanMoralCard extends StatelessWidget {
  const _PesanMoralCard({required this.pesanMoral});

  final String pesanMoral;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F3FF),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Teks sisi kiri
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Label "Pesan Moral" dengan ikon bintang
                Row(
                  children: [
                    const Text(
                      '☆',
                      style: TextStyle(fontSize: 14, color: Color(0xFFFFC107)),
                    ),
                    const SizedBox(width: 6),
                    const Text(
                      'Pesan Moral',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF7C4DFF),
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  pesanMoral,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    color: Color(0xFF7C4DFF),
                    height: 1.5,
                    fontFamily: 'Poppins',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          // Gajah cerita di kanan
          Image.asset(
            AssetPaths.gajahCerita,
            width: 80,
            height: 80,
            fit: BoxFit.contain,
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// _TtsButton — tombol "Mulai Sekarang" fixed di bawah
// ─────────────────────────────────────────────────────────────────────────────

class _TtsButton extends StatelessWidget {
  const _TtsButton({required this.controller, this.inline = false});

  final CeritaController controller;
  final bool inline;

  @override
  Widget build(BuildContext context) {
    final button = SizedBox(
      width: double.infinity,
      height: 56,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          gradient: controller.isPlaying
              ? const LinearGradient(
                  colors: [Color(0xFF9C6FFF), Color(0xFF7C4DFF)],
                )
              : const LinearGradient(
                  colors: [Color(0xFF7C4DFF), Color(0xFF9C70FF)],
                ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF7C4DFF).withValues(alpha: 0.38),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: controller.tappedMulaiSekarang,
            borderRadius: BorderRadius.circular(28),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  controller.isPlaying
                      ? Icons.stop_rounded
                      : Icons.volume_up_rounded,
                  color: Colors.white,
                  size: 22,
                ),
                const SizedBox(width: 10),
                Text(
                  controller.isPlaying ? 'Hentikan' : 'Mulai Sekarang',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    fontFamily: 'Poppins',
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (inline) return button;

    return Container(
      // Fade gradient di belakang tombol agar tidak terpotong abrupt
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white.withValues(alpha: 0.0),
            Colors.white.withValues(alpha: 0.95),
            Colors.white,
          ],
          stops: const [0.0, 0.35, 1.0],
        ),
      ),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      child: button,
    );
  }
}
