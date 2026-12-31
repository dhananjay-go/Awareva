import 'package:flutter/foundation.dart';

import '../models/user_profile.dart';
import '../services/auth_service.dart';
import '../services/local_storage_service.dart';

class AppState extends ChangeNotifier {
  final AuthService _authService = AuthService();
  final LocalStorageService _storage = LocalStorageService();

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
    await _authService.loadSession();
    _bookmarks = await _storage.loadBookmarks();
    _bestScores = await _storage.loadScores();

    _isInitialized = true;
    notifyListeners();
  }

  Future<void> login() async {
    await _authService.signInWithSampleAccount();
    final user = _authService.currentUser;
    if (user != null) {
      await _storage.saveSession(user);
    }
    notifyListeners();
  }

  Future<void> logout() async {
    await _authService.signOut();
    await _storage.clearSession();
    notifyListeners();
  }

  Future<void> toggleBookmark(String topicId) async {
    if (_bookmarks.contains(topicId)) {
      _bookmarks.remove(topicId);
    } else {
      _bookmarks.add(topicId);
    }
    await _storage.saveBookmarks(_bookmarks);
    notifyListeners();
  }

  Future<void> recordQuizScore(String topicId, int percentageScore) async {
    final existing = _bestScores[topicId];
    if (existing == null || percentageScore > existing) {
      _bestScores[topicId] = percentageScore;
      await _storage.saveScores(_bestScores);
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

      final updatedUser = user.copyWith(
        completedTopicIds: updatedCompleted,
        quizScores: updatedScores,
        points: user.points + 10,
        lastActiveDate: DateTime.now(),
      );
      await _authService.saveProfile(updatedUser);
      await _storage.saveSession(updatedUser);
    }

    notifyListeners();
  }
}
