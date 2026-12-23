import 'package:flutter/material.dart';

class MissionsSurpriseBanner extends StatelessWidget {
  const MissionsSurpriseBanner({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final boxSize = compact ? 36.0 : 48.0;
    return Container(
      padding: compact
          ? const EdgeInsets.symmetric(horizontal: 12, vertical: 10)
          : const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1248),
        borderRadius: BorderRadius.circular(compact ? 16 : 22),
      ),
      child: Row(
        children: [
          Container(
            width: boxSize,
            height: boxSize,
            decoration: BoxDecoration(
              color: const Color(0xFF2C2266),
              borderRadius: BorderRadius.circular(compact ? 10 : 14),
            ),
            child: Icon(
              Icons.card_giftcard_rounded,
              color: const Color(0xFFFFB020),
              size: compact ? 20 : 26,
            ),
          ),
          SizedBox(width: compact ? 10 : 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Selesaikan semua misi',
                  style: TextStyle(
                    fontSize: compact ? 12.5 : 14,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'untuk buka kejutan hari ini!',
                  style: TextStyle(
                    fontSize: compact ? 11 : 12,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF948BB8),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
