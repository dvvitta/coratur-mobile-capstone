import 'package:flutter/material.dart';

import '../../../core/constants/asset_paths.dart';

class ProfileStatsRow extends StatelessWidget {
  const ProfileStatsRow({
    super.key,
    required this.drawings,
    required this.stars,
    required this.badges,
    this.onBadgesTap,
    this.loading = false,
    this.compact = false,
  });

  final int drawings;
  final int stars;
  final int badges;
  final VoidCallback? onBadgesTap;
  final bool loading;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: ProfileStatCard(
            key: const Key('profile_stat_drawings'),
            icon: Icons.image_outlined,
            iconBgColor: const Color(0xFFE0F8EA),
            iconColor: const Color(0xFF20B879),
            value: drawings,
            loading: loading,
            label: 'Gambar',
            compact: compact,
          ),
        ),
        SizedBox(width: compact ? 8 : 12),
        Expanded(
          child: ProfileStatCard(
            key: const Key('profile_stat_stars'),
            icon: Icons.star_rounded,
            iconBgColor: const Color(0xFFFFF4D5),
            iconColor: const Color(0xFFF2B51B),
            value: stars,
            loading: loading,
            label: 'Bintang',
            compact: compact,
          ),
        ),
        SizedBox(width: compact ? 8 : 12),
        Expanded(
          child: ProfileStatCard(
            key: const Key('profile_stat_badges'),
            iconAsset: AssetPaths.badge,
            iconBgColor: const Color(0xFFEAE4FF),
            iconColor: const Color(0xFF7042F5),
            value: badges,
            loading: loading,
            label: 'Badge',
            compact: compact,
            onTap: onBadgesTap,
          ),
        ),
      ],
    );
  }
}

class ProfileStatCard extends StatelessWidget {
  const ProfileStatCard({
    super.key,
    required this.iconBgColor,
    required this.iconColor,
    required this.value,
    required this.label,
    this.icon,
    this.iconAsset,
    this.onTap,
    this.loading = false,
    this.compact = false,
  }) : assert(
         icon != null || iconAsset != null,
         'Sediakan icon atau iconAsset.',
       );

  final IconData? icon;
  final String? iconAsset;
  final Color iconBgColor;
  final Color iconColor;
  final int value;
  final String label;
  final VoidCallback? onTap;
  final bool loading;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final radius = compact ? 18.0 : 24.0;
    final iconCircleSize = compact ? 34.0 : 42.0;
    final card = Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 6 : 8,
        vertical: compact ? 10 : 16,
      ),
      decoration: BoxDecoration(
        color: const Color(0xCCFFFFFF),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: const Color(0xE6FFFFFF), width: 1.2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F7042F5),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: iconCircleSize,
            height: iconCircleSize,
            decoration: BoxDecoration(
              color: iconBgColor,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: iconAsset != null
                  ? Padding(
                      padding: EdgeInsets.all(compact ? 5 : 6),
                      child: Image.asset(iconAsset!, fit: BoxFit.contain),
                    )
                  : Icon(icon, size: compact ? 18 : 22, color: iconColor),
            ),
          ),
          SizedBox(height: compact ? 6 : 10),
          Stack(
            alignment: Alignment.center,
            children: [
              // Tetap menempati ruang agar kartu tidak berubah tinggi.
              Opacity(
                opacity: loading ? 0 : 1,
                child: Text(
                  '$value',
                  style: TextStyle(
                    fontSize: compact ? 17 : 22,
                    fontWeight: FontWeight.w900,
                    color: const Color(0xFF19162F),
                  ),
                ),
              ),
              if (loading)
                SizedBox.square(
                  dimension: compact ? 14 : 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.4,
                    color: iconColor,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: compact ? 11 : 12.5,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF77758A),
            ),
          ),
        ],
      ),
    );

    if (onTap == null) return card;

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(radius),
      child: InkWell(
        key: const Key('profile_badges_button'),
        borderRadius: BorderRadius.circular(radius),
        onTap: onTap,
        child: card,
      ),
    );
  }
}
