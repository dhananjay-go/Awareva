enum TopicStatus {
  notStarted,
  inProgress,
  completed,
}

abstract final class ProgressUtils {
  /// Returns the quiz percentage (0-100) rounded to the nearest integer.
  static int getQuizPercentage(int correct, int total) {
    if (total <= 0) return 0;
    final clamped = correct.clamp(0, total);
    return ((clamped / total) * 100).round();
  }

  /// Formats a quiz score as "correct/total (XX%)".
  static String formatScore(int correct, int total) {
    final pct = getQuizPercentage(correct, total);
    return '$correct/$total ($pct%)';
  }

  /// Determines the [TopicStatus] for a topic given completion and quiz score.
  static TopicStatus getTopicStatus({
    required String topicId,
    required List<String> completedTopicIds,
    required Map<String, int> quizScores,
  }) {
    if (completedTopicIds.contains(topicId)) {
      return TopicStatus.completed;
    }
    if (quizScores.containsKey(topicId)) {
      return TopicStatus.inProgress;
    }
    return TopicStatus.notStarted;
  }

  /// Returns a human-readable label for a [TopicStatus].
  static String topicStatusLabel(TopicStatus status) {
    return switch (status) {
      TopicStatus.notStarted => 'Not Started',
      TopicStatus.inProgress => 'In Progress',
      TopicStatus.completed => 'Completed',
    };
  }

  /// Formats a [DateTime] as a concise date string (YYYY-MM-DD).
  static String formatDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Returns true if [lastActiveDate] is on the same calendar day as [now].
  static bool isActiveToday(DateTime? lastActiveDate, {DateTime? now}) {
    if (lastActiveDate == null) return false;
    final reference = now ?? DateTime.now();
    return lastActiveDate.year == reference.year &&
        lastActiveDate.month == reference.month &&
        lastActiveDate.day == reference.day;
  }
}
