import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Saves and loads bookmarks and best quiz scores with [SharedPreferences].
///
/// Bookmarks are stored as a string list under [bookmarksKey]. Best scores are
/// stored as a JSON object (`{topicId: score}`) under [scoresKey]. Missing or
/// corrupt data is treated as empty so the app can always start cleanly.
class AppStorage {
  const AppStorage();

  static const String bookmarksKey = 'awareva_bookmarks';
  static const String scoresKey = 'awareva_scores';

  /// Loads the bookmarked topic ids.
  ///
  /// Returns an empty set when nothing is stored, the stored value is not a
  /// list, or storage cannot be read. Non-string and blank entries are dropped.
  Future<Set<String>> loadBookmarks() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.get(bookmarksKey);
      if (raw is! List) return <String>{};
      return raw
          .whereType<String>()
          .where((id) => id.trim().isNotEmpty)
          .toSet();
    } catch (_) {
      return <String>{};
    }
  }

  /// Loads the best score per topic id.
  ///
  /// Returns an empty map when nothing is stored, the value is not valid JSON
  /// or not a JSON object, or storage cannot be read. Entries whose score is
  /// not a non-negative integer are ignored; valid entries are kept.
  Future<Map<String, int>> loadBestScores() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.get(scoresKey);
      if (raw is! String || raw.isEmpty) return <String, int>{};

      final decoded = jsonDecode(raw);
      if (decoded is! Map) return <String, int>{};

      final scores = <String, int>{};
      for (final entry in decoded.entries) {
        final key = entry.key;
        final value = entry.value;
        if (key is String &&
            key.trim().isNotEmpty &&
            value is int &&
            value >= 0) {
          scores[key] = value;
        }
      }
      return scores;
    } catch (_) {
      return <String, int>{};
    }
  }

  /// Persists [ids] as the bookmarks, replacing any previous value.
  ///
  /// Storage failures are swallowed: persistence is best-effort and the
  /// in-memory state remains usable.
  Future<void> saveBookmarks(Iterable<String> ids) async {
    final sorted = ids.where((id) => id.trim().isNotEmpty).toSet().toList()
      ..sort();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(bookmarksKey, sorted);
    } catch (_) {
      // Keep the app working even if the platform store is unavailable.
    }
  }

  /// Persists [scores] as a JSON object, replacing any previous value.
  ///
  /// Storage failures are swallowed: persistence is best-effort and the
  /// in-memory state remains usable.
  Future<void> saveBestScores(Map<String, int> scores) async {
    final clean = <String, int>{
      for (final entry in scores.entries)
        if (entry.key.trim().isNotEmpty && entry.value >= 0)
          entry.key: entry.value,
    };
    final encoded = jsonEncode(clean);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(scoresKey, encoded);
    } catch (_) {
      // Keep the app working even if the platform store is unavailable.
    }
  }
}
