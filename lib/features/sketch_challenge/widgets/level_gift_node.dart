import 'package:flutter/material.dart';

class LevelGiftNode extends StatelessWidget {
  const LevelGiftNode({
    super.key,
    required this.xRatio,
    required this.yRatio,
    required this.screenWidth,
    required this.contentHeight,
    required this.onTap,
    this.scale = 1.0,
  });

  final double xRatio;
  final double yRatio;
  final double screenWidth;
  final double contentHeight;
  final VoidCallback onTap;

  /// Ukuran visual node. Portrait memakai 1.0; landscape lebih besar.
  final double scale;

  @override
  Widget build(BuildContext context) {
    final cx = xRatio * screenWidth;
    final cy = yRatio * contentHeight;
    return Positioned(
      left: cx - 40 * scale,
      top: cy - 40 * scale,
      child: GestureDetector(
        key: const Key('level_gift_node'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          width: 76 * scale,
          height: 76 * scale,
          decoration: BoxDecoration(
            color: const Color(0xFFFFCE31),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: const Color(0x38B45309),
                blurRadius: 12 * scale,
                offset: Offset(0, 6 * scale),
              ),
            ],
            border: Border.all(
              color: const Color(0xFFF59E0B),
              width: 3.5 * scale,
            ),
          ),
          child: Center(
            child: Icon(
              Icons.card_giftcard_rounded,
              color: const Color(0xFF854D0E),
              size: 38 * scale,
            ),
          ),
        ),
      ),
    );
  }
}
