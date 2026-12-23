/// Ringkasan progres belajar siswa dari backend (`GET /api/v1/progress/summary`).
class ProgressSummary {
  const ProgressSummary({
    required this.completedActivitiesToday,
    required this.completedMissions,
    required this.totalPoints,
    required this.sketchesCompleted,
    required this.storiesCreated,
  });

  final int completedActivitiesToday;
  final int completedMissions;
  final int totalPoints;
  final int sketchesCompleted;
  final int storiesCreated;

  int get totalDrawings => sketchesCompleted + storiesCreated;

  /// Menghitung jumlah badge yang sudah terbuka berdasarkan progres.
  int get unlockedBadgeCount {
    var count = 0;
    if (sketchesCompleted >= 1) count++;
    if (sketchesCompleted >= 3) count++;
    if (totalPoints >= 5) count++;
    if (completedMissions >= 1) count++;
    if (storiesCreated >= 1) count++;
    return count;
  }

  /// Level dihitung setiap 25 poin (minimal Level 1).
  int get level => (totalPoints ~/ 25) + 1;

  double get levelProgress => ((totalPoints % 25) / 25).clamp(0.0, 1.0);

  int get remainingPointsForNextLevel => 25 - (totalPoints % 25);

  String get levelTitle => 'Pelukis Cilik • Level $level';
}
