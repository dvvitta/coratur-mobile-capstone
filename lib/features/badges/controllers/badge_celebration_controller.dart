import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../missions/models/mission_item.dart';
import '../../missions/repositories/mission_repository.dart';
import '../models/badge_item.dart';
import '../repositories/badge_repository.dart';

/// Hal yang dirayakan dengan popup.
sealed class Celebration {
  const Celebration();
}

class BadgeCelebration extends Celebration {
  const BadgeCelebration(this.badge);

  final BadgeItem badge;
}

class MissionCelebration extends Celebration {
  const MissionCelebration(this.mission);

  final MissionItem mission;
}

/// Memeriksa misi dan badge baru setelah aktivitas selesai, lalu mengantrekan
/// perayaannya.
class BadgeCelebrationController extends ChangeNotifier {
  BadgeCelebrationController({
    required this.repository,
    required this.userIdProvider,
    this.missionRepository,
    this.delay = const Duration(milliseconds: 1200),
  });

  final BadgeRepository repository;
  final String? Function() userIdProvider;

  /// Repository misi yang hasilnya diteruskan ke [observeMissions].
  MissionRepository? missionRepository;

  /// Jeda agar anak sempat melihat hasil permainannya dulu.
  final Duration delay;

  /// Dipakai popup untuk membuka koleksi dari luar Navigator.
  final navigatorKey = GlobalKey<NavigatorState>();

  final List<Celebration> _queue = [];
  Timer? _timer;

  /// Misi yang belum selesai saat terakhir dilihat, beserta pemiliknya.
  Set<String> _openMissionIds = const {};
  String? _missionUserId;

  Celebration? get current => _queue.firstOrNull;

  void scheduleCheck() {
    _timer?.cancel();
    _timer = Timer(delay, () => unawaited(_check()));
  }

  Future<void> _check() async {
    final userId = userIdProvider();
    if (userId == null) return;
    try {
      // Hasilnya masuk lewat observeMissions, sama seperti saat halaman lain
      // memuat misi, jadi satu misi tidak dirayakan dua kali.
      await missionRepository?.fetchMissions();
    } on Object {
      // Misi tetap tercatat di server; lanjut memeriksa badge.
    }
    try {
      final badges = await repository.takeNewBadges();
      // Akun bisa saja berganti selama permintaan berjalan.
      if (badges.isEmpty || userIdProvider() != userId) return;
      _queue.addAll(badges.map(BadgeCelebration.new));
      notifyListeners();
    } on Object {
      // Badge tetap tersimpan di server; jangan ganggu permainan anak.
    }
  }

  /// Dipanggil setiap kali daftar misi dimuat. Misi yang tadinya belum selesai
  /// dan sekarang selesai akan dirayakan.
  void observeMissions(List<MissionItem> missions) {
    final userId = userIdProvider();
    if (userId == null) return;
    final completed = userId == _missionUserId
        ? missions
              .where((m) => m.isCompleted && _openMissionIds.contains(m.id))
              .toList()
        : const <MissionItem>[];
    _missionUserId = userId;
    _openMissionIds = {
      for (final m in missions)
        if (!m.isCompleted) m.id,
    };
    if (completed.isEmpty) return;
    _queue.addAll(completed.map(MissionCelebration.new));
    notifyListeners();
  }

  void dismissCurrent() {
    if (_queue.isEmpty) return;
    _queue.removeAt(0);
    notifyListeners();
  }

  void clear() {
    _timer?.cancel();
    if (_queue.isEmpty) return;
    _queue.clear();
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
