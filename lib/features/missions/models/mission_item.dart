import '../../jelajah/models/jelajah_stage_models.dart';

enum MissionStatus { notStarted, inProgress, completed }

class MissionItem {
  const MissionItem({
    required this.id,
    required this.title,
    required this.category,
    required this.currentProgress,
    required this.totalProgress,
    required this.reward,
    required this.status,
    required this.iconPath,
    this.actionLabel = 'Mulai',
    this.activityType = 'mixed',
    this.description = '',
    this.game,
  });

  final String id;
  final String title;
  final String category;
  final int currentProgress;
  final int totalProgress;
  final int reward;
  final MissionStatus status;
  final String iconPath;
  final String actionLabel;
  final String activityType;
  final String description;

  /// Game Jelajah Cilik yang dituju; null bila misi tidak terikat satu game.
  final JelajahFeatureKind? game;

  bool get isCompleted =>
      status == MissionStatus.completed || currentProgress >= totalProgress;
  double get progressRatio => totalProgress > 0
      ? (currentProgress / totalProgress).clamp(0.0, 1.0)
      : 0.0;
}
