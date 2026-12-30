import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../history/models/history_artwork_model.dart';
import '../../history/repositories/history_repository.dart';
import '../models/jelajah_stage_models.dart';
import '../repositories/explore_repository.dart';

/// Menyimpan dan menghitung jumlah pengerjaan setiap stage di Jelajah Cilik
/// (per user / lokal + sinkronisasi stage & riwayat backend).
class JelajahProgressService {
  JelajahProgressService({
    this.historyRepository,
    this.exploreRepository,
    this.userIdProvider,
  });

  final HistoryRepository? historyRepository;
  final ExploreRepository? exploreRepository;
  final String? Function()? userIdProvider;

  String get _storageKey {
    final userId = userIdProvider?.call()?.trim();
    final scope = (userId != null && userId.isNotEmpty) ? userId : 'guest';
    return 'sketchoo_jelajah_stage_counts_$scope';
  }

  /// Membaca jumlah pengerjaan tiap stage (`{"kenali_huruf:a": 2, ...}`).
  Future<Map<String, int>> loadCounts() async {
    final counts = <String, int>{};

    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) {
          for (final entry in decoded.entries) {
            final value = entry.value;
            if (value is num && value.toInt() > 0) {
              counts[entry.key] = value.toInt();
            }
          }
        }
      }
    } on Object {
      // Abaikan kegagalan membaca penyimpanan lokal.
    }

    // 1. Sinkronkan jumlah pengerjaan stage langsung dari `/explore/stages` bila tersedia.
    final exploreRepo = exploreRepository;
    if (exploreRepo != null) {
      try {
        final remoteStages = await exploreRepo.fetchStageProgress();
        for (final stage in remoteStages) {
          final key = matchStageKeyFromTitle(stage.prompt);
          if (key != null && stage.completedCount > (counts[key] ?? 0)) {
            counts[key] = stage.completedCount;
          }
        }
      } on Object {
        // Fallback ke history di bawah.
      }
    }

    // 2. Sinkronkan jumlah minimal dari riwayat explore backend bila tersedia.
    final repo = historyRepository;
    if (repo != null) {
      try {
        final artworks = await repo.fetchHistory();
        final remoteCounts = <String, int>{};
        for (final item in artworks) {
          if (item.levelLabel != 'Jelajah Cilik' ||
              item.status != ArtworkStatus.completed) {
            continue;
          }
          final key = matchStageKeyFromTitle(item.title);
          if (key != null) {
            remoteCounts[key] = (remoteCounts[key] ?? 0) + 1;
          }
        }
        for (final entry in remoteCounts.entries) {
          final current = counts[entry.key] ?? 0;
          if (entry.value > current) {
            counts[entry.key] = entry.value;
          }
        }
      } on Object {
        // Tetap gunakan progres lokal bila jaringan/sesi tidak aktif.
      }
    }

    return counts;
  }

  /// Menambah 1 hitungan pengerjaan untuk sebuah stage dan menyimpannya.
  Future<Map<String, int>> recordStageCompletion({
    required JelajahFeatureKind feature,
    required String stageId,
  }) async {
    final counts = await loadLocalOnlyCounts();
    final key = stageKey(feature, stageId);
    counts[key] = (counts[key] ?? 0) + 1;

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_storageKey, jsonEncode(counts));
    } on Object {
      // Abaikan kegagalan penyimpanan di test environment.
    }

    return counts;
  }

  Future<Map<String, int>> loadLocalOnlyCounts() async {
    final counts = <String, int>{};
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) {
          for (final entry in decoded.entries) {
            final value = entry.value;
            if (value is num && value.toInt() > 0) {
              counts[entry.key] = value.toInt();
            }
          }
        }
      }
    } on Object {
      // Abaikan.
    }
    return counts;
  }

  /// Menyusun daftar state stage lengkap dengan status (`completed`, `active`, `locked`).
  List<JelajahStageState> buildStages(
    JelajahFeatureKind feature,
    Map<String, int> counts,
  ) {
    final defs = stagesForFeature(feature);
    var unlockedNext = true;

    return defs.map((def) {
      final count = counts[stageKey(feature, def.stageId)] ?? 0;
      final JelajahStageStatus status;
      if (count > 0) {
        status = JelajahStageStatus.completed;
        unlockedNext = true;
      } else if (unlockedNext) {
        status = JelajahStageStatus.active;
        unlockedNext = false;
      } else {
        status = JelajahStageStatus.locked;
      }
      return JelajahStageState(
        definition: def,
        status: status,
        completedCount: count,
      );
    }).toList(growable: false);
  }

  JelajahFeatureSummary summarize(
    JelajahFeatureKind feature,
    Map<String, int> counts,
  ) {
    final stages = buildStages(feature, counts);
    final completedStages = stages.where((s) => s.isCompleted).length;
    final totalPlays = stages.fold(0, (sum, s) => sum + s.completedCount);
    return JelajahFeatureSummary(
      completedStages: completedStages,
      totalStages: stages.length,
      totalPlays: totalPlays,
    );
  }

  static String stageKey(JelajahFeatureKind feature, String stageId) =>
      '${feature.id}:$stageId';

  /// Menebak stage dari teks soal backend, contoh: "Susun puzzle bebek".
  static String? matchStageKeyFromTitle(String title) {
    final lower = title.toLowerCase();
    // Dicek lebih dulu karena puzzle juga memakai nama hewan (mis. bebek).
    if (lower.contains('puzzle')) {
      for (final stage in susunGambarStages) {
        if (lower.contains(stage.stageId)) {
          return stageKey(JelajahFeatureKind.susunGambar, stage.stageId);
        }
      }
      return null;
    }
    if (lower.contains('bebek')) {
      return stageKey(JelajahFeatureKind.hitungHewan, 'bebek');
    }
    if (lower.contains('kucing')) {
      return stageKey(JelajahFeatureKind.hitungHewan, 'kucing');
    }
    if (lower.contains('ikan')) {
      return stageKey(JelajahFeatureKind.hitungHewan, 'ikan');
    }
    if (lower.contains('kelinci')) {
      return stageKey(JelajahFeatureKind.hitungHewan, 'kelinci');
    }
    if (lower.contains('huruf a') || lower.contains('apel')) {
      return stageKey(JelajahFeatureKind.kenaliHuruf, 'a');
    }
    if (lower.contains('huruf b') || lower.contains('bola')) {
      return stageKey(JelajahFeatureKind.kenaliHuruf, 'b');
    }
    if (lower.contains('huruf c') || lower.contains('ceri')) {
      return stageKey(JelajahFeatureKind.kenaliHuruf, 'c');
    }
    return null;
  }
}
