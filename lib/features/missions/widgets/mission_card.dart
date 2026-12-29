import 'package:flutter/material.dart';

import '../../../core/constants/asset_paths.dart';
import '../models/mission_item.dart';

class MissionCard extends StatelessWidget {
  const MissionCard({
    super.key,
    required this.mission,
    this.backgroundColor,
    this.borderColor,
    this.onAction,
    this.compact = false,
  });

  final MissionItem mission;
  final Color? backgroundColor;
  final Color? borderColor;
  final VoidCallback? onAction;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final bg =
        backgroundColor ??
        (mission.isCompleted
            ? const Color(0xFFEDFBF1)
            : const Color(0xFFFEF8E3));

    return Container(
      padding: compact
          ? const EdgeInsets.symmetric(horizontal: 12, vertical: 10)
          : const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(compact ? 16 : 22),
        border: borderColor != null
            ? Border.all(color: borderColor!, width: 1.2)
            : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _buildLeadingIcon(),
          SizedBox(width: compact ? 10 : 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  mission.title,
                  style: TextStyle(
                    fontSize: compact ? 13.5 : 15,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF1E293B),
                  ),
                ),
                SizedBox(height: compact ? 2 : 3),
                Text(
                  mission.category,
                  style: TextStyle(
                    fontSize: compact ? 11 : 12,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF64748B),
                  ),
                ),
                SizedBox(height: compact ? 6 : 8),
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: mission.progressRatio,
                          minHeight: 5,
                          backgroundColor: Colors.white,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            mission.isCompleted
                                ? const Color(0xFF22C55E)
                                : const Color(0xFF6342E8),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${mission.currentProgress}/${mission.totalProgress}',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(width: compact ? 10 : 12),
          _buildTrailing(),
        ],
      ),
    );
  }

  Widget _buildLeadingIcon() {
    final size = compact ? 38.0 : 48.0;
    final imgSize = compact ? 22.0 : 28.0;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(compact ? 12 : 16),
      ),
      clipBehavior: Clip.antiAlias,
      child: Center(
        child: Image.asset(
          mission.iconPath,
          // Gambar game berupa ilustrasi lebar, jadi memenuhi kotaknya.
          width: mission.game == null ? imgSize : size,
          height: mission.game == null ? imgSize : size,
          fit: mission.game == null ? BoxFit.contain : BoxFit.cover,
          errorBuilder: (_, _, _) => Icon(
            Icons.task_alt_rounded,
            color: const Color(0xFF6342E8),
            size: compact ? 20 : 24,
          ),
        ),
      ),
    );
  }

  Widget _buildTrailing() {
    if (mission.isCompleted) {
      final checkSize = compact ? 30.0 : 36.0;
      return Container(
        width: checkSize,
        height: checkSize,
        decoration: const BoxDecoration(
          color: Color(0xFF22C55E),
          shape: BoxShape.circle,
        ),
        child: Icon(
          Icons.check_rounded,
          color: Colors.white,
          size: compact ? 18 : 22,
        ),
      );
    }

    final isOutlined = mission.actionLabel == 'Lanjut';

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              AssetPaths.star,
              width: compact ? 15 : 19,
              height: compact ? 15 : 19,
              fit: BoxFit.contain,
            ),
            const SizedBox(width: 3),
            Text(
              '+${mission.reward}',
              style: TextStyle(
                fontSize: compact ? 11 : 12,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF1E293B),
              ),
            ),
          ],
        ),
        SizedBox(height: compact ? 5 : 8),
        SizedBox(
          height: compact ? 28 : 32,
          child: isOutlined
              ? OutlinedButton(
                  onPressed: onAction,
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(
                      color: Color(0xFF6342E8),
                      width: 1.5,
                    ),
                    padding: EdgeInsets.symmetric(
                      horizontal: compact ? 12 : 16,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Text(
                    mission.actionLabel,
                    style: TextStyle(
                      fontSize: compact ? 11.5 : 12,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF6342E8),
                    ),
                  ),
                )
              : FilledButton(
                  onPressed: onAction,
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF6342E8),
                    padding: EdgeInsets.symmetric(
                      horizontal: compact ? 12 : 16,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Text(
                    mission.actionLabel,
                    style: TextStyle(
                      fontSize: compact ? 11.5 : 12,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}
