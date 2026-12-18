import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Persists Awareva bookmarks and quiz best scores using [SharedPreferences].
class AppStorage {
  AppStorage._();

  static const String bookmarksKey = 'awareva_bookmarks';
  static const String scoresKey = 'awareva_scores';

  static Future<void> _writeQueue = Future<void>.value();

  static Future<void> _enqueueWrite(Future<void> Function() task) {
    final result = _writeQueue.then((_) => task());
    _writeQueue = result.then<void>(
      (_) {},
      onError: (Object error, StackTrace stackTrace) {},
    );
    return result;
  }

  /// Saves the set of bookmarked topic IDs under [bookmarksKey].
  static Future<void> saveBookmarks(Set<int> bookmarkIds) {
    final encoded = bookmarkIds.map((id) => id.toString()).toList();
    return _enqueueWrite(() async {
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setStringList(bookmarksKey, encoded);
      } catch (_) {
        // Ignore storage write failures gracefully.
      }
    });
  }

  /// Loads bookmarked topic IDs from [bookmarksKey], ignoring corrupt entries.
  static Future<Set<int>> loadBookmarks() async {
    await _writeQueue;
    return await _tryLoadBookmarks() ?? <int>{};
  }

  static Future<Set<int>?> _tryLoadBookmarks() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final rawList = prefs.getStringList(bookmarksKey);
      if (rawList == null) return <int>{};

      final result = <int>{};
      for (final item in rawList) {
        final parsed = int.tryParse(item);
        if (parsed != null) {
          result.add(parsed);
        }
      }
      return result;
    } catch (_) {
      return null;
    }
  }

  /// Saves the map of topicId -> bestScore under [scoresKey].
  static Future<void> saveScores(Map<int, int> scores) {
    final stringMap = scores.map((k, v) => MapEntry(k.toString(), v));
    return _enqueueWrite(() async {
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(scoresKey, jsonEncode(stringMap));
      } catch (_) {
        // Ignore storage write failures gracefully.
      }
    });
  }

  /// Loads best scores from [scoresKey], returning an empty map if missing or corrupt.
  static Future<Map<int, int>> loadScores() async {
    await _writeQueue;
    return await _tryLoadScores() ?? <int, int>{};
  }

  static Future<Map<int, int>?> _tryLoadScores() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(scoresKey);
      if (raw == null || raw.isEmpty) return <int, int>{};

      final decoded = jsonDecode(raw);
      if (decoded is! Map) return <int, int>{};

      final result = <int, int>{};
      decoded.forEach((key, value) {
        final topicId = int.tryParse(key.toString());
        final score = value is int ? value : int.tryParse(value.toString());
        if (topicId != null && score != null && score >= 0) {
          result[topicId] = score;
        }
      });
      return result;
    } catch (_) {
      return null;
    }
  }

  /// Convenience helper to load both bookmarks and scores in parallel.
  static Future<({Set<int> bookmarks, Map<int, int> scores})> loadAll() async {
    final results = await Future.wait([loadBookmarks(), loadScores()]);
    return (
      bookmarks: results[0] as Set<int>,
      scores: results[1] as Map<int, int>,
    );
  }

  /// Loads both stores, returning `null` for any store whose read failed.
  static Future<({Set<int>? bookmarks, Map<int, int>? scores})>
  loadAllSafely() async {
    await _writeQueue;
    final results = await Future.wait([_tryLoadBookmarks(), _tryLoadScores()]);
    return (
      bookmarks: results[0] as Set<int>?,
      scores: results[1] as Map<int, int>?,
    );
  }
}
