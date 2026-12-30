import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/widgets/app_loader.dart';
import '../../../core/responsive/app_layout_mode.dart';
import '../../../core/widgets/glass_surface.dart';
import '../../home/widgets/home_background.dart';
import '../models/notification_item.dart';
import '../repositories/notification_repository.dart';
import '../widgets/notification_card.dart';
import '../widgets/notification_empty_state.dart';

/// Halaman Notifikasi: dikelompokkan per tanggal, mendukung hapus per item
/// maupun hapus seluruh log lewat tombol sampah.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({
    super.key,
    this.repository = const MockNotificationRepository(),
    this.initialNotifications,
    this.referenceDate,
  });

  final NotificationRepository repository;
  final List<NotificationItem>? initialNotifications;
  final DateTime? referenceDate;

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  List<NotificationItem> _items = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialNotifications;
    if (initial != null) {
      _items = List.of(initial);
      _loading = false;
    } else {
      _loadNotifications();
    }
  }

  Future<void> _loadNotifications() async {
    try {
      final result = await widget.repository.fetchNotifications();
      if (!mounted) return;
      setState(() {
        _items = List.of(result);
        _loading = false;
      });
    } on Object {
      if (!mounted) return;
      setState(() {
        _items = const [];
        _loading = false;
      });
    }
  }

  void _markAsRead(NotificationItem item) {
    if (item.isRead) return;
    setState(() {
      _items = _items
          .map((e) => e.id == item.id ? e.copyWith(isRead: true) : e)
          .toList();
    });
  }

  void _deleteItem(NotificationItem item) {
    setState(() {
      _items = _items.where((e) => e.id != item.id).toList();
    });
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Notifikasi dihapus'),
          backgroundColor: Color(0xFF6C42F5),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Future<void> _confirmClearAll() async {
    if (_items.isEmpty) return;
    final confirmed = await showDialog<bool>(
      context: context,
      useRootNavigator: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: const Text(
          'Hapus Semua Notifikasi?',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: Color(0xFF1E1B4B),
          ),
        ),
        content: const Text(
          'Semua log notifikasi akan dihapus dari daftar ini.',
          style: TextStyle(color: Color(0xFF6B6880), height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text(
              'Batal',
              style: TextStyle(color: Color(0xFF7C719C)),
            ),
          ),
          FilledButton(
            key: const Key('notifications_confirm_clear_all'),
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFFF5E5E),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      setState(() => _items = const []);
    }
  }

  List<_NotificationGroup> _groupByDate(List<NotificationItem> items) {
    final grouped = <DateTime, List<NotificationItem>>{};
    for (final item in items) {
      final day = DateTime(item.date.year, item.date.month, item.date.day);
      grouped.putIfAbsent(day, () => []).add(item);
    }

    final sortedDays = grouped.keys.toList()..sort((a, b) => b.compareTo(a));
    return [
      for (final day in sortedDays)
        _NotificationGroup(
          label: _formatDateHeader(day),
          items: grouped[day]!,
        ),
    ];
  }

  String _formatDateHeader(DateTime day) {
    final ref = widget.referenceDate ?? DateTime.now();
    final today = DateTime(ref.year, ref.month, ref.day);
    final yesterday = today.subtract(const Duration(days: 1));

    if (day == today) return 'Hari Ini';
    if (day == yesterday) return 'Kemarin';

    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    return '${day.day} ${months[day.month - 1]} ${day.year}';
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: HomeBackground.baseColor,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: HomeBackground.baseColor,
        body: HomeBackground(
          child: SafeArea(
            bottom: false,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final layoutMode = resolveAppLayoutMode(constraints.biggest);
                final isPhoneLandscape =
                    layoutMode == AppLayoutMode.phoneLandscape;
                final maxContentWidth = layoutMode.isLandscape ? 740.0 : 600.0;
                final horizontalPadding = isPhoneLandscape
                    ? 16.0
                    : (layoutMode.isLandscape ? 28.0 : 20.0);

                return Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: maxContentWidth),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _NotificationsHeader(
                          compact: isPhoneLandscape,
                          horizontalPadding: horizontalPadding,
                          hasItems: _items.isNotEmpty,
                          onBack: () => Navigator.of(context).pop(),
                          onClearAll: _confirmClearAll,
                        ),
                        Expanded(
                          child: _loading
                              ? const AppLoader()
                              : _items.isEmpty
                              ? NotificationEmptyState(
                                  compact: isPhoneLandscape,
                                  onBackToHome: () =>
                                      Navigator.of(context).pop(),
                                )
                              : _buildGroupedList(
                                  compact: isPhoneLandscape,
                                  horizontalPadding: horizontalPadding,
                                ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGroupedList({
    required bool compact,
    required double horizontalPadding,
  }) {
    final groups = _groupByDate(_items);
    return ScrollConfiguration(
      behavior: const ScrollBehavior().copyWith(overscroll: false),
      child: ListView.builder(
        physics: const ClampingScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
          horizontalPadding,
          compact ? 4 : 8,
          horizontalPadding,
          28,
        ),
        itemCount: groups.length,
        itemBuilder: (context, groupIndex) {
          final group = groups[groupIndex];
          return Padding(
            padding: EdgeInsets.only(top: groupIndex == 0 ? 0 : (compact ? 14 : 18)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 4, bottom: 8),
                  child: Text(
                    group.label,
                    style: TextStyle(
                      fontSize: compact ? 12.5 : 13.5,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF5835D5),
                      letterSpacing: -0.2,
                    ),
                  ),
                ),
                for (var i = 0; i < group.items.length; i++) ...[
                  if (i > 0) SizedBox(height: compact ? 8 : 10),
                  NotificationCard(
                    item: group.items[i],
                    compact: compact,
                    onTap: () => _markAsRead(group.items[i]),
                    onDelete: () => _deleteItem(group.items[i]),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _NotificationGroup {
  const _NotificationGroup({required this.label, required this.items});

  final String label;
  final List<NotificationItem> items;
}

class _NotificationsHeader extends StatelessWidget {
  const _NotificationsHeader({
    required this.compact,
    required this.horizontalPadding,
    required this.hasItems,
    required this.onBack,
    required this.onClearAll,
  });

  final bool compact;
  final double horizontalPadding;
  final bool hasItems;
  final VoidCallback onBack;
  final VoidCallback onClearAll;

  @override
  Widget build(BuildContext context) {
    final buttonSize = compact ? 38.0 : 44.0;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        horizontalPadding,
        compact ? 8 : 12,
        horizontalPadding,
        compact ? 6 : 10,
      ),
      child: Row(
        children: [
          GlassSurface(
            radius: buttonSize / 2,
            blur: 16,
            padding: EdgeInsets.zero,
            child: InkWell(
              key: const Key('notifications_back_button'),
              customBorder: const CircleBorder(),
              onTap: onBack,
              child: SizedBox(
                width: buttonSize,
                height: buttonSize,
                child: Icon(
                  Icons.arrow_back_rounded,
                  size: compact ? 20 : 22,
                  color: const Color(0xFF4B3BA8),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Notifikasi',
                  style: TextStyle(
                    fontSize: compact ? 19 : 23,
                    fontWeight: FontWeight.w900,
                    color: const Color(0xFF19162F),
                    letterSpacing: -0.5,
                  ),
                ),
                if (!compact)
                  const Text(
                    'Kabar terbaru tentang misi dan karyamu',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF6B6880),
                    ),
                  ),
              ],
            ),
          ),
          if (hasItems)
            GlassSurface(
              radius: 20,
              blur: 16,
              padding: EdgeInsets.zero,
              child: InkWell(
                key: const Key('notifications_clear_all_button'),
                borderRadius: BorderRadius.circular(20),
                onTap: onClearAll,
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: compact ? 10 : 12,
                    vertical: compact ? 7 : 9,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.delete_outline_rounded,
                        size: compact ? 17 : 19,
                        color: const Color(0xFFFF5E5E),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Hapus',
                        style: TextStyle(
                          fontSize: compact ? 11.5 : 12.5,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFFFF5E5E),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
