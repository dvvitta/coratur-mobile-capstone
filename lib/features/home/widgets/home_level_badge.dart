import 'package:flutter/material.dart';

import '../../../core/constants/asset_paths.dart';
import '../../../core/widgets/glass_surface.dart';

/// Ringkasan progres belajar di header layout landscape: level, bintang,
/// dan persentase menuju level berikutnya.
///
/// Nilai bawaan mengikuti data contoh profil pengguna (`Arka`) sampai
/// ringkasan progres tersedia dari backend.
class HomeLevelBadge extends StatelessWidget {
  const HomeLevelBadge({
    super.key,
    this.level = 1,
    this.stars = 0,
    this.progress = 0.0,
    this.compact = false,
  });

  final int level;
  final int stars;
  final double progress;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final safeProgress = progress.clamp(0.0, 1.0);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        GlassSurface(
          radius: compact ? 18 : 22,
          blur: 18,
          padding: compact
              ? const EdgeInsets.fromLTRB(10, 6, 10, 6)
              : const EdgeInsets.fromLTRB(14, 8, 14, 8),
          shadows: const [
            BoxShadow(
              color: Color(0x147042F5),
              blurRadius: 18,
              offset: Offset(0, 8),
            ),
          ],
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Level $level',
                style: TextStyle(
                  fontSize: compact ? 12 : 13.5,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF19162F),
                  letterSpacing: -0.2,
                ),
              ),
              SizedBox(width: compact ? 7 : 10),
              Container(
                width: 1,
                height: compact ? 12 : 14,
                color: const Color(0xFFE1DAF8),
              ),
              SizedBox(width: compact ? 7 : 10),
              Image.asset(
                AssetPaths.star,
                width: compact ? 14 : 17,
                height: compact ? 14 : 17,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => Icon(
                  Icons.star_rounded,
                  size: compact ? 14 : 17,
                  color: const Color(0xFFFFB800),
                ),
              ),
              const SizedBox(width: 4),
              Text(
                '$stars',
                style: TextStyle(
                  fontSize: compact ? 12 : 13.5,
                  fontWeight: FontWeight.w900,
                  color: const Color(0xFF5835D5),
                ),
              ),
            ],
          ),
        ),
        SizedBox(width: compact ? 8 : 10),
        Container(
          width: compact ? 38 : 46,
          height: compact ? 38 : 46,
          decoration: BoxDecoration(
            color: const Color(0xCCFFFFFF),
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xE6FFFFFF), width: 1.2),
            boxShadow: const [
              BoxShadow(
                color: Color(0x147042F5),
                blurRadius: 18,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Padding(
                padding: EdgeInsets.all(compact ? 4.5 : 6),
                child: CircularProgressIndicator(
                  value: safeProgress,
                  strokeWidth: compact ? 3.5 : 4.5,
                  strokeCap: StrokeCap.round,
                  backgroundColor: const Color(0xFFE9E3FA),
                  valueColor: const AlwaysStoppedAnimation(Color(0xFF7042F5)),
                ),
              ),
              Text(
                '${(safeProgress * 100).round()}%',
                style: TextStyle(
                  fontSize: compact ? 9.5 : 10.5,
                  fontWeight: FontWeight.w900,
                  color: const Color(0xFF4B3BA8),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
