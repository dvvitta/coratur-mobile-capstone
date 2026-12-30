/// Ringkasan progres belajar siswa dari backend (`GET /api/v1/progress/summary`).
class ProgressSummary {
  const ProgressSummary({
    required this.completedActivitiesToday,
    required this.completedMissions,
    required this.totalPoints,
    this.totalStars = 0,
    required this.sketchesCompleted,
    required this.storiesCreated,
    this.unlockedBadgeCount = 0,
  });

  final int completedActivitiesToday;
  final int completedMissions;
  /// EXP dari semua permainan dan misi.
  final int totalPoints;

  /// Jumlah nilai gambar terbaik (1–3) dari setiap level Sketch Challenge.
  final int totalStars;

  /// EXP yang dibutuhkan untuk naik satu level.
  static const expPerLevel = 100;
  final int sketchesCompleted;
  final int storiesCreated;

  /// Jumlah badge yang dimiliki menurut backend.
  final int unlockedBadgeCount;

  int get totalDrawings => sketchesCompleted + storiesCreated;

  int get level => (totalPoints ~/ expPerLevel) + 1;

  double get levelProgress => (totalPoints % expPerLevel) / expPerLevel;

  int get remainingPointsForNextLevel =>
      expPerLevel - (totalPoints % expPerLevel);

  String get levelTitle => 'Pelukis Cilik • Level $level';
}
