import 'package:flutter/foundation.dart';

/// Kategori notifikasi untuk menentukan ikon dan warna aksen.
enum NotificationCategory { mission, badge, star, story, classroom }

/// Satu entri log notifikasi pengguna.
@immutable
class NotificationItem {
  const NotificationItem({
    required this.id,
    required this.title,
    required this.message,
    required this.timeLabel,
    required this.date,
    required this.category,
    this.isRead = false,
  });

  final String id;
  final String title;
  final String message;
  final String timeLabel;
  final DateTime date;
  final NotificationCategory category;
  final bool isRead;

  NotificationItem copyWith({bool? isRead}) {
    return NotificationItem(
      id: id,
      title: title,
      message: message,
      timeLabel: timeLabel,
      date: date,
      category: category,
      isRead: isRead ?? this.isRead,
    );
  }
}
