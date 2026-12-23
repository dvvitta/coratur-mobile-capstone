import 'package:flutter/material.dart';

import '../../../core/constants/asset_paths.dart';

class HomeAdventureCard extends StatelessWidget {
  const HomeAdventureCard({
    super.key,
    this.aspectRatio = 1116 / 348,
    this.compact = false,
  });

  /// Rasio banner. Layout HP landscape memakai rasio lebih lebar agar banner
  /// tidak menghabiskan tinggi layar yang pendek.
  final double aspectRatio;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(compact ? 20 : 30);

    return Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(color: const Color(0xF2FFFFFF), width: 1.5),
        boxShadow: const [
          BoxShadow(
            color: Color(0x527042F5),
            blurRadius: 20,
            spreadRadius: 2,
            offset: Offset(0, 10),
          ),
          BoxShadow(
            color: Color(0x40FFFFFF),
            blurRadius: 5,
            spreadRadius: -1,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: AspectRatio(
          aspectRatio: aspectRatio,
          child: Image.asset(
            AssetPaths.homeAdventureBanner,
            width: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => DecoratedBox(
              decoration: const BoxDecoration(color: Color(0xFFEDE3FF)),
              child: const Center(
                child: Icon(
                  Icons.image_not_supported_outlined,
                  color: Color(0xFF7042F5),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
