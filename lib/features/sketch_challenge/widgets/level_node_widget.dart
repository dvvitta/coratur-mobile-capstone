import 'package:flutter/material.dart';

import '../../../core/constants/asset_paths.dart';
import '../models/level_item_model.dart';

class LevelNodeWidget extends StatelessWidget {
  const LevelNodeWidget({
    super.key,
    required this.level,
    required this.isSelected,
    required this.screenWidth,
    required this.contentHeight,
    required this.onTap,
    this.scale = 1.0,
  });

  final LevelItem level;
  final bool isSelected;
  final double screenWidth;
  final double contentHeight;
  final VoidCallback onTap;

  /// Ukuran visual node. Portrait memakai 1.0; landscape memakai nilai lebih
  /// besar agar lingkaran level tidak terlihat kecil di layar lebar.
  final double scale;

  @override
  Widget build(BuildContext context) {
    final cx = level.xRatio * screenWidth;
    final cy = level.yRatio * contentHeight;

    Widget nodeCircle;
    List<Widget> starsUnderneath = [];
    String labelText = level.title;

    switch (level.status) {
      case LevelStatus.completed:
        nodeCircle = Container(
          width: 68 * scale,
          height: 68 * scale,
          decoration: BoxDecoration(
            color: const Color(0xFF4EDE94),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: const Color(0x33000000),
                blurRadius: 10 * scale,
                offset: Offset(0, 5 * scale),
              ),
            ],
            border: isSelected
                ? Border.all(color: const Color(0xFF7546F8), width: 3.5 * scale)
                : null,
          ),
          child: Icon(
            Icons.check_rounded,
            color: Colors.white,
            size: 38 * scale,
          ),
        );
        final starCount = level.highStars.clamp(1, 3);
        starsUnderneath = List.generate(
          starCount,
          (_) => Padding(
            padding: EdgeInsets.symmetric(horizontal: 1 * scale),
            child: Image.asset(
              AssetPaths.star,
              width: 24 * scale,
              height: 24 * scale,
              fit: BoxFit.contain,
            ),
          ),
        );
        break;

      case LevelStatus.active:
        nodeCircle = Stack(
          alignment: Alignment.center,
          children: [
            _BreathingHalo(size: 86 * scale, scale: scale),
            Container(
              width: 68 * scale,
              height: 68 * scale,
              decoration: BoxDecoration(
                color: const Color(0xFF7546F8),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0x447546F8),
                    blurRadius: 12 * scale,
                    offset: Offset(0, 5 * scale),
                  ),
                ],
              ),
              child: Icon(
                Icons.edit_rounded,
                color: Colors.white,
                size: 30 * scale,
              ),
            ),
          ],
        );
        break;

      case LevelStatus.locked:
        nodeCircle = Container(
          width: 64 * scale,
          height: 64 * scale,
          decoration: BoxDecoration(
            color: const Color(0xFFDDD2FB),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: const Color(0x1F000000),
                blurRadius: 8 * scale,
                offset: Offset(0, 4 * scale),
              ),
            ],
          ),
          child: Icon(
            Icons.lock_rounded,
            color: const Color(0xFF7546F8),
            size: 26 * scale,
          ),
        );
        labelText = '';
        break;
    }

    return Positioned(
      left: cx - 43 * scale,
      top: cy - 43 * scale,
      child: GestureDetector(
        key: Key('level_node_${level.levelNumber}'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 86 * scale,
              height: 86 * scale,
              child: Center(child: nodeCircle),
            ),
            if (labelText.isNotEmpty) ...[
              SizedBox(width: 8 * scale),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 14 * scale,
                      vertical: 5 * scale,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14 * scale),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0x14000000),
                          blurRadius: 6 * scale,
                          offset: Offset(0, 3 * scale),
                        ),
                      ],
                    ),
                    child: Text(
                      labelText,
                      style: TextStyle(
                        fontSize: 14 * scale,
                        fontWeight: FontWeight.w900,
                        color: const Color(0xFF3730A3),
                      ),
                    ),
                  ),
                  if (starsUnderneath.isNotEmpty) ...[
                    SizedBox(height: 3 * scale),
                    Padding(
                      padding: EdgeInsets.only(left: 4 * scale),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: starsUnderneath,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Cincin di sekitar level aktif yang berdenyut pelan seperti napas.
///
/// Cincin membesar dan memudar bergantian supaya level yang sedang bisa
/// digambar terasa "hidup" tanpa menggeser posisi node.
class _BreathingHalo extends StatefulWidget {
  const _BreathingHalo({required this.size, required this.scale});

  final double size;
  final double scale;

  @override
  State<_BreathingHalo> createState() => _BreathingHaloState();
}

class _BreathingHaloState extends State<_BreathingHalo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ring = Container(
      width: widget.size,
      height: widget.size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0x337546F8),
        border: Border.all(
          color: const Color(0x557546F8),
          width: 2.5 * widget.scale,
        ),
      ),
    );

    // Hormati pengaturan "kurangi gerakan" di perangkat.
    if (MediaQuery.disableAnimationsOf(context)) return ring;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = Curves.easeInOut.transform(_controller.value);
        return Transform.scale(
          scale: 1.0 + 0.14 * t,
          child: Opacity(opacity: 0.95 - 0.55 * t, child: child),
        );
      },
      child: ring,
    );
  }
}
