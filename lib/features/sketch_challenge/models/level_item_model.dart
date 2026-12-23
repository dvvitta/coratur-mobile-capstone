enum LevelStatus { completed, active, locked }

class LevelItem {
  const LevelItem({
    required this.levelNumber,
    required this.title,
    required this.subtitle,
    required this.status,
    required this.promptId,
    required this.xRatio,
    required this.yRatio,
    this.highStars = 0,
  });

  final int levelNumber;
  final String title;
  final String subtitle;
  final LevelStatus status;
  final String promptId;
  final double xRatio;
  final double yRatio;
  final int highStars;

  LevelItem copyWith({
    int? levelNumber,
    String? title,
    String? subtitle,
    LevelStatus? status,
    String? promptId,
    double? xRatio,
    double? yRatio,
    int? highStars,
  }) {
    return LevelItem(
      levelNumber: levelNumber ?? this.levelNumber,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      status: status ?? this.status,
      promptId: promptId ?? this.promptId,
      xRatio: xRatio ?? this.xRatio,
      yRatio: yRatio ?? this.yRatio,
      highStars: highStars ?? this.highStars,
    );
  }
}
