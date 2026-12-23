import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/constants/asset_paths.dart';

class JelajahHeader extends StatelessWidget {
  const JelajahHeader({super.key, required this.onBack, this.compact = false});

  final VoidCallback onBack;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final isLandscape = size.width > size.height;
    final pencilHeight = compact
        ? 88.0
        : math.min(size.width * 0.36, isLandscape ? 132.0 : 168.0);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Padding(
          padding: compact
              ? const EdgeInsets.fromLTRB(16, 10, 16, 0)
              : const EdgeInsets.fromLTRB(20, 24, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Material(
                    color: Colors.transparent,
                    shape: const CircleBorder(),
                    child: InkWell(
                      key: const Key('jelajah_back_button'),
                      customBorder: const CircleBorder(),
                      onTap: onBack,
                      child: Container(
                        width: compact ? 36 : 42,
                        height: compact ? 36 : 42,
                        decoration: const BoxDecoration(
                          color: Color(0xFF6C42F5),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Color(0x336C42F5),
                              blurRadius: 10,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.arrow_back_rounded,
                          size: compact ? 20 : 22,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: compact ? 10 : 12),
                  Text(
                    'Jelajah Cilik',
                    style: TextStyle(
                      fontSize: compact ? 19 : 23,
                      fontWeight: FontWeight.w900,
                      color: const Color(0xFF4632AB),
                      letterSpacing: -0.5,
                    ),
                  ),
                ],
              ),
              SizedBox(height: compact ? 6 : 12),
              Padding(
                padding: EdgeInsets.only(right: compact ? 84 : 96),
                child: Text(
                  'Yuk, jelajahi dunia baru lewat membaca, '
                  'berhitung, dan banyak lagi!',
                  style: TextStyle(
                    fontSize: compact ? 11 : 11.5,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF564F85),
                    height: compact ? 1.35 : 1.5,
                  ),
                ),
              ),
            ],
          ),
        ),
        Positioned(
          top: compact ? -4 : -10,
          right: compact ? -8 : -16,
          child: IgnorePointer(
            child: Image.asset(
              AssetPaths.jelajahPencil,
              key: const Key('jelajah_pencil_asset'),
              height: pencilHeight,
              fit: BoxFit.contain,
            ),
          ),
        ),
      ],
    );
  }
}
