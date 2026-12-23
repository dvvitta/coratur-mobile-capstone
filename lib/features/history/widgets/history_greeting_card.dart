import 'package:flutter/material.dart';

import '../../../core/constants/asset_paths.dart';

/// Achievement summary card di bagian atas halaman History.
///
/// Menampilkan sapaan, subtitle, total bintang & total karya dari data real.
/// Maskot krayon diletakkan di kanan card agar tidak menutupi teks.
class HistoryGreetingCard extends StatelessWidget {
  const HistoryGreetingCard({
    super.key,
    required this.userName,
    required this.hasArtworks,
    this.totalStars = 0,
    this.totalArtworks = 0,
    this.compact = false,
  });

  final String userName;
  final bool hasArtworks;
  final int totalStars;
  final int totalArtworks;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: compact ? 92 : 130,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(compact ? 18 : 24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A7C4DFF),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // ── Teks & badge kiri ───────────────────────────────────────────
          Positioned.fill(
            child: Padding(
              padding: compact
                  ? const EdgeInsets.fromLTRB(16, 10, 100, 10)
                  : const EdgeInsets.fromLTRB(20, 18, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hebat, $userName!',
                    style: TextStyle(
                      fontSize: compact ? 15 : 18,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF1E1B4B),
                    ),
                  ),
                  SizedBox(height: compact ? 1 : 2),
                  Text(
                    'Yuk terus kembangkan kreativitasmu!',
                    style: TextStyle(
                      fontSize: compact ? 11 : 12,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF7C719C),
                    ),
                  ),
                  const Spacer(),
                  if (hasArtworks)
                    Wrap(
                      spacing: compact ? 6 : 8,
                      runSpacing: 4,
                      children: [
                        _StatBadge(
                          icon: AssetPaths.star,
                          label: '$totalArtworks selesai',
                          compact: compact,
                        ),
                        _StatBadge(
                          iconWidget: Icon(
                            Icons.palette_rounded,
                            size: compact ? 13 : 15,
                            color: const Color(0xFF7C4DFF),
                          ),
                          label: '$totalStars bintang',
                          compact: compact,
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),

          // ── Maskot krayon (kanan, sedikit keluar batas atas) ────────────
          Positioned(
            right: -4,
            bottom: 0,
            child: Image.asset(
              AssetPaths.historyCrayonMascot,
              width: compact ? 92 : 130,
              height: compact ? 98 : 140,
              fit: BoxFit.contain,
            ),
          ),
        ],
      ),
    );
  }
}

/// Badge kecil putih untuk menampilkan stat (bintang / karya).
class _StatBadge extends StatelessWidget {
  const _StatBadge({
    this.icon,
    this.iconWidget,
    required this.label,
    this.compact = false,
  }) : assert(icon != null || iconWidget != null);

  final String? icon;
  final Widget? iconWidget;
  final String label;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: compact
          ? const EdgeInsets.symmetric(horizontal: 8, vertical: 3)
          : const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F3FF),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE0D9FF), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (iconWidget != null)
            iconWidget!
          else
            Image.asset(
              icon!,
              width: compact ? 13 : 15,
              height: compact ? 13 : 15,
              fit: BoxFit.contain,
            ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: compact ? 11 : 12,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF1E1B4B),
            ),
          ),
        ],
      ),
    );
  }
}
