import '../models/notification_item.dart';

/// Kontrak pengambilan daftar notifikasi.
abstract interface class NotificationRepository {
  Future<List<NotificationItem>> fetchNotifications();
}

/// Data contoh notifikasi untuk preview dan fallback offline.
class MockNotificationRepository implements NotificationRepository {
  const MockNotificationRepository();

  @override
  Future<List<NotificationItem>> fetchNotifications() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final earlier = today.subtract(const Duration(days: 3));

    return [
      NotificationItem(
        id: 'notif_1',
        title: 'Misi Harian Tersedia!',
        message: 'Yuk selesaikan misi Menggambar Apel Merah untuk dapat +20 bintang.',
        timeLabel: '09:30',
        date: today,
        category: NotificationCategory.mission,
        isRead: false,
      ),
      NotificationItem(
        id: 'notif_2',
        title: 'Kamu Naik ke Level 3!',
        message: 'Keren! Terus kumpulkan bintang dari Sketch Challenge dan Jelajah Cilik.',
        timeLabel: '08:15',
        date: today,
        category: NotificationCategory.star,
        isRead: false,
      ),
      NotificationItem(
        id: 'notif_3',
        title: 'Cerita Barumu Sudah Siap',
        message: 'Gambar kupu-kupumu berhasil diubah menjadi cerita seru di Sketch-to-Story.',
        timeLabel: '16:40',
        date: yesterday,
        category: NotificationCategory.story,
        isRead: true,
      ),
      NotificationItem(
        id: 'notif_4',
        title: 'Badge Pelukis Cilik Terbuka',
        message: 'Selamat! Kamu mendapatkan badge baru di Koleksi Badge.',
        timeLabel: '14:10',
        date: yesterday,
        category: NotificationCategory.badge,
        isRead: true,
      ),
      NotificationItem(
        id: 'notif_5',
        title: 'Selamat Datang di Kelas!',
        message: 'Gurumu sekarang bisa melihat karya dan perkembangan belajarmu.',
        timeLabel: '11:05',
        date: earlier,
        category: NotificationCategory.classroom,
        isRead: true,
      ),
    ];
  }
}
