import 'package:flutter/material.dart';

import '../../../core/widgets/glass_surface.dart';
import '../models/notification_item.dart';

/// Kartu satu log notifikasi dengan tombol sampah untuk menghapus.
class NotificationCard extends StatelessWidget {
  const NotificationCard({
    super.key,
    required this.item,
    required this.onTap,
    required this.onDelete,
    this.compact = false,
  });

  final NotificationItem item;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final style = _styleFor(item.category);
    final radius = compact ? 16.0 : 22.0;
    final iconBoxSize = compact ? 38.0 : 46.0;

    return GlassSurface(
      radius: radius,
      blur: 16,
      tint: item.isRead ? const Color(0xBFFFFFFF) : const Color(0xEBFFFFFF),
      borderColor: item.isRead
          ? const Color(0xE6FFFFFF)
          : const Color(0xFFDDD5FF),
      padding: EdgeInsets.zero,
      shadows: const [
        BoxShadow(
          color: Color(0x0F7042F5),
          blurRadius: 16,
          offset: Offset(0, 6),
        ),
      ],
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(radius),
        child: InkWell(
          key: Key('notification_card_${item.id}'),
          onTap: onTap,
          borderRadius: BorderRadius.circular(radius),
          child: Padding(
            padding: compact
                ? const EdgeInsets.fromLTRB(12, 10, 8, 10)
                : const EdgeInsets.fromLTRB(14, 12, 10, 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: iconBoxSize,
                  height: iconBoxSize,
                  decoration: BoxDecoration(
                    color: style.background,
                    borderRadius: BorderRadius.circular(compact ? 12 : 15),
                  ),
                  child: Icon(
                    style.icon,
                    size: compact ? 20 : 24,
                    color: style.accent,
                  ),
                ),
                SizedBox(width: compact ? 10 : 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          if (!item.isRead) ...[
                            Container(
                              width: 7,
                              height: 7,
                              margin: const EdgeInsets.only(right: 6),
                              decoration: const BoxDecoration(
                                color: Color(0xFF7042F5),
                                shape: BoxShape.circle,
                              ),
                            ),
                          ],
                          Expanded(
                            child: Text(
                              item.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: compact ? 13.5 : 14.5,
                                fontWeight: item.isRead
                                    ? FontWeight.w700
                                    : FontWeight.w800,
                                color: const Color(0xFF19162F),
                                letterSpacing: -0.2,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            item.timeLabel,
                            style: TextStyle(
                              fontSize: compact ? 10.5 : 11.5,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF8E8AA3),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: compact ? 2 : 4),
                      Text(
                        item.message,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: compact ? 11.5 : 12.5,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF6B6880),
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 4),
                IconButton(
                  key: Key('notification_delete_${item.id}'),
                  tooltip: 'Hapus notifikasi',
                  onPressed: onDelete,
                  constraints: BoxConstraints(
                    minWidth: compact ? 32 : 36,
                    minHeight: compact ? 32 : 36,
                  ),
                  padding: EdgeInsets.zero,
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    size: compact ? 19 : 21,
                    color: const Color(0xFF9A95B0),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  _CategoryStyle _styleFor(NotificationCategory category) {
    return switch (category) {
      NotificationCategory.mission => const _CategoryStyle(
        icon: Icons.flag_rounded,
        background: Color(0xFFFFF5E0),
        accent: Color(0xFFE9A23B),
      ),
      NotificationCategory.badge => const _CategoryStyle(
        icon: Icons.workspace_premium_rounded,
        background: Color(0xFFEEEBFF),
        accent: Color(0xFF7042F5),
      ),
      NotificationCategory.star => const _CategoryStyle(
        icon: Icons.star_rounded,
        background: Color(0xFFFFF4D5),
        accent: Color(0xFFF2B51B),
      ),
      NotificationCategory.story => const _CategoryStyle(
        icon: Icons.auto_stories_rounded,
        background: Color(0xFFE0F2FE),
        accent: Color(0xFF0284C7),
      ),
      NotificationCategory.classroom => const _CategoryStyle(
        icon: Icons.school_rounded,
        background: Color(0xFFE7FAEE),
        accent: Color(0xFF16A34A),
      ),
    };
  }
}

class _CategoryStyle {
  const _CategoryStyle({
    required this.icon,
    required this.background,
    required this.accent,
  });

  final IconData icon;
  final Color background;
  final Color accent;
}
