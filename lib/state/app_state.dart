import 'dart:async';

import 'package:flutter/foundation.dart';

import '../utils/storage.dart';

/// Holds application-wide state for bookmarked topics and quiz best scores.
class AppState extends ChangeNotifier {
  final Set<int> _bookmarkedTopicIds = <int>{};
  final Map<int, int> _bestScores = <int, int>{};
  int _currentTopicId = 0;

  Set<int> get bookmarkedTopicIds => Set<int>.unmodifiable(_bookmarkedTopicIds);

  Map<int, int> get bestScores => Map<int, int>.unmodifiable(_bestScores);

  int get currentTopicId => _currentTopicId;

  set currentTopicId(int id) {
    if (_currentTopicId == id) return;
    _currentTopicId = id;
    notifyListeners();
  }

  /// Loads persisted bookmarks and best scores on app startup.
  Future<void> loadFromStorage() async {
    final data = await AppStorage.loadAllSafely();
    final bookmarks = data.bookmarks;
    if (bookmarks != null) {
      _bookmarkedTopicIds
        ..clear()
        ..addAll(bookmarks);
    }
    final scores = data.scores;
    if (scores != null) {
      _bestScores
        ..clear()
        ..addAll(scores);
    }
    notifyListeners();
  }

  /// Toggles the bookmark status for [id], saves to storage, and notifies listeners.
  void toggleBookmark(int id) {
    if (!_bookmarkedTopicIds.add(id)) {
      _bookmarkedTopicIds.remove(id);
    }
    unawaited(AppStorage.saveBookmarks(_bookmarkedTopicIds));
    notifyListeners();
  }

  /// Returns whether topic [id] is currently bookmarked.
  bool isBookmarked(int id) => _bookmarkedTopicIds.contains(id);

  /// Updates the best score for [topicId] if [score] is higher than the current best.
  void setBestScore(int topicId, int score) {
    final existing = _bestScores[topicId];
    if (existing == null || score > existing) {
      _bestScores[topicId] = score;
      unawaited(AppStorage.saveScores(_bestScores));
      notifyListeners();
    }
  }

  /// Returns the best recorded score for [topicId], or `null` if not yet attempted.
  int? getBestScore(int topicId) => _bestScores[topicId];
}
