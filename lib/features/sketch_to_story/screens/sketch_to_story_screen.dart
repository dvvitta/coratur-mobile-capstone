import 'package:flutter/material.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/responsive/app_layout_mode.dart';
import '../controllers/sketch_to_story_controller.dart';
import '../widgets/sketch_to_story_header.dart';
import '../widgets/sketch_to_story_hero.dart';
import '../widgets/sketch_to_story_option_card.dart';
import '../widgets/sketch_to_story_start_button.dart';

/// Halaman Sketch to Story.
class SketchToStoryScreen extends StatefulWidget {
  const SketchToStoryScreen({super.key});

  @override
  State<SketchToStoryScreen> createState() => _SketchToStoryScreenState();
}

class _SketchToStoryScreenState extends State<SketchToStoryScreen> {
  late final SketchToStoryController _controller;

  @override
  void initState() {
    super.initState();
    _controller = SketchToStoryController()..addListener(_handleNavEvent);
  }

  @override
  void dispose() {
    _controller.removeListener(_handleNavEvent);
    _controller.dispose();
    super.dispose();
  }

  void _handleNavEvent() {
    final event = _controller.navEvent;
    if (event == SketchToStoryNavEvent.none) return;
    _controller.consumeNavEvent();
    switch (event) {
      case SketchToStoryNavEvent.goToCanvas:
        Navigator.of(context).pushNamed(AppRoutes.canvasSketchToStory);
      case SketchToStoryNavEvent.goToUpload:
        Navigator.of(context).pushNamed(AppRoutes.uploadGambar);
      case SketchToStoryNavEvent.start || SketchToStoryNavEvent.none:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isPhoneLandscape =
        resolveAppLayoutMode(MediaQuery.sizeOf(context)) ==
        AppLayoutMode.phoneLandscape;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            SketchToStoryHeader(
              compact: isPhoneLandscape,
              onBack: () => Navigator.of(context).pop(),
            ),
            Expanded(
              child: ListenableBuilder(
                listenable: _controller,
                builder: (context, _) => _Body(controller: _controller),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.controller});
  final SketchToStoryController controller;

  @override
  Widget build(BuildContext context) {
    final mode = resolveAppLayoutMode(MediaQuery.sizeOf(context));

    if (mode == AppLayoutMode.phoneLandscape) {
      return _PhoneLandscapeBody(controller: controller);
    }

    final landscape = mode.isLandscape;
    final horizontalPadding = landscape ? 28.0 : 20.0;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(horizontalPadding, 0, horizontalPadding, 28),
      child: landscape
          ? _LandscapeBody(controller: controller)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 8),
                const SketchToStoryHero(),
                const SizedBox(height: 20),
                const _Heading(),
                const SizedBox(height: 24),
                _OptionRow(controller: controller),
                const SizedBox(height: 32),
                SketchToStoryStartButton(
                  onTap: controller.canStart ? controller.onStartPressed : null,
                ),
              ],
            ),
    );
  }
}

class _LandscapeBody extends StatelessWidget {
  const _LandscapeBody({required this.controller});
  final SketchToStoryController controller;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SketchToStoryHero(height: 210),
            const SizedBox(height: 8),
            const _Heading(),
            const SizedBox(height: 22),
            // Ilustrasi tetap di atas; kartu pilihan berjajar horizontal di bawah.
            _OptionRow(controller: controller),
            const SizedBox(height: 22),
            SketchToStoryStartButton(
              onTap: controller.canStart ? controller.onStartPressed : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _OptionRow extends StatelessWidget {
  const _OptionRow({required this.controller, this.compact = false});
  final SketchToStoryController controller;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (int i = 0; i < controller.options.length; i++) ...[
          if (i > 0) const SizedBox(width: 14),
          Expanded(
            child: SketchToStoryOptionCard(
              option: controller.options[i],
              isSelected: controller.isSelected(controller.options[i].id),
              compact: compact,
              onTap: () => controller.selectOption(controller.options[i].id),
            ),
          ),
        ],
      ],
    );
  }
}

class _PhoneLandscapeBody extends StatelessWidget {
  const _PhoneLandscapeBody({required this.controller});
  final SketchToStoryController controller;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final heroHeight = (constraints.maxHeight - 24).clamp(150.0, 220.0);

        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Ilustrasi di kiri supaya tidak memakan tinggi layar.
              Expanded(
                flex: 4,
                child: SketchToStoryHero(height: heroHeight.toDouble()),
              ),
              const SizedBox(width: 16),
              Expanded(
                flex: 6,
                child: SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const _Heading(fontSize: 18.5, singleLine: true),
                      const SizedBox(height: 10),
                      _OptionRow(controller: controller, compact: true),
                      const SizedBox(height: 10),
                      SketchToStoryStartButton(
                        compact: true,
                        onTap: controller.canStart
                            ? controller.onStartPressed
                            : null,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading({this.fontSize = 28, this.singleLine = false});
  final double fontSize;
  final bool singleLine;

  @override
  Widget build(BuildContext context) {
    return Text(
      singleLine
          ? 'Ubah Gambar jadi Cerita Seru!'
          : 'Ubah Gambar jadi\nCerita Seru!',
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: fontSize,
        fontWeight: FontWeight.w900,
        color: const Color(0xFF1A1A2E),
        height: 1.25,
      ),
    );
  }
}
