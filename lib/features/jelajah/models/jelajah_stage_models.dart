import 'package:flutter/material.dart';

/// Jenis fitur aktif pada modul Jelajah Cilik.
enum JelajahFeatureKind {
  kenaliHuruf(
    id: 'kenali_huruf',
    title: 'Kenali Huruf',
    worldTag: 'Dunia Membaca',
    subtitle: 'Belajar huruf A, B, C bersama harimau',
    accentColor: Color(0xFFE0315F),
    softBackground: Color(0xFFFFEBF0),
  ),
  hitungHewan(
    id: 'hitung_hewan',
    title: 'Hitung Hewan',
    worldTag: 'Dunia Berhitung',
    subtitle: 'Hitung hewan lucu di alam bebas',
    accentColor: Color(0xFF0288D1),
    softBackground: Color(0xFFDEF6FC),
  ),
  susunGambar(
    id: 'susun_gambar',
    title: 'Susun Gambar',
    worldTag: 'Dunia Bermain',
    subtitle: 'Susun kepingan jadi gambar hewan lucu',
    accentColor: Color(0xFFC2500A),
    softBackground: Color(0xFFFFEEDD),
  );

  const JelajahFeatureKind({
    required this.id,
    required this.title,
    required this.worldTag,
    required this.subtitle,
    required this.accentColor,
    required this.softBackground,
  });

  final String id;
  final String title;
  final String worldTag;
  final String subtitle;
  final Color accentColor;
  final Color softBackground;
}

enum JelajahStageStatus { completed, active, locked }

/// Definisi statis satu stage pada peta level Jelajah Cilik.
class JelajahStageDefinition {
  const JelajahStageDefinition({
    required this.stageNumber,
    required this.stageId,
    required this.title,
    required this.description,
    required this.rewardPoints,
    required this.xRatio,
    required this.yRatio,
    this.badgeGlyph,
    this.previewImage,
  });

  final int stageNumber;
  final String stageId;
  final String title;
  final String description;
  final int rewardPoints;
  final double xRatio;
  final double yRatio;
  final String? badgeGlyph;
  final String? previewImage;
}

/// State runtime satu stage setelah digabung dengan progres pengguna.
class JelajahStageState {
  const JelajahStageState({
    required this.definition,
    required this.status,
    required this.completedCount,
  });

  final JelajahStageDefinition definition;
  final JelajahStageStatus status;
  final int completedCount;

  bool get isCompleted => completedCount > 0;
}

/// Ringkasan progres keseluruhan satu fitur Jelajah Cilik.
class JelajahFeatureSummary {
  const JelajahFeatureSummary({
    required this.completedStages,
    required this.totalStages,
    required this.totalPlays,
  });

  final int completedStages;
  final int totalStages;
  final int totalPlays;
}

const kenaliHurufStages = [
  JelajahStageDefinition(
    stageNumber: 1,
    stageId: 'a',
    title: 'Huruf A • Apel',
    description: 'Kenali dan pilih huruf A dengan tepat!',
    rewardPoints: 5,
    xRatio: 0.56,
    yRatio: 0.80,
    badgeGlyph: 'A',
  ),
  JelajahStageDefinition(
    stageNumber: 2,
    stageId: 'b',
    title: 'Huruf B • Bola',
    description: 'Kenali dan pilih huruf B bersama harimau!',
    rewardPoints: 5,
    xRatio: 0.30,
    yRatio: 0.60,
    badgeGlyph: 'B',
  ),
  JelajahStageDefinition(
    stageNumber: 3,
    stageId: 'c',
    title: 'Huruf C • Ceri',
    description: 'Kenali dan pilih huruf C sampai mahir!',
    rewardPoints: 5,
    xRatio: 0.58,
    yRatio: 0.40,
    badgeGlyph: 'C',
  ),
];

const hitungHewanStages = [
  JelajahStageDefinition(
    stageNumber: 1,
    stageId: 'bebek',
    title: 'Bebek di Kolam',
    description: 'Hitung jumlah bebek yang berenang di kolam!',
    rewardPoints: 5,
    xRatio: 0.58,
    yRatio: 0.83,
    previewImage: 'assets/hitung_hewan/bebek.png',
  ),
  JelajahStageDefinition(
    stageNumber: 2,
    stageId: 'kucing',
    title: 'Kucing Lucu',
    description: 'Hitung berapa ekor kucing yang bermain!',
    rewardPoints: 5,
    xRatio: 0.29,
    yRatio: 0.67,
    previewImage: 'assets/hitung_hewan/Kucing.png',
  ),
  JelajahStageDefinition(
    stageNumber: 3,
    stageId: 'ikan',
    title: 'Ikan Warna-Warni',
    description: 'Hitung ikan yang berenang di terumbu karang!',
    rewardPoints: 5,
    xRatio: 0.57,
    yRatio: 0.51,
    previewImage: 'assets/hitung_hewan/ikan.png',
  ),
  JelajahStageDefinition(
    stageNumber: 4,
    stageId: 'kelinci',
    title: 'Kelinci & Wortel',
    description: 'Hitung kelinci menggemaskan di kebun!',
    rewardPoints: 5,
    xRatio: 0.31,
    yRatio: 0.35,
    previewImage: 'assets/hitung_hewan/kelinci.png',
  ),
];

const susunGambarStages = [
  JelajahStageDefinition(
    stageNumber: 1,
    stageId: 'bebek',
    title: 'Puzzle Bebek',
    description: 'Susun 4 kepingan jadi bebek di kolam!',
    rewardPoints: 5,
    xRatio: 0.58,
    yRatio: 0.83,
    previewImage: 'assets/puzzle/bebek.png',
  ),
  JelajahStageDefinition(
    stageNumber: 2,
    stageId: 'panda',
    title: 'Puzzle Panda',
    description: 'Susun 4 kepingan jadi panda lucu!',
    rewardPoints: 5,
    xRatio: 0.29,
    yRatio: 0.67,
    previewImage: 'assets/puzzle/panda.png',
  ),
  JelajahStageDefinition(
    stageNumber: 3,
    stageId: 'dinosaurus',
    title: 'Puzzle Dinosaurus',
    description: 'Susun 6 kepingan jadi dinosaurus ceria!',
    rewardPoints: 5,
    xRatio: 0.57,
    yRatio: 0.51,
    previewImage: 'assets/puzzle/dinosaurus.png',
  ),
  JelajahStageDefinition(
    stageNumber: 4,
    stageId: 'rubah',
    title: 'Puzzle Rubah',
    description: 'Susun 9 kepingan jadi rubah di hutan!',
    rewardPoints: 5,
    xRatio: 0.31,
    yRatio: 0.35,
    previewImage: 'assets/puzzle/rubah.png',
  ),
];

List<JelajahStageDefinition> stagesForFeature(JelajahFeatureKind feature) {
  return switch (feature) {
    JelajahFeatureKind.kenaliHuruf => kenaliHurufStages,
    JelajahFeatureKind.hitungHewan => hitungHewanStages,
    JelajahFeatureKind.susunGambar => susunGambarStages,
  };
}
