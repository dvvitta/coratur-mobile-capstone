/// Ringkasan progres belajar siswa dari backend (`GET /api/v1/progress/summary`).
class ProgressSummary {
  const ProgressSummary({
    required this.completedActivitiesToday,
    required this.completedMissions,
    required this.totalPoints,
    required this.sketchesCompleted,
    required this.storiesCreated,
    this.unlockedBadgeCount = 0,
  });

  final int completedActivitiesToday;
  final int completedMissions;
  final int totalPoints;
  final int sketchesCompleted;
  final int storiesCreated;

  /// Jumlah badge yang dimiliki menurut backend.
  final int unlockedBadgeCount;

  int get totalDrawings => sketchesCompleted + storiesCreated;

  /// Level dihitung setiap 25 poin (minimal Level 1).
  int get level => (totalPoints ~/ 25) + 1;

  double get levelProgress => ((totalPoints % 25) / 25).clamp(0.0, 1.0);

  int get remainingPointsForNextLevel => 25 - (totalPoints % 25);

  String get levelTitle => 'Pelukis Cilik • Level $level';
}
