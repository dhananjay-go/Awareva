import '../data/sample_topics.dart';
import '../models/quiz_question.dart';
import '../state/app_state.dart';

/// Returns the rounded quiz score percentage (0–100).
int getQuizPercentage(int score, int total) {
  if (total <= 0 || score <= 0) {
    return 0;
  }
  if (score >= total) {
    return 100;
  }
  return ((score / total) * 100).round().clamp(0, 100);
}

/// Formats a quiz score as `score/total (percentage%)`.
String formatScore(int score, int total) {
  final safeScore = score < 0 ? 0 : score;
  final safeTotal = total < 0 ? 0 : total;
  final pct = getQuizPercentage(safeScore, safeTotal);
  return '$safeScore/$safeTotal ($pct%)';
}

/// Counts quiz questions matching [topicId] (supports numeric string IDs or sampleTopics indices).
int countTopicQuestions(int topicId, List<QuizQuestion> quizzes) {
  final directKey = topicId.toString();
  final directCount = quizzes.where((q) => q.topicId == directKey).length;
  if (directCount > 0) {
    return directCount;
  }
  if (topicId >= 0 && topicId < sampleTopics.length) {
    final slug = sampleTopics[topicId].id;
    return quizzes.where((q) => q.topicId == slug).length;
  }
  return 0;
}

/// Returns `"Completed"`, `"In Progress"`, or `"Not Started"` for [topicId].
String getTopicStatus(
  int topicId,
  AppState state,
  List<QuizQuestion> quizzes,
) {
  final bestScore = state.getBestScore(topicId);
  if (bestScore == null) {
    return 'Not Started';
  }
  final totalQuestions = countTopicQuestions(topicId, quizzes);
  if (totalQuestions > 0 && getQuizPercentage(bestScore, totalQuestions) >= 70) {
    return 'Completed';
  }
  return 'In Progress';
}
