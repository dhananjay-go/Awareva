import 'dart:convert';

import 'package:awareva_app/main.dart';
import 'package:awareva_app/screens/quiz_screen.dart';
import 'package:awareva_app/screens/reference_screen.dart';
import 'package:awareva_app/screens/topic_detail_screen.dart';
import 'package:awareva_app/screens/topic_list_screen.dart';
import 'package:awareva_app/screens/welcome_screen.dart';
import 'package:awareva_app/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _useTallSurface(WidgetTester tester) async {
  await tester.binding.setSurfaceSize(const Size(800, 2600));
  addTearDown(() => tester.binding.setSurfaceSize(null));
}

Future<void> _openFirstTopic(WidgetTester tester) async {
  await _useTallSurface(tester);
  await tester.pumpWidget(const MyApp());
  await tester.pumpAndSettle();
  await tester.tap(find.text('Explore Topics'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Workspace Safety'));
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  testWidgets('WelcomeScreen shows brand, tagline, emblem and button', (
    WidgetTester tester,
  ) async {
    var exploreTaps = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: WelcomeScreen(onExplore: () => exploreTaps++),
      ),
    );

    expect(find.text('AwareVA'), findsOneWidget);
    expect(find.text('Know your rights. Learn safety.'), findsOneWidget);
    expect(find.byIcon(Icons.shield_rounded), findsOneWidget);
    expect(find.byIcon(Icons.balance_rounded), findsOneWidget);
    expect(find.text('Explore Topics'), findsOneWidget);

    await tester.tap(find.text('Explore Topics'));
    await tester.pump();
    expect(exploreTaps, 1);
  });

  testWidgets('WelcomeScreen uses the app theme colours', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const WelcomeScreen()),
    );

    final context = tester.element(find.byType(WelcomeScreen));
    final theme = Theme.of(context);
    expect(theme.colorScheme.primary, AppColors.primary);
    expect(theme.scaffoldBackgroundColor, AppColors.background);

    final title = tester.widget<Text>(find.text('AwareVA'));
    expect(title.style?.color, AppColors.primary);
  });

  testWidgets('MyApp renders the welcome screen', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.byType(WelcomeScreen), findsOneWidget);
    expect(find.text('AwareVA'), findsOneWidget);
    expect(find.text('Know your rights. Learn safety.'), findsOneWidget);
    expect(find.text('Explore Topics'), findsOneWidget);
  });

  testWidgets('Explore Topics button opens the topic list screen', (
    WidgetTester tester,
  ) async {
    await _useTallSurface(tester);
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Explore Topics'));
    await tester.pumpAndSettle();

    expect(find.byType(TopicListScreen), findsOneWidget);
    expect(find.byType(WelcomeScreen), findsNothing);
    expect(find.text('Not Started'), findsWidgets);
    expect(find.text('Workspace Safety'), findsOneWidget);
  });

  testWidgets('tapping a topic card opens the topic detail screen', (
    WidgetTester tester,
  ) async {
    await _useTallSurface(tester);
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Explore Topics'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Workspace Safety'));
    await tester.pumpAndSettle();

    expect(find.byType(TopicDetailScreen), findsOneWidget);
    expect(find.text('Explanation'), findsOneWidget);
    expect(find.text('Examples'), findsOneWidget);
    expect(find.text('Key Points'), findsOneWidget);
    expect(find.text('Law References'), findsOneWidget);
    expect(find.text('Test your knowledge'), findsOneWidget);
    expect(find.text('Quick Reference'), findsOneWidget);
  });

  testWidgets('Test your knowledge opens the quiz and back returns through '
      'the stack', (WidgetTester tester) async {
    await _openFirstTopic(tester);
    expect(find.byType(TopicDetailScreen), findsOneWidget);

    await tester.ensureVisible(find.text('Test your knowledge'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Test your knowledge'));
    await tester.pumpAndSettle();

    expect(find.byType(QuizScreen), findsOneWidget);
    expect(find.text('Question 1 of 1'), findsOneWidget);
    expect(find.byType(BackButton), findsOneWidget);

    // Quiz -> Detail.
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byType(TopicDetailScreen), findsOneWidget);
    expect(find.byType(QuizScreen), findsNothing);

    // Detail -> Topic list.
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byType(TopicListScreen), findsOneWidget);
    expect(find.byType(TopicDetailScreen), findsNothing);

    // Topic list -> Welcome.
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byType(WelcomeScreen), findsOneWidget);
    expect(find.byType(TopicListScreen), findsNothing);
  });

  testWidgets('Quick Reference opens the reference screen and back returns '
      'to the topic', (WidgetTester tester) async {
    await _openFirstTopic(tester);

    await tester.ensureVisible(find.text('Quick Reference'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Quick Reference'));
    await tester.pumpAndSettle();

    expect(find.byType(ReferenceScreen), findsOneWidget);
    expect(find.text('Quick Reference'), findsOneWidget);
    expect(find.text('Key Points'), findsOneWidget);
    expect(find.text('Law References'), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    expect(find.byType(TopicDetailScreen), findsOneWidget);
    expect(find.byType(ReferenceScreen), findsNothing);
  });

  testWidgets('bookmark star stays in sync between the topic list and detail', (
    WidgetTester tester,
  ) async {
    await _useTallSurface(tester);
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Explore Topics'));
    await tester.pumpAndSettle();

    // Bookmark the Workspace Safety card from the list.
    final workspaceCard = find.ancestor(
      of: find.text('Workspace Safety'),
      matching: find.byType(Card),
    );
    final bookmarkButton = find.descendant(
      of: workspaceCard,
      matching: find.byTooltip('Bookmark topic'),
    );
    expect(find.byIcon(Icons.star_rounded), findsNothing);
    expect(bookmarkButton, findsOneWidget);
    await tester.tap(bookmarkButton);
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.star_rounded), findsOneWidget);

    // The detail screen shows the same topic as bookmarked.
    await tester.tap(find.text('Workspace Safety'));
    await tester.pumpAndSettle();
    expect(find.byType(TopicDetailScreen), findsOneWidget);
    expect(find.byTooltip('Remove bookmark'), findsOneWidget);
    expect(find.byIcon(Icons.star_rounded), findsOneWidget);

    // Removing the bookmark from the detail app bar updates the shared state.
    await tester.tap(find.byTooltip('Remove bookmark'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Bookmark topic'), findsOneWidget);
    expect(find.byIcon(Icons.star_rounded), findsNothing);

    // Back on the list, the card is no longer marked with a filled star.
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byType(TopicListScreen), findsOneWidget);
    expect(find.byIcon(Icons.star_rounded), findsNothing);
    expect(find.byTooltip('Remove bookmark'), findsNothing);
    expect(find.byTooltip('Bookmark topic'), findsWidgets);
  });

  testWidgets('loads saved bookmarks and scores before showing the UI', (
    WidgetTester tester,
  ) async {
    await _useTallSurface(tester);
    SharedPreferences.setMockInitialValues(<String, Object>{
      'awareva_bookmarks': <String>['traffic-rules'],
      'awareva_scores': jsonEncode(<String, int>{'workspace-safety': 1}),
    });

    await tester.pumpWidget(const MyApp());

    // Saved state is loaded before the welcome screen is shown.
    expect(find.byKey(const ValueKey('app-loading')), findsOneWidget);
    expect(find.byType(WelcomeScreen), findsNothing);

    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('app-loading')), findsNothing);
    expect(find.byType(WelcomeScreen), findsOneWidget);

    await tester.tap(find.text('Explore Topics'));
    await tester.pumpAndSettle();

    expect(find.byType(TopicListScreen), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('summary-bookmarked')),
        matching: find.text('1'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('summary-completed')),
        matching: find.text('1'),
      ),
      findsOneWidget,
    );
    expect(find.text('1 of 6 topics completed'), findsOneWidget);
    expect(find.byIcon(Icons.star_rounded), findsOneWidget);
    expect(find.text('Completed'), findsWidgets);
  });

  testWidgets(
    'full flow persists bookmarks and quiz scores across app restarts',
    (WidgetTester tester) async {
      await _useTallSurface(tester);
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Explore Topics'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Workspace Safety'));
      await tester.pumpAndSettle();

      // Bookmark from the detail app bar.
      await tester.tap(find.byTooltip('Bookmark topic'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Remove bookmark'), findsOneWidget);

      // Take the quiz and answer correctly.
      await tester.ensureVisible(find.text('Test your knowledge'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Test your knowledge'));
      await tester.pumpAndSettle();
      expect(find.byType(QuizScreen), findsOneWidget);
      expect(find.text('Question 1 of 1'), findsOneWidget);

      await tester.tap(
        find.textContaining('Report it through the workplace safety'),
      );
      await tester.pump();
      expect(find.text('Correct!'), findsOneWidget);

      await tester.tap(find.text('See Results'));
      await tester.pumpAndSettle();
      expect(find.text('Quiz Complete'), findsOneWidget);
      expect(find.text('1/1'), findsOneWidget);

      await tester.tap(find.text('Back to Topic'));
      await tester.pumpAndSettle();
      expect(find.byType(TopicDetailScreen), findsOneWidget);
      expect(find.text('Best score: 1/1'), findsOneWidget);
      expect(find.text('Completed'), findsOneWidget);

      // The list reflects the updated bookmark and completion state.
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.byType(TopicListScreen), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('summary-bookmarked')),
          matching: find.text('1'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('summary-completed')),
          matching: find.text('1'),
        ),
        findsOneWidget,
      );
      expect(find.text('1 of 6 topics completed'), findsOneWidget);
      expect(find.byIcon(Icons.star_rounded), findsOneWidget);

      // Both changes are persisted to SharedPreferences.
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getStringList('awareva_bookmarks'), <String>[
        'workspace-safety',
      ]);
      expect(jsonDecode(prefs.getString('awareva_scores')!), <String, dynamic>{
        'workspace-safety': 1,
      });

      // Restart the app: a fresh AppState restores the saved state.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();
      await tester.tap(find.text('Explore Topics'));
      await tester.pumpAndSettle();

      expect(find.byType(TopicListScreen), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('summary-bookmarked')),
          matching: find.text('1'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('summary-completed')),
          matching: find.text('1'),
        ),
        findsOneWidget,
      );
      expect(find.text('1 of 6 topics completed'), findsOneWidget);
      expect(find.byIcon(Icons.star_rounded), findsOneWidget);
    },
  );
}
