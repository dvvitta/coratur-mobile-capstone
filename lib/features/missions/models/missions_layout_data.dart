import 'package:flutter/material.dart';

import '../../../core/errors/app_failure.dart';
import 'mission_item.dart';

/// Data yang dipakai bersama oleh layout portrait dan landscape halaman Misi.
class MissionsLayoutData {
  const MissionsLayoutData({
    required this.loading,
    required this.failure,
    required this.sessionExpired,
    required this.missions,
    required this.completedCount,
    required this.totalCount,
    required this.earnedPoints,
  });

  final bool loading;
  final AppFailure? failure;
  final bool sessionExpired;
  final List<MissionItem> missions;
  final int completedCount;
  final int totalCount;
  final int earnedPoints;

  /// True ketika daftar misi siap ditampilkan.
  bool get hasContent => !loading && failure == null && missions.isNotEmpty;
}

/// Aksi yang bisa dipicu dari layout Misi.
class MissionsLayoutActions {
  const MissionsLayoutActions({
    required this.onBack,
    required this.onRetry,
    required this.onOpenMission,
  });

  final VoidCallback onBack;
  final VoidCallback onRetry;
  final ValueChanged<MissionItem> onOpenMission;
}

/// Warna kartu misi, dipakai kedua layout agar tampilannya konsisten.
abstract final class MissionsPalette {
  static const _backgrounds = [
    Color(0xFFFEF8E3),
    Color(0xFFEDFBF1),
    Color(0xFFEDF9FE),
    Color(0xFFF7F3FF),
  ];

  static const _borders = [
    Color(0xFFFDE8A5),
    Color(0xFFC7F2D5),
    Color(0xFFC5EDFB),
    Color(0xFFE2D6FE),
  ];

  static Color backgroundAt(int index) =>
      _backgrounds[index % _backgrounds.length];

  static Color borderAt(int index) => _borders[index % _borders.length];
}
