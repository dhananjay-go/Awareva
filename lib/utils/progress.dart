import '../models/quiz_questions.dart';
import '../state/app_state.dart';

/// Topic status when the topic has no quiz questions yet.
const String topicStatusNoQuiz = 'No Quiz';

/// Topic status when the user has no score above zero for the topic.
const String topicStatusNotStarted = 'Not Started';

/// Topic status when the user has started the quiz but not aced it yet.
const String topicStatusInProgress = 'In Progress';

/// Topic status when the user has answered every question correctly.
const String topicStatusCompleted = 'Completed';

/// Returns [score] as a whole-number percentage of [total], between 0 and 100.
///
/// Returns `0` when [total] is zero or negative. Scores below zero count as
/// zero and scores above [total] are capped at [total].
int getQuizPercentage(int score, int total) {
  if (total <= 0) return 0;
  final safeScore = score.clamp(0, total);
  return ((safeScore * 100) / total).round();
}

/// Formats [score] and [total] for display, for example `'3/5'`.
///
/// A negative [total] is treated as zero, a negative [score] as zero, and a
/// score above [total] is capped at [total].
String formatScore(int score, int total) {
  final safeTotal = total < 0 ? 0 : total;
  final safeScore = score.clamp(0, safeTotal);
  return '$safeScore/$safeTotal';
}

/// Returns the number of questions in [quizzes] that belong to [topicId].
int getTopicQuestionCount(String topicId, List<QuizQuestion> quizzes) {
  return quizzes.where((quiz) => quiz.topicID == topicId).length;
}

/// Returns the best score recorded for [topicId], or `null` when the topic's
/// quiz has not been completed yet.
int? getTopicBestScore(String topicId, AppState state) {
  if (!state.bestScores.containsKey(topicId)) return null;
  return state.getBestScore(topicId);
}

/// Returns a progress status for [topicId] built from [state] and [quizzes].
///
/// Only questions in [quizzes] whose `topicID` matches [topicId] are counted.
/// The returned value is one of [topicStatusNoQuiz], [topicStatusNotStarted],
/// [topicStatusInProgress] or [topicStatusCompleted]. Bookmarks do not affect
/// the status, and neither [state] nor [quizzes] is modified.
String getTopicStatus(
  String topicId,
  AppState state,
  List<QuizQuestion> quizzes,
) {
  final total = getTopicQuestionCount(topicId, quizzes);
  if (total == 0) return topicStatusNoQuiz;

  final best = state.getBestScore(topicId);
  if (best <= 0) return topicStatusNotStarted;
  if (best >= total) return topicStatusCompleted;
  return topicStatusInProgress;
}
