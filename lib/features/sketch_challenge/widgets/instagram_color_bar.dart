import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/asset_paths.dart';

/// Palet warna 3 halaman bergaya Instagram + pemilih warna pelangi bebas.
class InstagramColorBar extends StatefulWidget {
  const InstagramColorBar({
    super.key,
    required this.selectedColor,
    required this.onColorSelected,
    this.compact = false,
  });

  final Color selectedColor;
  final ValueChanged<Color> onColorSelected;
  final bool compact;

  /// 3 halaman warna (masing-masing 9 warna) seperti Stories di Instagram,
  /// disesuaikan agar nyaman terlihat di atas kanvas putih.
  static const List<List<Color>> colorPages = [
    // Halaman 1: Klasik & Cerah (urutan khas Instagram)
    [
      Color(0xFF1F2937), // Hitam Charcoal
      Color(0xFF64748B), // Abu-abu
      Color(0xFF1D9BF0), // Biru Cerah
      Color(0xFF58C322), // Hijau Segar
      Color(0xFFFDCB58), // Kuning Cerah
      Color(0xFFFD8D32), // Oranye
      Color(0xFFED4956), // Merah Coral
      Color(0xFFE1306C), // Pink Magenta
      Color(0xFFA307BA), // Ungu
    ],
    // Halaman 2: Pastel & Ceria
    [
      Color(0xFF7C4DFF), // Ungu Utama
      Color(0xFFF472B6), // Pink Permen
      Color(0xFFFDA4AF), // Peach Rose
      Color(0xFFFDE68A), // Kuning Mentega
      Color(0xFFA3E635), // Lime
      Color(0xFF34D399), // Mint
      Color(0xFF22D3EE), // Cyan
      Color(0xFF93C5FD), // Biru Pastel
      Color(0xFFC4B5FD), // Lavender
    ],
    // Halaman 3: Warna Alam & Putih Highlight
    [
      Color(0xFF78350F), // Cokelat Tanah
      Color(0xFFB45309), // Karamel
      Color(0xFFD97706), // Emas
      Color(0xFF15803D), // Hijau Hutan
      Color(0xFF0F766E), // Teal
      Color(0xFF1E40AF), // Biru Laut
      Color(0xFF4C1D95), // Ungu Tua
      Color(0xFFBE123C), // Merah Marun
      Color(0xFFFFFFFF), // Putih
    ],
  ];

  @override
  State<InstagramColorBar> createState() => _InstagramColorBarState();
}

class _InstagramColorBarState extends State<InstagramColorBar> {
  late final PageController _pageController;
  int _currentPage = 0;
  bool _showSpectrum = false;
  late HSVColor _customHsv;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _customHsv = HSVColor.fromColor(widget.selectedColor);
  }

  @override
  void didUpdateWidget(covariant InstagramColorBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedColor != widget.selectedColor && !_showSpectrum) {
      _customHsv = HSVColor.fromColor(widget.selectedColor);
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _jumpToPage(int page) {
    _pageController.animateToPage(
      page,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_showSpectrum) ...[
          _RainbowSpectrumPicker(
            hsvColor: _customHsv,
            onChanged: (next) {
              setState(() => _customHsv = next);
              widget.onColorSelected(next.toColor());
            },
          ),
          const SizedBox(height: 8),
        ],
        Container(
          padding: EdgeInsets.fromLTRB(
            widget.compact ? 6 : 10,
            widget.compact ? 6 : 8,
            widget.compact ? 6 : 10,
            widget.compact ? 6 : 8,
          ),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.96),
            borderRadius: BorderRadius.circular(widget.compact ? 18 : 24),
            border: Border.all(color: const Color(0xFFECE7FF), width: 1.2),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF7C4DFF).withValues(alpha: 0.14),
                blurRadius: 16,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  _EyedropperButton(
                    isOpen: _showSpectrum,
                    selectedColor: widget.selectedColor,
                    compact: widget.compact,
                    onTap: () => setState(() => _showSpectrum = !_showSpectrum),
                  ),
                  SizedBox(width: widget.compact ? 4 : 8),
                  Expanded(
                    child: SizedBox(
                      height: widget.compact ? 30 : 36,
                      child: PageView.builder(
                        key: const Key('story_color_pageview'),
                        controller: _pageController,
                        itemCount: InstagramColorBar.colorPages.length,
                        onPageChanged: (page) =>
                            setState(() => _currentPage = page),
                        itemBuilder: (context, pageIndex) {
                          final colors =
                              InstagramColorBar.colorPages[pageIndex];
                          return Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              for (var i = 0; i < colors.length; i++)
                                _ColorSwatchDot(
                                  key: ValueKey('ig_color_${pageIndex}_$i'),
                                  color: colors[i],
                                  selected: widget.selectedColor == colors[i],
                                  compact: widget.compact,
                                  onTap: () {
                                    if (_showSpectrum) {
                                      setState(() => _showSpectrum = false);
                                    }
                                    widget.onColorSelected(colors[i]);
                                  },
                                ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: widget.compact ? 4 : 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < InstagramColorBar.colorPages.length; i++)
                    GestureDetector(
                      key: ValueKey('ig_color_page_dot_$i'),
                      behavior: HitTestBehavior.opaque,
                      onTap: () => _jumpToPage(i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        width: _currentPage == i ? 14 : 6,
                        height: 6,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(999),
                          color: _currentPage == i
                              ? const Color(0xFF7C4DFF)
                              : const Color(0xFFD6CEFA),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _EyedropperButton extends StatelessWidget {
  const _EyedropperButton({
    required this.isOpen,
    required this.selectedColor,
    required this.compact,
    required this.onTap,
  });

  final bool isOpen;
  final Color selectedColor;
  final bool compact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final size = compact ? 28.0 : 34.0;
    return GestureDetector(
      key: const Key('story_canvas_custom_color_button'),
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        padding: const EdgeInsets.all(2.2),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const SweepGradient(
            colors: [
              Color(0xFFEF4444),
              Color(0xFFF59E0B),
              Color(0xFF10B981),
              Color(0xFF3B82F6),
              Color(0xFF8B5CF6),
              Color(0xFFEC4899),
              Color(0xFFEF4444),
            ],
          ),
          boxShadow: isOpen
              ? [
                  BoxShadow(
                    color: const Color(0xFF7C4DFF).withValues(alpha: 0.35),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Container(
          decoration: BoxDecoration(
            color: isOpen ? selectedColor : Colors.white,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: SvgPicture.asset(
              AssetPaths.iconEyedropper,
              width: compact ? 14 : 17,
              height: compact ? 14 : 17,
              colorFilter: ColorFilter.mode(
                isOpen
                    ? (selectedColor.computeLuminance() > 0.65
                          ? const Color(0xFF1A1A2E)
                          : Colors.white)
                    : const Color(0xFF3730A3),
                BlendMode.srcIn,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ColorSwatchDot extends StatelessWidget {
  const _ColorSwatchDot({
    super.key,
    required this.color,
    required this.selected,
    required this.compact,
    required this.onTap,
  });

  final Color color;
  final bool selected;
  final bool compact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isWhite = color == Colors.white;
    final size = compact ? (selected ? 23.0 : 19.0) : (selected ? 30.0 : 25.0);
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(
            color: selected
                ? const Color(0xFF7C4DFF)
                : isWhite
                ? const Color(0xFFD6CEFA)
                : Colors.white,
            width: selected ? 2.5 : 2.0,
          ),
          boxShadow: [
            BoxShadow(
              color: (selected ? color : Colors.black).withValues(
                alpha: selected ? 0.38 : 0.14,
              ),
              blurRadius: selected ? 8 : 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
      ),
    );
  }
}

class _RainbowSpectrumPicker extends StatelessWidget {
  const _RainbowSpectrumPicker({
    required this.hsvColor,
    required this.onChanged,
  });

  final HSVColor hsvColor;
  final ValueChanged<HSVColor> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.97),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFECE7FF), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF7C4DFF).withValues(alpha: 0.14),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _GradientTrackSlider(
            key: const Key('story_hue_slider'),
            fraction: hsvColor.hue / 360.0,
            thumbColor: HSVColor.fromAHSV(1, hsvColor.hue, 1, 1).toColor(),
            gradient: const LinearGradient(
              colors: [
                Color(0xFFFF0000),
                Color(0xFFFFFF00),
                Color(0xFF00FF00),
                Color(0xFF00FFFF),
                Color(0xFF0000FF),
                Color(0xFFFF00FF),
                Color(0xFFFF0000),
              ],
            ),
            onFractionChanged: (f) => onChanged(
              hsvColor.withHue((f * 360.0).clamp(0.0, 359.9)).withSaturation(
                    hsvColor.saturation < 0.15 ? 0.85 : hsvColor.saturation,
                  ),
            ),
          ),
          const SizedBox(height: 8),
          _GradientTrackSlider(
            key: const Key('story_brightness_slider'),
            fraction: hsvColor.value,
            thumbColor: hsvColor.toColor(),
            gradient: LinearGradient(
              colors: [
                Colors.black,
                HSVColor.fromAHSV(
                  1,
                  hsvColor.hue,
                  hsvColor.saturation,
                  1,
                ).toColor(),
              ],
            ),
            onFractionChanged: (f) =>
                onChanged(hsvColor.withValue(f.clamp(0.08, 1.0))),
          ),
        ],
      ),
    );
  }
}

class _GradientTrackSlider extends StatelessWidget {
  const _GradientTrackSlider({
    super.key,
    required this.fraction,
    required this.thumbColor,
    required this.gradient,
    required this.onFractionChanged,
  });

  final double fraction;
  final Color thumbColor;
  final Gradient gradient;
  final ValueChanged<double> onFractionChanged;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final clamped = fraction.clamp(0.0, 1.0);
        const thumbSize = 22.0;
        final usable = (width - thumbSize).clamp(1.0, width);

        void update(Offset localPosition) {
          final next = ((localPosition.dx - thumbSize / 2) / usable).clamp(
            0.0,
            1.0,
          );
          onFractionChanged(next);
        }

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onHorizontalDragStart: (d) => update(d.localPosition),
          onHorizontalDragUpdate: (d) => update(d.localPosition),
          onTapDown: (d) => update(d.localPosition),
          child: SizedBox(
            height: 26,
            child: Stack(
              alignment: Alignment.centerLeft,
              children: [
                Container(
                  height: 12,
                  decoration: BoxDecoration(
                    gradient: gradient,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                Positioned(
                  left: clamped * usable,
                  child: Container(
                    width: thumbSize,
                    height: thumbSize,
                    decoration: BoxDecoration(
                      color: thumbColor,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2.5),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.22),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
