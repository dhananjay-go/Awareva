import 'package:awareva_app/state/app_state.dart';
import 'package:awareva_app/utils/storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AppStorage & AppState persistence', () {
    test('handles missing data gracefully', () async {
      SharedPreferences.setMockInitialValues({});
      final state = AppState();
      await state.loadFromStorage();

      expect(state.bookmarkedTopicIds, isEmpty);
      expect(state.bestScores, isEmpty);
    });

    test('handles corrupt data gracefully', () async {
      SharedPreferences.setMockInitialValues({
        AppStorage.bookmarksKey: ['abc', '2', 'not-an-int'],
        AppStorage.scoresKey: '{corrupt-json',
      });

      final state = AppState();
      await state.loadFromStorage();

      expect(state.bookmarkedTopicIds, {2});
      expect(state.bestScores, isEmpty);
    });

    test('saves bookmarks and best scores on change and reloads them', () async {
      SharedPreferences.setMockInitialValues({});
      final state = AppState();
      await state.loadFromStorage();

      state.toggleBookmark(1);
      state.toggleBookmark(3);
      state.setBestScore(1, 4);
      state.setBestScore(1, 2); // lower score should not overwrite best

      // Allow unawaited async writes to settle
      await Future<void>.delayed(Duration.zero);

      final reloaded = AppState();
      await reloaded.loadFromStorage();

      expect(reloaded.isBookmarked(1), isTrue);
      expect(reloaded.isBookmarked(3), isTrue);
      expect(reloaded.getBestScore(1), 4);
    });
  });
}
