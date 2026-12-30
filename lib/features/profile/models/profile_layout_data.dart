import 'package:flutter/material.dart';

import 'profile_photo.dart';

/// Data tampilan yang dipakai bersama layout portrait dan landscape Profil.
class ProfileLayoutData {
  const ProfileLayoutData({
    required this.userName,
    required this.levelTitle,
    required this.levelProgress,
    required this.remainingText,
    required this.photo,
    required this.drawings,
    required this.stars,
    required this.badges,
    required this.joinedClassName,
    required this.joinedTeacherName,
    required this.isSoundEnabled,
    required this.isMusicEnabled,
    required this.isEmbedded,
    this.isLoadingStats = false,
  });

  final String userName;
  final String levelTitle;
  final double levelProgress;
  final String remainingText;
  final ProfilePhoto? photo;
  final int drawings;
  final int stars;
  final int badges;

  /// Nama kelas yang sudah diikuti; null berarti belum terhubung.
  final String? joinedClassName;
  final String? joinedTeacherName;

  final bool isSoundEnabled;
  final bool isMusicEnabled;

  /// True ketika Profil ditampilkan di dalam shell beranda.
  final bool isEmbedded;

  /// True selama statistik masih diambil dari server.
  final bool isLoadingStats;

  bool get hasJoinedClassroom => joinedClassName != null;
}

/// Aksi yang bisa dipicu dari layout Profil.
class ProfileLayoutActions {
  const ProfileLayoutActions({
    required this.onEditAvatar,
    required this.onBadgesTap,
    required this.onToggleSound,
    required this.onToggleMusic,
    required this.onOpenClassroomCode,
    required this.onJoinedClassroomTap,
    required this.onOpenHelp,
    required this.onLogout,
    this.onEditName,
    this.onChangePassword,
  });

  final VoidCallback onEditAvatar;
  final VoidCallback onBadgesTap;
  final ValueChanged<bool> onToggleSound;
  final ValueChanged<bool> onToggleMusic;
  final VoidCallback onOpenClassroomCode;
  final VoidCallback onJoinedClassroomTap;
  final VoidCallback onOpenHelp;
  final VoidCallback onLogout;

  /// Null menyembunyikan aksinya (mode tanpa akun).
  final VoidCallback? onEditName;
  final VoidCallback? onChangePassword;
}
