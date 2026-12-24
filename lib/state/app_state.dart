import 'package:flutter/foundation.dart';

import '../utils/storage.dart';

/// App state for bookmarks and quiz high scores.
///
/// Topic ids are `String`s to match `Topic.id` and `QuizQuestion.topicID`.
/// Call [load] once at startup to restore saved data. Every change notifies
/// listeners immediately and is persisted through [AppStorage].
class AppState extends ChangeNotifier {
  AppState({AppStorage? storage}) : _storage = storage ?? const AppStorage();

  final AppStorage _storage;

  /// Ids of topics the user has bookmarked.
  final Set<String> bookmarkedTopicIds = <String>{};

  /// Highest score achieved per topic id.
  final Map<String, int> bestScores = <String, int>{};

  bool _isLoaded = false;

  /// Whether [load] has completed at least once.
  bool get isLoaded => _isLoaded;

  /// Restores bookmarks and best scores from storage.
  ///
  /// Missing or corrupt data is ignored, so this always completes and leaves
  /// the state with whatever valid data could be read (possibly nothing).
  Future<void> load() async {
    final bookmarks = await _storage.loadBookmarks();
    final scores = await _storage.loadBestScores();
    bookmarkedTopicIds
      ..clear()
      ..addAll(bookmarks);
    bestScores
      ..clear()
      ..addAll(scores);
    _isLoaded = true;
    notifyListeners();
  }

  /// Adds [id] to the bookmarks, or removes it if it is already bookmarked,
  /// then saves the updated set.
  Future<void> toggleBookmark(String id) async {
    if (!bookmarkedTopicIds.add(id)) {
      bookmarkedTopicIds.remove(id);
    }
    notifyListeners();
    await _storage.saveBookmarks(bookmarkedTopicIds);
  }

  /// Whether the topic with [id] is currently bookmarked.
  bool isBookmarked(String id) => bookmarkedTopicIds.contains(id);

  /// Stores [score] as the best score for [topicId] if it beats the previous
  /// best (or if there is no score yet), then saves the updated scores.
  /// Negative scores are ignored.
  Future<void> setBestScore(String topicId, int score) async {
    if (score < 0) return;
    final previous = bestScores[topicId];
    if (previous != null && score <= previous) return;
    bestScores[topicId] = score;
    notifyListeners();
    await _storage.saveBestScores(bestScores);
  }

  /// The best score for [topicId], or `0` if the topic has not been attempted.
  int getBestScore(String topicId) => bestScores[topicId] ?? 0;
}
