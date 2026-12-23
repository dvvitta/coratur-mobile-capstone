import 'package:flutter/material.dart';

class SketchPalette extends StatelessWidget {
  const SketchPalette({
    super.key,
    required this.colors,
    required this.selectedColor,
    required this.onColorSelected,
  });

  /// Palet warna standar yang dipakai di Sketch Challenge & Sketch to Story.
  static const List<Color> defaultColors = [
    Color(0xFF7C4DFF), // Purple
    Color(0xFFB044F5), // Violet
    Color(0xFFF472B6), // Pink
    Color(0xFFEF4444), // Red
    Color(0xFFF97316), // Orange
    Color(0xFFFACC15), // Yellow
    Color(0xFFA3E635), // Lime
    Color(0xFF34D399), // Mint
    Color(0xFF14B8A6), // Teal
    Color(0xFF22D3EE), // Cyan
    Color(0xFF3B82F6), // Blue
    Color(0xFF2563EB), // Dark blue
    Color(0xFF64748B), // Slate
    Color(0xFF1F2937), // Charcoal
    Color(0xFF92400E), // Brown
    Color(0xFFF9A8D4), // Light pink
    Color(0xFFFDE68A), // Light yellow
    Color(0xFFBBF7D0), // Light green
  ];

  final List<Color> colors;
  final Color selectedColor;
  final ValueChanged<Color> onColorSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
      ),
      child: SizedBox(
        height: 44,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 2),
          itemCount: colors.length,
          separatorBuilder: (_, _) => const SizedBox(width: 12),
          itemBuilder: (context, index) {
            final color = colors[index];
            final isSelected = selectedColor == color;
            return GestureDetector(
              key: ValueKey('sketch_color_$index'),
              onTap: () => onColorSelected(color),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: isSelected ? 44 : 36,
                height: isSelected ? 44 : 36,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: isSelected
                      ? Border.all(color: Colors.white, width: 3)
                      : null,
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: color.withValues(alpha: 0.4),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ]
                      : null,
                ),
                child: isSelected
                    ? const Center(
                        child: Icon(
                          Icons.check_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                      )
                    : null,
              ),
            );
          },
        ),
      ),
    );
  }
}
