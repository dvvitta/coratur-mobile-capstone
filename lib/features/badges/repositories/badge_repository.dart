import '../models/badge_catalog.dart';
import '../models/badge_item.dart';

abstract interface class BadgeRepository {
  Future<List<BadgeItem>> fetchBadges();

  /// Badge yang baru didapat dan belum pernah dirayakan. Tiap badge hanya
  /// dikembalikan satu kali.
  Future<List<BadgeItem>> takeNewBadges();
}

/// Data contoh untuk pratinjau dan pengujian tampilan.
class MockBadgeRepository implements BadgeRepository {
  const MockBadgeRepository();

  @override
  Future<List<BadgeItem>> fetchBadges() async => [
    for (final badge in badgeCatalog)
      badge.id == 'pelukis_hebat'
          ? badge.toItem(owned: true, obtainedDate: '12 Apr 2025')
          : badge.toItem(owned: false, progress: 0),
  ];

  @override
  Future<List<BadgeItem>> takeNewBadges() async => const [];
}
