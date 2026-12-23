import 'package:flutter/material.dart';

import '../../../core/constants/asset_paths.dart';

class MissionsProgressCard extends StatelessWidget {
  const MissionsProgressCard({
    super.key,
    required this.completedCount,
    required this.totalCount,
    required this.earnedPoints,
    this.compact = false,
  });

  final int completedCount;
  final int totalCount;
  final int earnedPoints;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final progress = totalCount > 0 ? completedCount / totalCount : 0.0;

    return Container(
      padding: compact
          ? const EdgeInsets.symmetric(horizontal: 12, vertical: 10)
          : const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFF1EDFE),
        borderRadius: BorderRadius.circular(compact ? 14 : 18),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Image.asset(
                AssetPaths.star,
                width: compact ? 20 : 26,
                height: compact ? 20 : 26,
                fit: BoxFit.contain,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '$completedCount dari $totalCount misi selesai',
                  style: TextStyle(
                    fontSize: compact ? 12.5 : 14,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF1E1B4B),
                  ),
                ),
              ),
              Text(
                '+$earnedPoints',
                style: TextStyle(
                  fontSize: compact ? 13.5 : 15,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF5B34EA),
                ),
              ),
            ],
          ),
          SizedBox(height: compact ? 8 : 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 5,
              backgroundColor: Colors.white,
              valueColor: const AlwaysStoppedAnimation<Color>(
                Color(0xFF5B34EA),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
