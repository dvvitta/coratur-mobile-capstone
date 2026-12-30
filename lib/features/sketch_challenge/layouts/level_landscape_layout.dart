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

/// Peta level Sketch Challenge untuk tablet/layar lebar (>= 960).
///
/// Jalur level disusun horizontal mengikuti langit pada background landscape,
/// sementara header, banner dunia, dan kartu aksi tetap terlihat tanpa scroll.
class LevelLandscapeLayout extends StatelessWidget {
  const LevelLandscapeLayout({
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

  static const _nodeScale = 1.35;
  static const _expXRatio = 0.90;
  static const _expYRatio = 0.36;

  /// Node level bergerak dari kiri ke kanan dengan naik-turun lembut.
  static const _nodeXStart = 0.09;
  static const _nodeXEnd = 0.74;
  static const _nodeY = [0.78, 0.40, 0.70, 0.36, 0.66, 0.44, 0.72];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        // Di smartboard/layar sangat lebar, seluruh isi ikut diperbesar agar
        // node dan teks tidak terlihat kecil. Tablet 960-1200 tetap fluid.
        final scale = (width / 1200).clamp(1.0, 1.8);

        return Stack(
          fit: StackFit.expand,
          children: [
            const _LandscapeBackdrop(),
            if (scale == 1.0)
              _buildContent(context)
            else
              Center(
                child: Transform.scale(
                  scale: scale,
                  child: SizedBox(
                    width: width / scale,
                    height: constraints.maxHeight / scale,
                    child: _buildContent(context),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildContent(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 10, 24, 18),
        child: Column(
          children: [
            LevelHeader(totalStars: totalStars, onBack: onBack),
            const SizedBox(height: 12),
            Expanded(child: _buildMap()),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  flex: 4,
                  child: LevelWorldBanner(
                    completedCount: completedCount,
                    totalLevels: levels.length,
                  ),
                ),
                const SizedBox(width: 16),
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

/// Background landscape: langit dibuat sebagai gradasi horizontal yang
/// meniru warna tepi atas gambar, lalu gambar asli dipasang selebar layar dan
/// menempel ke bawah. Tepi atas gambar dilebur ke gradasi tersebut supaya
/// tidak ada garis sambungan pada rasio layar yang lebih pendek dari gambar.
class _LandscapeBackdrop extends StatelessWidget {
  const _LandscapeBackdrop();

  /// Rasio asli `sketch_level_landscape.jpg` (1672 x 941).
  static const _aspectRatio = 1672 / 941;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Warna diambil dari baris paling atas gambar (kiri -> kanan).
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
            // Lebar fade tetap ~100px agar transisi terasa sama di semua layar.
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
