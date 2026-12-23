import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/asset_paths.dart';
import '../models/sketch_challenge_models.dart';

/// Metadata satu kuas bergaya Instagram untuk kanvas gambar.
class StoryBrushOption {
  const StoryBrushOption({
    required this.brush,
    required this.iconAsset,
    required this.label,
    required this.defaultSize,
  });

  final SketchBrush brush;
  final String iconAsset;
  final String label;
  final double defaultSize;
}

/// Daftar kuas lengkap bergaya Instagram + kuas anak-anak.
const storyBrushOptions = <StoryBrushOption>[
  StoryBrushOption(
    brush: SketchBrush.pencil,
    iconAsset: AssetPaths.iconBrushPen,
    label: 'Pena',
    defaultSize: 5.0,
  ),
  StoryBrushOption(
    brush: SketchBrush.arrow,
    iconAsset: AssetPaths.iconBrushArrow,
    label: 'Panah',
    defaultSize: 5.5,
  ),
  StoryBrushOption(
    brush: SketchBrush.marker,
    iconAsset: AssetPaths.iconBrushMarker,
    label: 'Spidol',
    defaultSize: 10.0,
  ),
  StoryBrushOption(
    brush: SketchBrush.highlighter,
    iconAsset: AssetPaths.iconBrushHighlighter,
    label: 'Stabilo',
    defaultSize: 16.0,
  ),
  StoryBrushOption(
    brush: SketchBrush.neon,
    iconAsset: AssetPaths.iconBrushNeon,
    label: 'Neon',
    defaultSize: 7.0,
  ),
  StoryBrushOption(
    brush: SketchBrush.chalk,
    iconAsset: AssetPaths.iconBrushChalk,
    label: 'Kapur',
    defaultSize: 8.5,
  ),
];

/// Tray pemilih kuas bergaya Instagram dengan ikon lingkaran Iconify SVG.
class InstagramBrushPickerTray extends StatelessWidget {
  const InstagramBrushPickerTray({
    super.key,
    required this.selectedBrush,
    required this.selectedColor,
    required this.isEraserMode,
    required this.onBrushSelected,
    this.keyPrefix = 'story_brush_',
    this.compact = false,
  });

  final SketchBrush selectedBrush;
  final Color selectedColor;
  final bool isEraserMode;
  final ValueChanged<StoryBrushOption> onBrushSelected;
  final String keyPrefix;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 380),
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 4 : 8,
        vertical: compact ? 6 : 8,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(compact ? 18 : 24),
        border: Border.all(color: const Color(0xFFECE7FF), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF7C4DFF).withValues(alpha: 0.14),
            blurRadius: 16,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          for (final option in storyBrushOptions)
            Expanded(
              child: _BrushTipItem(
                key: ValueKey('$keyPrefix${option.label}'),
                option: option,
                selected: !isEraserMode && option.brush == selectedBrush,
                accentColor: selectedColor,
                compact: compact,
                onTap: () => onBrushSelected(option),
              ),
            ),
        ],
      ),
    );
  }
}

class _BrushTipItem extends StatelessWidget {
  const _BrushTipItem({
    super.key,
    required this.option,
    required this.selected,
    required this.accentColor,
    required this.compact,
    required this.onTap,
  });

  final StoryBrushOption option;
  final bool selected;
  final Color accentColor;
  final bool compact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final effectiveAccent = accentColor == Colors.white
        ? const Color(0xFF7C4DFF)
        : accentColor;
    final circleSize = compact ? 31.0 : 38.0;
    final iconSize = compact ? 15.0 : 19.0;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            width: circleSize,
            height: circleSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: selected ? effectiveAccent : const Color(0xFFF3EEFF),
              border: Border.all(
                color: selected ? Colors.white : const Color(0xFFE3DAFF),
                width: selected ? 2.2 : 1.2,
              ),
              boxShadow: selected
                  ? [
                      BoxShadow(
                        color: effectiveAccent.withValues(alpha: 0.35),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ]
                  : null,
            ),
            child: Center(
              child: SvgPicture.asset(
                option.iconAsset,
                width: iconSize,
                height: iconSize,
                colorFilter: ColorFilter.mode(
                  selected
                      ? (effectiveAccent.computeLuminance() > 0.65
                            ? const Color(0xFF1A1A2E)
                            : Colors.white)
                      : const Color(0xFF3730A3),
                  BlendMode.srcIn,
                ),
              ),
            ),
          ),
          SizedBox(height: compact ? 2 : 4),
          Text(
            option.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: compact ? 8.5 : 9.5,
              height: 1,
              fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
              color: selected
                  ? const Color(0xFF3730A3)
                  : const Color(0xFF7C7499),
            ),
          ),
        ],
      ),
    );
  }
}

/// Slider ketebalan kuas vertikal di sisi kiri kanvas (bergaya Instagram).
class InstagramBrushSizeSlider extends StatefulWidget {
  const InstagramBrushSizeSlider({
    super.key,
    required this.value,
    required this.min,
    required this.max,
    required this.activeColor,
    required this.isEraserMode,
    required this.onChanged,
    this.sliderKey = const Key('story_canvas_size_slider'),
    this.trackHeight = 156.0,
  });

  final double value;
  final double min;
  final double max;
  final Color activeColor;
  final bool isEraserMode;
  final ValueChanged<double> onChanged;
  final Key sliderKey;
  final double trackHeight;

  @override
  State<InstagramBrushSizeSlider> createState() =>
      _InstagramBrushSizeSliderState();
}

class _InstagramBrushSizeSliderState extends State<InstagramBrushSizeSlider> {
  bool _isDragging = false;

  void _updateFromLocalY(double localY) {
    final clampedY = localY.clamp(0.0, widget.trackHeight);
    final normalized = 1.0 - (clampedY / widget.trackHeight);
    final nextValue = widget.min + normalized * (widget.max - widget.min);
    widget.onChanged(nextValue.clamp(widget.min, widget.max));
  }

  @override
  Widget build(BuildContext context) {
    final normalized =
        ((widget.value - widget.min) / (widget.max - widget.min)).clamp(
          0.0,
          1.0,
        );
    final thumbTop = (1.0 - normalized) * widget.trackHeight;
    final previewDotSize = (4.0 + normalized * 14.0).clamp(4.0, 18.0);
    final dotColor = widget.isEraserMode
        ? const Color(0xFF7C4DFF)
        : (widget.activeColor == Colors.white
              ? const Color(0xFF1F2937)
              : widget.activeColor);

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        GestureDetector(
          key: widget.sliderKey,
          behavior: HitTestBehavior.opaque,
          onVerticalDragStart: (d) {
            setState(() => _isDragging = true);
            _updateFromLocalY(d.localPosition.dy - 12);
          },
          onVerticalDragUpdate: (d) =>
              _updateFromLocalY(d.localPosition.dy - 12),
          onVerticalDragEnd: (_) => setState(() => _isDragging = false),
          onVerticalDragCancel: () => setState(() => _isDragging = false),
          onTapDown: (d) => _updateFromLocalY(d.localPosition.dy - 12),
          child: SizedBox(
            width: 34,
            height: widget.trackHeight + 24,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CustomPaint(
                  size: Size(14, widget.trackHeight),
                  painter: const _TaperedTrackPainter(),
                ),
                Positioned(
                  top: thumbTop,
                  child: AnimatedContainer(
                    duration: _isDragging
                        ? Duration.zero
                        : const Duration(milliseconds: 120),
                    width: _isDragging ? 26 : 22,
                    height: _isDragging ? 26 : 22,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFFD9CEFF),
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF6B4DFF).withValues(alpha: 0.24),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Container(
                        width: previewDotSize * 0.65,
                        height: previewDotSize * 0.65,
                        decoration: BoxDecoration(
                          color: dotColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (_isDragging)
          Container(
            margin: const EdgeInsets.only(left: 6),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.95),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: const Color(0xFFECE7FF)),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF7C4DFF).withValues(alpha: 0.14),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: previewDotSize,
                  height: previewDotSize,
                  decoration: BoxDecoration(
                    color: dotColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  '${widget.value.round()} px',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF3730A3),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _TaperedTrackPainter extends CustomPainter {
  const _TaperedTrackPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final topHalf = w * 0.42;
    final bottomHalf = 1.6;
    final cx = w / 2;

    final path = Path()
      ..moveTo(cx - topHalf, 0)
      ..arcToPoint(
        Offset(cx + topHalf, 0),
        radius: Radius.circular(topHalf),
      )
      ..lineTo(cx + bottomHalf, h)
      ..arcToPoint(
        Offset(cx - bottomHalf, h),
        radius: Radius.circular(bottomHalf),
      )
      ..close();

    canvas.drawPath(
      path,
      Paint()..color = const Color(0xFFD8CEFF).withValues(alpha: 0.85),
    );
  }

  @override
  bool shouldRepaint(covariant _TaperedTrackPainter oldDelegate) => false;
}

/// Slider ketebalan kuas horizontal ringkas untuk panel kanan mode landscape.
class InstagramHorizontalBrushSizeBar extends StatelessWidget {
  const InstagramHorizontalBrushSizeBar({
    super.key,
    required this.value,
    required this.min,
    required this.max,
    required this.activeColor,
    required this.isEraserMode,
    required this.onChanged,
    this.compact = false,
  });

  final double value;
  final double min;
  final double max;
  final Color activeColor;
  final bool isEraserMode;
  final ValueChanged<double> onChanged;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final normalized = ((value - min) / (max - min)).clamp(0.0, 1.0);
    final dotSize = (6.0 + normalized * 12.0).clamp(6.0, 18.0);
    final dotColor = isEraserMode
        ? const Color(0xFF7C4DFF)
        : (activeColor == Colors.white ? const Color(0xFF1F2937) : activeColor);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 10 : 12,
        vertical: compact ? 5 : 7,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(compact ? 16 : 20),
        border: Border.all(color: const Color(0xFFECE7FF), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF7C4DFF).withValues(alpha: 0.10),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          SizedBox(
            width: 22,
            height: 22,
            child: Center(
              child: Container(
                width: dotSize,
                height: dotSize,
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 4,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
                overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
                activeTrackColor: const Color(0xFF7C4DFF),
                inactiveTrackColor: const Color(0xFFE6DEFF),
                thumbColor: const Color(0xFF7C4DFF),
              ),
              child: Slider(
                key: const Key('story_canvas_horizontal_size_slider'),
                value: value.clamp(min, max),
                min: min,
                max: max,
                onChanged: onChanged,
              ),
            ),
          ),
          const SizedBox(width: 4),
          Text(
            '${value.round()}px',
            style: TextStyle(
              fontSize: compact ? 10.5 : 11.5,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF3730A3),
            ),
          ),
        ],
      ),
    );
  }
}
