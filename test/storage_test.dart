import 'dart:convert';

import 'package:awareva_app/state/app_state.dart';
import 'package:awareva_app/utils/storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('AppStorage', () {
    test('saves and loads bookmarks and best scores', () async {
      const storage = AppStorage();

      await storage.saveBookmarks(<String>{'traffic-rules', 'online-rights'});
      await storage.saveBestScores(<String, int>{
        'traffic-rules': 4,
        'online-rights': 3,
      });

      expect(await storage.loadBookmarks(), <String>{
        'traffic-rules',
        'online-rights',
      });
      expect(await storage.loadBestScores(), <String, int>{
        'traffic-rules': 4,
        'online-rights': 3,
      });
    });

    test('uses the expected storage keys', () async {
      const storage = AppStorage();
      await storage.saveBookmarks(<String>{'consumer-protection'});
      await storage.saveBestScores(<String, int>{'consumer-protection': 2});

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.containsKey('awareva_bookmarks'), isTrue);
      expect(prefs.containsKey('awareva_scores'), isTrue);
    });

    test('returns empty data when nothing is stored', () async {
      const storage = AppStorage();
      expect(await storage.loadBookmarks(), isEmpty);
      expect(await storage.loadBestScores(), isEmpty);
    });

    test('handles corrupt stored values gracefully', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'awareva_bookmarks': 'not a list',
        'awareva_scores': '{not valid json',
      });
      const storage = AppStorage();

      expect(await storage.loadBookmarks(), isEmpty);
      expect(await storage.loadBestScores(), isEmpty);
    });

    test('drops invalid entries but keeps valid ones', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'awareva_bookmarks': <Object>['traffic-rules', 42, '', '  ', 'ok'],
        'awareva_scores': jsonEncode(<String, Object>{
          'traffic-rules': 4,
          'negative': -1,
          'text': 'three',
          'fraction': 1.5,
          '  ': 2,
        }),
      });
      const storage = AppStorage();

      expect(await storage.loadBookmarks(), <String>{'traffic-rules', 'ok'});
      expect(await storage.loadBestScores(), <String, int>{'traffic-rules': 4});
    });
  });

  group('AppState persistence', () {
    test('loads saved state on startup', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'awareva_bookmarks': <String>['traffic-rules'],
        'awareva_scores': jsonEncode(<String, int>{'traffic-rules': 3}),
      });
      final state = AppState();

      expect(state.isLoaded, isFalse);
      await state.load();

      expect(state.isLoaded, isTrue);
      expect(state.isBookmarked('traffic-rules'), isTrue);
      expect(state.getBestScore('traffic-rules'), 3);
      expect(state.getBestScore('unknown-topic'), 0);
    });

    test('saves bookmarks and scores on every change', () async {
      final state = AppState();
      await state.load();

      await state.toggleBookmark('online-rights');
      await state.toggleBookmark('consumer-protection');
      await state.setBestScore('online-rights', 2);
      await state.setBestScore('online-rights', 4);
      await state.toggleBookmark('online-rights');

      const storage = AppStorage();
      expect(await storage.loadBookmarks(), <String>{'consumer-protection'});
      expect(await storage.loadBestScores(), <String, int>{'online-rights': 4});

      // A fresh instance restores the persisted state.
      final restored = AppState();
      await restored.load();
      expect(restored.isBookmarked('consumer-protection'), isTrue);
      expect(restored.isBookmarked('online-rights'), isFalse);
      expect(restored.getBestScore('online-rights'), 4);
    });

    test('keeps the higher score and ignores negatives', () async {
      final state = AppState();
      await state.load();

      await state.setBestScore('traffic-rules', 4);
      await state.setBestScore('traffic-rules', 2);
      await state.setBestScore('traffic-rules', -1);

      expect(state.getBestScore('traffic-rules'), 4);
      expect(await const AppStorage().loadBestScores(), <String, int>{
        'traffic-rules': 4,
      });
    });
  });
}
