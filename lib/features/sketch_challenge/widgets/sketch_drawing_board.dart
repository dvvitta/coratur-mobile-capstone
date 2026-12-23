import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/asset_paths.dart';
import '../models/sketch_challenge_models.dart';
import '../models/sketch_guide_layout.dart';
import 'instagram_brush_controls.dart';
import 'sketch_canvas_painter.dart';

class SketchDrawingBoard extends StatelessWidget {
  const SketchDrawingBoard({
    super.key,
    required this.title,
    this.guideAssetPath,
    this.guideViewport = SketchGuideLayout.fullViewport,
    required this.lines,
    required this.onPointerDown,
    required this.onPointerMove,
    required this.onPointerUp,
    required this.onPointerCancel,
    required this.onUndo,
    required this.onClear,
    this.onClearAll,
    this.isEraserActive = false,
    this.onSizeChanged,
    this.brushSize = 5.0,
    this.minBrushSize = 2.5,
    this.maxBrushSize = 26.0,
    this.selectedColor = const Color(0xFF1F2937),
    this.onBrushSizeChanged,
  });

  final String title;
  final String? guideAssetPath;
  final Rect guideViewport;
  final List<DrawnLine> lines;
  final ValueChanged<PointerDownEvent> onPointerDown;
  final ValueChanged<PointerMoveEvent> onPointerMove;
  final ValueChanged<PointerUpEvent> onPointerUp;
  final ValueChanged<PointerCancelEvent> onPointerCancel;
  final VoidCallback onUndo;
  final VoidCallback onClear;
  final VoidCallback? onClearAll;
  final bool isEraserActive;
  final ValueChanged<Size>? onSizeChanged;
  final double brushSize;
  final double minBrushSize;
  final double maxBrushSize;
  final Color selectedColor;
  final ValueChanged<double>? onBrushSizeChanged;

  /// Inset panduan agar tidak bertabrakan dengan header atas maupun slider kiri.
  static EdgeInsets guideInsets({required bool hasSizeSlider}) {
    return EdgeInsets.fromLTRB(hasSizeSlider ? 46 : 18, 58, 18, 16);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6B4DFF).withValues(alpha: 0.06),
            offset: const Offset(0, 8),
            blurRadius: 20,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: LayoutBuilder(
          builder: (context, constraints) {
            onSizeChanged?.call(
              Size(constraints.maxWidth, constraints.maxHeight),
            );
            final trackHeight = (constraints.maxHeight * 0.48).clamp(
              84.0,
              156.0,
            );
            return Stack(
              fit: StackFit.expand,
              children: [
                if (guideAssetPath != null)
                  IgnorePointer(
                    child: _buildGuideWidget(
                      guideAssetPath!,
                      guideViewport,
                      hasSizeSlider: onBrushSizeChanged != null,
                    ),
                  ),
                Listener(
                  key: const Key('sketch_canvas_board_surface'),
                  behavior: HitTestBehavior.opaque,
                  onPointerDown: onPointerDown,
                  onPointerMove: onPointerMove,
                  onPointerUp: onPointerUp,
                  onPointerCancel: onPointerCancel,
                  child: CustomPaint(
                    painter: SketchCanvasPainter(lines: lines),
                    size: Size.infinite,
                  ),
                ),
                // Badge judul dibuat tembus sentuhan agar area atas tetap bisa digambar.
                Positioned(
                  top: 12,
                  left: 16,
                  child: IgnorePointer(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEBE6FD).withValues(alpha: 0.92),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        title,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF2B1E70),
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildSvgToolButton(
                        key: const Key('sketch_undo_button'),
                        assetPath: AssetPaths.iconUndo,
                        onTap: onUndo,
                      ),
                      const SizedBox(width: 8),
                      _buildSvgToolButton(
                        key: const Key('sketch_clear_button'),
                        assetPath: AssetPaths.iconEraser,
                        isActive: isEraserActive,
                        onTap: onClear,
                      ),
                    ],
                  ),
                ),
                if (onBrushSizeChanged != null)
                  Positioned(
                    left: 6,
                    top: 48,
                    bottom: 8,
                    child: Center(
                      child: InstagramBrushSizeSlider(
                        sliderKey: const Key('sketch_size_slider'),
                        value: brushSize,
                        min: minBrushSize,
                        max: maxBrushSize,
                        activeColor: selectedColor,
                        isEraserMode: isEraserActive,
                        trackHeight: trackHeight,
                        onChanged: onBrushSizeChanged!,
                      ),
                    ),
                  ),
                if (isEraserActive && lines.isNotEmpty && onClearAll != null)
                  Positioned(
                    top: 56,
                    right: 12,
                    child: _ClearAllPill(onTap: onClearAll!),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildGuideWidget(
    String path,
    Rect viewport, {
    required bool hasSizeSlider,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final layout = SketchGuideLayout(
          boardSize: Size(constraints.maxWidth, constraints.maxHeight),
          insets: guideInsets(hasSizeSlider: hasSizeSlider),
          viewport: viewport,
        );
        final rect = layout.guideRect;
        final scale = rect.width / viewport.width;
        const design = SketchGuideLayout.guideDesignSize;
        final isSvg = path.toLowerCase().endsWith('.svg');

        return Stack(
          children: [
            Positioned.fromRect(
              rect: rect,
              child: ClipRect(
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(
                      left: -viewport.left * scale,
                      top: -viewport.top * scale,
                      width: design.width * scale,
                      height: design.height * scale,
                      child: isSvg
                          ? SvgPicture.asset(path, fit: BoxFit.fill)
                          : Image.asset(
                              path,
                              fit: BoxFit.fill,
                              errorBuilder: (_, _, _) => const SizedBox(),
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSvgToolButton({
    required Key key,
    required String assetPath,
    required VoidCallback onTap,
    bool isActive = false,
  }) {
    return Material(
      color: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        key: key,
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: isActive ? const Color(0xFF7C4DFF) : const Color(0xFFF5F3FF),
            borderRadius: BorderRadius.circular(12),
            border: isActive
                ? Border.all(color: const Color(0xFF4C1D95), width: 1.5)
                : null,
          ),
          child: Center(
            child: SvgPicture.asset(
              assetPath,
              width: 20,
              height: 20,
              colorFilter: ColorFilter.mode(
                isActive ? Colors.white : const Color(0xFF7C4DFF),
                BlendMode.srcIn,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ClearAllPill extends StatelessWidget {
  const _ClearAllPill({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: const Key('sketch_clear_all_button'),
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: const Color(0xFFECE7FF), width: 1.2),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF7C4DFF).withValues(alpha: 0.12),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SvgPicture.asset(
                AssetPaths.iconTrash,
                width: 14,
                height: 14,
                colorFilter: const ColorFilter.mode(
                  Color(0xFFEF4444),
                  BlendMode.srcIn,
                ),
              ),
              const SizedBox(width: 5),
              const Text(
                'Hapus Semua',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1A1A2E),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
