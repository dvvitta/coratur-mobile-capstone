import 'package:flutter/material.dart';

import '../../../core/constants/asset_paths.dart';
import '../../profile/models/progress_summary.dart';
import '../models/level_item_model.dart';
import '../widgets/level_action_card.dart';
import '../widgets/level_exp_node.dart';
import '../widgets/level_header.dart';
import '../widgets/level_node_widget.dart';
import '../widgets/level_path_dots_painter.dart';
import '../widgets/level_world_banner.dart';

/// Peta level Sketch Challenge untuk HP yang diputar ke landscape.
///
/// Tinggi layar HP landscape terbatas, jadi node memakai skala lebih kecil,
/// jalur dimampatkan, dan jarak vertikal antar-node dirapatkan agar seluruh
/// peta tetap terlihat tanpa terpotong.
class LevelPhoneLandscapeLayout extends StatelessWidget {
  const LevelPhoneLandscapeLayout({
    super.key,
    required this.levels,
    required this.selectedLevel,
    required this.totalStars,
    required this.completedCount,
    required this.onBack,
    required this.onStart,
    required this.onLevelTap,
    this.summary,
  });

  final List<LevelItem> levels;
  final LevelItem selectedLevel;
  final int totalStars;
  final int completedCount;
  final VoidCallback onBack;
  final VoidCallback onStart;
  final ValueChanged<LevelItem> onLevelTap;

  /// EXP dan level anak; null selama belum dimuat.
  final ProgressSummary? summary;

  static const _nodeScale = 1.0;
  static const _expXRatio = 0.93;
  static const _expYRatio = 0.34;

  static const _nodeXStart = 0.07;
  static const _nodeXEnd = 0.78;
  static const _nodeY = [0.72, 0.36, 0.66, 0.32, 0.62, 0.38, 0.70];

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const _LandscapeBackdrop(),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Column(
              children: [
                LevelHeader(totalStars: totalStars, onBack: onBack),
                const SizedBox(height: 8),
                Expanded(child: _buildMap()),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      flex: 4,
                      child: LevelWorldBanner(
                        completedCount: completedCount,
                        totalLevels: levels.length,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 5,
                      child: LevelActionCard(
                        level: selectedLevel,
                        onStart: onStart,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMap() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final h = constraints.maxHeight;
        final step = levels.length > 1
            ? (_nodeXEnd - _nodeXStart) / (levels.length - 1)
            : 0.0;

        final nodeCenters = <Offset>[];
        final nodes = <Widget>[];

        for (var i = 0; i < levels.length; i++) {
          final x = _nodeXStart + step * i;
          final y = _nodeY[i % _nodeY.length];
          final level = levels[i];
          nodeCenters.add(Offset(x * w, y * h));
          nodes.add(
            LevelNodeWidget(
              level: level.copyWith(xRatio: x, yRatio: y),
              isSelected: selectedLevel.levelNumber == level.levelNumber,
              screenWidth: w,
              contentHeight: h,
              onTap: () => onLevelTap(level),
              scale: _nodeScale,
            ),
          );
        }

        nodeCenters.add(Offset(_expXRatio * w, _expYRatio * h));

        return Stack(
          fit: StackFit.expand,
          children: [
            CustomPaint(
              size: Size(w, h),
              painter: LevelPathDotsPainter(
                nodeCenters: nodeCenters,
                scale: _nodeScale,
              ),
            ),
            ...nodes,
            LevelExpNode(
              xRatio: _expXRatio,
              yRatio: _expYRatio,
              screenWidth: w,
              contentHeight: h,
              summary: summary,
              scale: _nodeScale,
            ),
          ],
        );
      },
    );
  }
}

/// Background landscape yang sama dengan layout tablet: langit gradasi,
/// gambar asli menempel di bawah dan melebur ke gradasi di tepi atas.
class _LandscapeBackdrop extends StatelessWidget {
  const _LandscapeBackdrop();

  static const _aspectRatio = 1672 / 941;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                Color(0xFFABC4FC),
                Color(0xFFACC5FD),
                Color(0xFFBBCEF9),
                Color(0xFFADC6FC),
                Color(0xFFEFEBFC),
              ],
              stops: [0.0, 0.25, 0.5, 0.75, 1.0],
            ),
          ),
        ),
        LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final height = width / _aspectRatio;
            final fadeStop = (100 / height).clamp(0.0, 1.0);
            return Align(
              alignment: Alignment.bottomCenter,
              child: SizedBox(
                width: width,
                height: height,
                child: ShaderMask(
                  blendMode: BlendMode.dstIn,
                  shaderCallback: (rect) => LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: const [Colors.transparent, Colors.white],
                    stops: [0.0, fadeStop],
                  ).createShader(rect),
                  child: Image.asset(
                    AssetPaths.sketchLevelLandscapeBackground,
                    fit: BoxFit.fill,
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
