import 'package:flutter/foundation.dart';

/// Lightweight in-memory app state for bookmarks and quiz high scores.
///
/// Topic ids are `String`s to match `Topic.id` and `QuizQuestion.topicID`.
/// Listeners are notified only when the state actually changes.
class AppState extends ChangeNotifier {
  /// Ids of topics the user has bookmarked.
  final Set<String> bookmarkedTopicIds = <String>{};

  /// Highest score achieved per topic id.
  final Map<String, int> bestScores = <String, int>{};

  /// Adds [id] to the bookmarks, or removes it if it is already bookmarked.
  void toggleBookmark(String id) {
    if (!bookmarkedTopicIds.add(id)) {
      bookmarkedTopicIds.remove(id);
    }
    notifyListeners();
  }

  /// Whether the topic with [id] is currently bookmarked.
  bool isBookmarked(String id) => bookmarkedTopicIds.contains(id);

  /// Stores [score] as the best score for [topicId] if it beats the previous
  /// best (or if there is no score yet).
  void setBestScore(String topicId, int score) {
    if (score < 0) return;
    final previous = bestScores[topicId];
    if (previous == null || score > previous) {
      bestScores[topicId] = score;
      notifyListeners();
    }
  }

  /// The best score for [topicId], or `0` if the topic has not been attempted.
  int getBestScore(String topicId) => bestScores[topicId] ?? 0;
}
