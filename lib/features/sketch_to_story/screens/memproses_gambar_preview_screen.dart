import 'package:flutter/material.dart';

import '../../../core/constants/asset_paths.dart';

/// Preview loading tanpa memilih file asli.
class MemprosesGambarPreviewScreen extends StatefulWidget {
  const MemprosesGambarPreviewScreen({super.key});

  @override
  State<MemprosesGambarPreviewScreen> createState() =>
      _MemprosesGambarPreviewScreenState();
}

class _MemprosesGambarPreviewScreenState
    extends State<MemprosesGambarPreviewScreen>
    with TickerProviderStateMixin {
  late final List<AnimationController> _controllers;

  @override
  void initState() {
    super.initState();
    _controllers = [
      for (final duration in const [
        Duration(milliseconds: 1600),
        Duration(milliseconds: 2100),
        Duration(milliseconds: 1300),
        Duration(milliseconds: 1900),
        Duration(milliseconds: 2400),
      ])
        AnimationController(vsync: this, duration: duration)
          ..repeat(reverse: true),
    ];
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F3FF),
      body: SafeArea(
        child: Column(
          children: [
            const _PreviewHeader(),
            Expanded(
              child: _Body(progress: 0.58, starControllers: _controllers),
            ),
          ],
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.progress, required this.starControllers});

  final double progress;
  final List<AnimationController> starControllers;

  @override
  Widget build(BuildContext context) {
    final info = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          'Tunggu sebentar...',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: Color(0xFF1A1A2E),
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          'SKETCHOO sedang menganalisis gambar\ndan menyiapkan cerita terbaik untukmu.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            color: Color(0xFF7A7A9A),
            height: 1.55,
          ),
        ),
        const SizedBox(height: 28),
        LinearProgressIndicator(
          value: progress,
          minHeight: 12,
          borderRadius: BorderRadius.circular(8),
          color: const Color(0xFF7C4DFF),
          backgroundColor: const Color(0xFFDDD5FF),
        ),
        const SizedBox(height: 10),
        Text(
          '${(progress * 100).round()}%',
          style: const TextStyle(color: Color(0xFF7A7A9A)),
        ),
        const SizedBox(height: 28),
        const Text(
          '⭐  Proses ini biasanya hanya memerlukan beberapa detik.',
          style: TextStyle(color: Color(0xFF7A7A9A)),
        ),
      ],
    );

    final elephant = Image.asset(
      AssetPaths.gajahKacaPembesar,
      width: 240,
      height: 240,
      fit: BoxFit.contain,
    );
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [elephant, const SizedBox(height: 24), info],
          ),
        ),
      ),
    );
  }
}

class _PreviewHeader extends StatelessWidget {
  const _PreviewHeader();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 58,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      alignment: Alignment.centerLeft,
      color: Colors.white,
      child: const Text(
        'Memproses Gambar',
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w800,
          color: Color(0xFF1A1A2E),
        ),
      ),
    );
  }
}
