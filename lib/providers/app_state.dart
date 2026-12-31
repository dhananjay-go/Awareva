import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_profile.dart';
import '../services/auth_service.dart';

class AppState extends ChangeNotifier {
  static const _bookmarksKey = 'awareva_bookmarks';
  static const _bestScoresKey = 'awareva_best_scores';

  final AuthService _authService = AuthService();

  Set<String> _bookmarks = {};
  Map<String, int> _bestScores = {};
  bool _isInitialized = false;

  Set<String> get bookmarks => Set.unmodifiable(_bookmarks);
  Map<String, int> get bestScores => Map.unmodifiable(_bestScores);
  UserProfile? get currentUser => _authService.currentUser;
  bool get isLoggedIn => _authService.isLoggedIn;
  bool get isInitialized => _isInitialized;

  bool isBookmarked(String topicId) => _bookmarks.contains(topicId);

  int? bestScoreFor(String topicId) => _bestScores[topicId];

  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    await _authService.loadSession();

    final savedBookmarks = prefs.getStringList(_bookmarksKey) ?? const [];
    _bookmarks = savedBookmarks.toSet();

    final rawScores = prefs.getString(_bestScoresKey);
    if (rawScores != null && rawScores.isNotEmpty) {
      final decoded = jsonDecode(rawScores) as Map<String, dynamic>;
      _bestScores = decoded.map((key, value) => MapEntry(key, value as int));
    }

    _isInitialized = true;
    notifyListeners();
  }

  Future<void> login() async {
    await _authService.signInWithSampleAccount();
    notifyListeners();
  }

  Future<void> logout() async {
    await _authService.signOut();
    notifyListeners();
  }

  Future<void> toggleBookmark(String topicId) async {
    if (_bookmarks.contains(topicId)) {
      _bookmarks.remove(topicId);
    } else {
      _bookmarks.add(topicId);
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_bookmarksKey, _bookmarks.toList());
    notifyListeners();
  }

  Future<void> recordQuizScore(String topicId, int percentageScore) async {
    final existing = _bestScores[topicId];
    if (existing == null || percentageScore > existing) {
      _bestScores[topicId] = percentageScore;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_bestScoresKey, jsonEncode(_bestScores));
    }

    final user = _authService.currentUser;
    if (user != null) {
      final updatedCompleted = List<String>.from(user.completedTopicIds);
      if (!updatedCompleted.contains(topicId)) {
        updatedCompleted.add(topicId);
      }
      final updatedScores = Map<String, int>.from(user.quizScores);
      final userBest = updatedScores[topicId];
      if (userBest == null || percentageScore > userBest) {
        updatedScores[topicId] = percentageScore;
      }

      await _authService.saveProfile(
        user.copyWith(
          completedTopicIds: updatedCompleted,
          quizScores: updatedScores,
          points: user.points + 10,
          lastActiveDate: DateTime.now(),
        ),
      );
    }

    notifyListeners();
  }
}
