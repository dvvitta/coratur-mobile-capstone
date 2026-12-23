class ExploreActivity {
  const ExploreActivity({
    required this.key,
    required this.title,
    required this.description,
  });

  final String key;
  final String title;
  final String description;
}

class ExploreQuestion {
  const ExploreQuestion({
    required this.id,
    required this.activityType,
    required this.prompt,
    required this.options,
    this.imageUrl,
    this.difficulty,
  });

  final String id;
  final String activityType;
  final String prompt;
  final List<ExploreOption> options;
  final String? imageUrl;
  final String? difficulty;
}

class ExploreOption {
  const ExploreOption({required this.key, required this.label});

  final String key;
  final String label;
}

class ExploreAttemptResult {
  const ExploreAttemptResult({
    required this.attemptId,
    required this.isCorrect,
    required this.feedback,
    required this.pointsAwarded,
    this.correctAnswerLabel,
  });

  final String attemptId;
  final bool isCorrect;
  final String feedback;
  final int pointsAwarded;
  final String? correctAnswerLabel;
}

abstract interface class ExploreRepository {
  Future<List<ExploreActivity>> fetchActivities();
  Future<List<ExploreQuestion>> fetchQuestions({
    required String activityType,
    int limit = 25,
  });
  Future<ExploreAttemptResult> submitAttempt({
    required String questionId,
    required String answer,
  });
  Future<List<ExploreStageProgress>> fetchStageProgress();
}

class ExploreStageProgress {
  const ExploreStageProgress({
    required this.questionId,
    required this.activityType,
    required this.prompt,
    required this.completedCount,
  });

  final String questionId;
  final String activityType;
  final String prompt;
  final int completedCount;
}
