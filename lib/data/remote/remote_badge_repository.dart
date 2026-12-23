import 'package:flutter/material.dart';

import '../../features/badges/models/badge_item.dart';
import '../../features/badges/repositories/badge_repository.dart';
import '../../features/profile/repositories/progress_repository.dart';

/// Menghitung status dan progres koleksi badge berdasarkan ringkasan progres
/// dari backend (`GET /api/v1/progress/summary`).
class RemoteBadgeRepository implements BadgeRepository {
  RemoteBadgeRepository({required this.progressRepository});

  final ProgressRepository progressRepository;

  @override
  Future<List<BadgeItem>> fetchBadges() async {
    final summary = await progressRepository.fetchSummary();

    return [
      _buildBadge(
        id: 'pelukis_hebat',
        name: 'Pelukis Hebat',
        assetPath: 'assets/badge/pelukis hebat.png',
        description: 'Tunjukkan kemampuan menggambarmu.',
        cardColor: const Color(0xFFFFF5D9),
        requirement: 'Selesaikan 1 tantangan menggambar.',
        current: summary.sketchesCompleted,
        target: 1,
      ),
      _buildBadge(
        id: 'kreatif_banget',
        name: 'Kreatif Banget',
        assetPath: 'assets/badge/kreatif banget.png',
        description: 'Ide kreatifmu semakin hebat.',
        cardColor: const Color(0xFFEEE8FF),
        requirement: 'Selesaikan 3 Sketch Challenge.',
        current: summary.sketchesCompleted,
        target: 3,
      ),
      _buildBadge(
        id: 'penjelajah_cilik',
        name: 'Penjelajah Cilik',
        assetPath: 'assets/badge/penjelajah cilik.png',
        description: 'Jelajahi dunia belajar dengan berani.',
        cardColor: const Color(0xFFEAF3FF),
        requirement: 'Kumpulkan 25 poin Jelajah Cilik.',
        current: summary.totalPoints,
        target: 25,
      ),
      _buildBadge(
        id: 'master_misi',
        name: 'Master Misi',
        assetPath: 'assets/badge/master misi.png',
        description: 'Kamu jago menyelesaikan misi.',
        cardColor: const Color(0xFFE7F8ED),
        requirement: 'Selesaikan 5 Misi.',
        current: summary.completedMissions,
        target: 5,
      ),
      _buildBadge(
        id: 'si_jago_cerita',
        name: 'Si Jago Cerita',
        assetPath: 'assets/badge/si jago cerita.png',
        description: 'Ceritakan ide hebatmu.',
        cardColor: const Color(0xFFFCEBFA),
        requirement: 'Selesaikan 3 Sketch-to-Story.',
        current: summary.storiesCreated,
        target: 3,
      ),
      const BadgeItem(
        id: 'coming_soon',
        name: 'Coming Soon',
        assetPath: 'assets/badge/coming soon.png',
        description: 'Badge baru akan segera hadir.',
        status: BadgeStatus.comingSoon,
        cardColor: Color(0xFFEEE8FF),
        requirement: 'Nantikan update terbaru!',
      ),
    ];
  }

  BadgeItem _buildBadge({
    required String id,
    required String name,
    required String assetPath,
    required String description,
    required Color cardColor,
    required String requirement,
    required int current,
    required int target,
  }) {
    final owned = current >= target;
    final progress = target > 0 ? (current / target).clamp(0.0, 1.0) : 0.0;
    return BadgeItem(
      id: id,
      name: name,
      assetPath: assetPath,
      description: description,
      status: owned ? BadgeStatus.owned : BadgeStatus.locked,
      cardColor: cardColor,
      requirement: requirement,
      progress: progress,
      obtainedDate: owned ? 'Terbuka' : null,
    );
  }
}
