import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_profile.dart';

class AuthService extends ChangeNotifier {
  static const _sessionKey = 'awareva_user_session';
  static const _isLoggedInKey = 'awareva_is_logged_in';

  static final UserProfile sampleAccount = UserProfile(
    id: 'sample_user_001',
    displayName: 'Alex Rivera',
    points: 120,
    streakDays: 3,
    completedTopicIds: const ['topic_1'],
    quizScores: const {'topic_1': 80},
    lastActiveDate: DateTime(2026, 12, 31),
  );

  UserProfile? _currentUser;
  bool _isLoggedIn = false;

  UserProfile? get currentUser => _currentUser;
  bool get isLoggedIn => _isLoggedIn;

  Future<void> loadSession() async {
    final prefs = await SharedPreferences.getInstance();
    final loggedIn = prefs.getBool(_isLoggedInKey) ?? false;
    if (!loggedIn) {
      _isLoggedIn = false;
      _currentUser = null;
      notifyListeners();
      return;
    }

    final rawProfile = prefs.getString(_sessionKey);
    if (rawProfile != null && rawProfile.isNotEmpty) {
      final decoded = jsonDecode(rawProfile) as Map<String, dynamic>;
      _currentUser = UserProfile.fromJson(decoded);
    } else {
      _currentUser = sampleAccount;
    }
    _isLoggedIn = true;
    notifyListeners();
  }

  Future<void> signInWithSampleAccount() async {
    final prefs = await SharedPreferences.getInstance();
    _currentUser = sampleAccount;
    _isLoggedIn = true;
    await prefs.setBool(_isLoggedInKey, true);
    await prefs.setString(_sessionKey, jsonEncode(_currentUser!.toJson()));
    notifyListeners();
  }

  Future<void> saveProfile(UserProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    _currentUser = profile;
    if (_isLoggedIn) {
      await prefs.setString(_sessionKey, jsonEncode(profile.toJson()));
    }
    notifyListeners();
  }

  Future<void> signOut() async {
    final prefs = await SharedPreferences.getInstance();
    _isLoggedIn = false;
    _currentUser = null;
    await prefs.setBool(_isLoggedInKey, false);
    await prefs.remove(_sessionKey);
    notifyListeners();
  }
}
