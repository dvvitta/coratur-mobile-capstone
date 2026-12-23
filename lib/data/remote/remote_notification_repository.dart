import '../../features/missions/repositories/mission_repository.dart';
import '../../features/notifications/models/notification_item.dart';
import '../../features/notifications/repositories/notification_repository.dart';
import '../../features/profile/repositories/progress_repository.dart';

/// Membangun notifikasi secara dinamis dari data misi harian dan progres
/// belajar siswa di backend (`GET /missions` dan `GET /progress/summary`).
class RemoteNotificationRepository implements NotificationRepository {
  RemoteNotificationRepository({
    required this.missionRepository,
    required this.progressRepository,
  });

  final MissionRepository missionRepository;
  final ProgressRepository progressRepository;

  @override
  Future<List<NotificationItem>> fetchNotifications() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final timeLabel =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    final items = <NotificationItem>[];

    final missions = await missionRepository.fetchMissions();
    final summary = await progressRepository.fetchSummary();

    for (final mission in missions) {
      if (!mission.isCompleted) {
        items.add(
          NotificationItem(
            id: 'mission_${mission.id}',
            title: 'Misi Harian: ${mission.title}',
            message:
                'Selesaikan misi ${mission.category} untuk dapat +${mission.reward} bintang.',
            timeLabel: timeLabel,
            date: today,
            category: NotificationCategory.mission,
            isRead: false,
          ),
        );
      }
    }

    items.add(
      NotificationItem(
        id: 'progress_level_${summary.level}',
        title: '${summary.levelTitle} (${summary.totalPoints} Bintang)',
        message:
            'Kamu sudah menyelesaikan ${summary.completedActivitiesToday} aktivitas hari ini.',
        timeLabel: timeLabel,
        date: today,
        category: NotificationCategory.star,
        isRead: summary.completedActivitiesToday == 0,
      ),
    );

    if (summary.unlockedBadgeCount > 0) {
      items.add(
        NotificationItem(
          id: 'badge_unlocked_${summary.unlockedBadgeCount}',
          title: '${summary.unlockedBadgeCount} Badge Sudah Terbuka!',
          message: 'Lihat Koleksi Badge untuk merayakan pencapaianmu.',
          timeLabel: timeLabel,
          date: today,
          category: NotificationCategory.badge,
          isRead: true,
        ),
      );
    }

    return items;
  }
}
