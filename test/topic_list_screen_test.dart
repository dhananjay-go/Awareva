import 'package:awareva_app/data/sample_quizzes.dart';
import 'package:awareva_app/data/sample_topics.dart';
import 'package:awareva_app/models/quiz_questions.dart';
import 'package:awareva_app/models/topic.dart';
import 'package:awareva_app/screens/topic_list_screen.dart';
import 'package:awareva_app/state/app_state.dart';
import 'package:awareva_app/theme/app_theme.dart';
import 'package:awareva_app/utils/progress.dart';
import 'package:awareva_app/utils/storage.dart';
import 'package:awareva_app/widgets/bookmark_star.dart';
import 'package:awareva_app/widgets/progress_indicators.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Extra questions so some topics have more than one question, which makes
/// both "In Progress" (partial) and "Completed" (perfect) reachable.
const List<QuizQuestion> _extraQuizzes = <QuizQuestion>[
  QuizQuestion(
    id: 'workspace-safety-extra-1',
    topicID: 'workspace-safety',
    question: 'Extra workspace question 1?',
    options: <String>['A', 'B', 'C', 'D'],
    correctIndex: 0,
    explanation: 'Explanation.',
  ),
  QuizQuestion(
    id: 'workspace-safety-extra-2',
    topicID: 'workspace-safety',
    question: 'Extra workspace question 2?',
    options: <String>['A', 'B', 'C', 'D'],
    correctIndex: 1,
    explanation: 'Explanation.',
  ),
  QuizQuestion(
    id: 'online-rights-extra-1',
    topicID: 'online-rights',
    question: 'Extra online rights question?',
    options: <String>['A', 'B', 'C', 'D'],
    correctIndex: 2,
    explanation: 'Explanation.',
  ),
];

final List<QuizQuestion> _allQuizzes = <QuizQuestion>[
  ...sampleQuizQuestions,
  ..._extraQuizzes,
];

class _RefreshStorage extends AppStorage {
  final Set<String> bookmarks = <String>{};
  final Map<String, int> scores = <String, int>{};

  @override
  Future<Set<String>> loadBookmarks() async => Set<String>.of(bookmarks);

  @override
  Future<Map<String, int>> loadBestScores() async =>
      Map<String, int>.of(scores);

  @override
  Future<void> saveBookmarks(Iterable<String> ids) async {
    bookmarks
      ..clear()
      ..addAll(ids);
  }

  @override
  Future<void> saveBestScores(Map<String, int> bestScores) async {
    scores
      ..clear()
      ..addAll(bestScores);
  }
}

Widget _buildScreen(
  AppState state, {
  ValueChanged<Topic>? onTopicTap,
  List<Topic> topics = sampleTopics,
  Future<void> Function()? onRefresh,
}) {
  return MaterialApp(
    theme: AppTheme.light,
    home: TopicListScreen(
      appState: state,
      topics: topics,
      quizzes: _allQuizzes,
      onTopicTap: onTopicTap,
      onRefresh: onRefresh,
    ),
  );
}

Finder _summaryValue(String stat, String value) => find.descendant(
  of: find.byKey(ValueKey('summary-$stat')),
  matching: find.text(value),
);

Finder _statusFilterChip(String label) => find.descendant(
  of: find.byKey(const ValueKey('status-filter-row')),
  matching: find.widgetWithText(ChoiceChip, label),
);

Finder _categoryFilterChip(String label) => find.descendant(
  of: find.byKey(const ValueKey('category-filter-row')),
  matching: find.widgetWithText(ChoiceChip, label),
);

Finder _section(String title) => find.byKey(ValueKey('section-$title'));

Finder _sectionCount(String title, String count) =>
    find.descendant(of: _section(title), matching: find.text(count));

Finder _statusBadge(String text) => find.descendant(
  of: find.byType(TopicStatusBadge),
  matching: find.text(text),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  Future<void> useTallSurface(WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 1800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
  }

  testWidgets('renders topic cards with title, category and summary', (
    WidgetTester tester,
  ) async {
    await useTallSurface(tester);
    final state = AppState();
    await state.load();

    await tester.pumpWidget(_buildScreen(state));
    await tester.pumpAndSettle();

    expect(find.byType(ListView), findsOneWidget);
    for (final topic in sampleTopics) {
      expect(find.text(topic.title), findsOneWidget);
      // Once in the category filter chip, once on the card badge.
      expect(find.text(topic.category), findsNWidgets(2));
      expect(find.text(topic.summary), findsOneWidget);
    }
    expect(find.byIcon(Icons.star_border_rounded), findsNWidgets(6));
    expect(find.textContaining('Best score:'), findsNothing);
  });

  testWidgets('shows the correct progress badge for each topic', (
    WidgetTester tester,
  ) async {
    await useTallSurface(tester);
    final state = AppState();
    await state.load();
    // workspace-safety has 3 questions -> perfect score is Completed.
    await state.setBestScore('workspace-safety', 3);
    // online-rights has 2 questions -> 1 correct is In Progress.
    await state.setBestScore('online-rights', 1);

    await tester.pumpWidget(_buildScreen(state));
    await tester.pumpAndSettle();

    expect(_statusBadge(topicStatusCompleted), findsOneWidget);
    expect(_statusBadge(topicStatusInProgress), findsOneWidget);
    expect(_statusBadge(topicStatusNotStarted), findsNWidgets(3));
    expect(_statusBadge(topicStatusNoQuiz), findsOneWidget);
    expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
    expect(find.byIcon(Icons.timelapse_rounded), findsOneWidget);

    // Best score chips appear only for topics with a recorded score.
    expect(find.text('Best score: 3/3'), findsOneWidget);
    expect(find.text('Best score: 1/2'), findsOneWidget);
    expect(find.textContaining('Best score:'), findsNWidgets(2));

    // Completed is green, In Progress is orange and Not Started is grey.
    expect(
      tester.widget<Icon>(find.byIcon(Icons.check_circle_rounded)).color,
      AppColors.statusGreen,
    );
    expect(
      tester.widget<Icon>(find.byIcon(Icons.timelapse_rounded)).color,
      AppColors.statusOrange,
    );
    expect(
      tester
          .widget<Icon>(find.byIcon(Icons.radio_button_unchecked_rounded).first)
          .color,
      AppColors.textSecondary,
    );
  });

  testWidgets('toggles the bookmark star and persists the change', (
    WidgetTester tester,
  ) async {
    await useTallSurface(tester);
    final state = AppState();
    await state.load();

    await tester.pumpWidget(_buildScreen(state));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.star_rounded), findsNothing);
    expect(find.byTooltip('Bookmark topic'), findsNWidgets(6));

    await tester.tap(find.byTooltip('Bookmark topic').first);
    await tester.pumpAndSettle();

    expect(state.isBookmarked('consumer-protection'), isTrue);
    expect(find.byIcon(Icons.star_rounded), findsOneWidget);
    expect(await const AppStorage().loadBookmarks(), <String>{
      'consumer-protection',
    });

    await tester.tap(find.byTooltip('Remove bookmark'));
    await tester.pumpAndSettle();

    expect(state.isBookmarked('consumer-protection'), isFalse);
    expect(find.byIcon(Icons.star_rounded), findsNothing);
    expect(await const AppStorage().loadBookmarks(), isEmpty);
  });

  testWidgets('shows a filled star for a previously bookmarked topic', (
    WidgetTester tester,
  ) async {
    await useTallSurface(tester);
    SharedPreferences.setMockInitialValues(<String, Object>{
      AppStorage.bookmarksKey: <String>['traffic-rules'],
    });
    final state = AppState();
    await state.load();

    await tester.pumpWidget(_buildScreen(state));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.star_rounded), findsOneWidget);
    expect(find.byTooltip('Remove bookmark'), findsOneWidget);
  });

  testWidgets('calls onTopicTap with the tapped topic', (
    WidgetTester tester,
  ) async {
    await useTallSurface(tester);
    Topic? tapped;
    final state = AppState();
    await state.load();

    await tester.pumpWidget(
      _buildScreen(state, onTopicTap: (topic) => tapped = topic),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Workspace Safety'));
    await tester.pump();

    expect(tapped?.id, 'workspace-safety');
  });

  testWidgets('shows a friendly empty state when there are no topics', (
    WidgetTester tester,
  ) async {
    final state = AppState();
    await state.load();

    await tester.pumpWidget(_buildScreen(state, topics: const <Topic>[]));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('empty-topics')), findsOneWidget);
    expect(find.text('No topics here yet'), findsOneWidget);
    expect(
      find.text('Pull down to refresh, or check back soon for new topics.'),
      findsOneWidget,
    );
    expect(find.byType(RefreshIndicator), findsOneWidget);
    expect(find.byType(ListView), findsNothing);
    expect(find.byType(TextField), findsNothing);
    expect(find.byType(ChoiceChip), findsNothing);
  });

  testWidgets('filters topics by title, summary and category '
      'case-insensitively', (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(1200, 1800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final state = AppState();
    await state.load();

    await tester.pumpWidget(_buildScreen(state));
    await tester.pumpAndSettle();

    expect(find.byType(TextField), findsOneWidget);
    expect(find.byType(ChoiceChip), findsNWidgets(11));

    // Title match, mixed case.
    await tester.enterText(find.byType(TextField), 'tRaFfIc');
    await tester.pump();
    expect(find.text('Traffic Rules'), findsOneWidget);
    expect(find.text('Workspace Safety'), findsNothing);

    // Summary match (this phrase is not in the title or category).
    await tester.enterText(find.byType(TextField), 'PERSONAL INFORMATION');
    await tester.pump();
    expect(find.text('Online Rights'), findsOneWidget);
    expect(find.text('Traffic Rules'), findsNothing);

    // Category match only.
    await tester.enterText(find.byType(TextField), 'dIgItAl');
    await tester.pump();
    expect(find.text('Online Rights'), findsOneWidget);
    expect(find.text('Workspace Safety'), findsNothing);

    // Clearing the search restores every topic.
    await tester.tap(find.byTooltip('Clear search'));
    await tester.pump();
    expect(find.text('Workspace Safety'), findsOneWidget);
    expect(find.text('Traffic Rules'), findsOneWidget);
    expect(find.text('Online Rights'), findsOneWidget);
    expect(find.byTooltip('Clear search'), findsNothing);

    // Whitespace-only queries are treated as empty.
    await tester.enterText(find.byType(TextField), '   ');
    await tester.pump();
    expect(find.text('Workspace Safety'), findsOneWidget);
    expect(find.text('Online Rights'), findsOneWidget);
  });

  testWidgets('category chips filter topics and combine with search', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1200, 1800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final state = AppState();
    await state.load();

    await tester.pumpWidget(_buildScreen(state));
    await tester.pumpAndSettle();

    final allChip = _categoryFilterChip('All');
    final digitalChip = _categoryFilterChip('Digital & Privacy');
    final roadChip = _categoryFilterChip('Road Safety');
    expect(allChip, findsOneWidget);
    expect(digitalChip, findsOneWidget);
    expect(roadChip, findsOneWidget);
    expect(tester.widget<ChoiceChip>(allChip).selected, isTrue);
    expect(tester.widget<ChoiceChip>(digitalChip).selected, isFalse);

    await tester.tap(digitalChip);
    await tester.pump();

    expect(tester.widget<ChoiceChip>(digitalChip).selected, isTrue);
    expect(tester.widget<ChoiceChip>(allChip).selected, isFalse);
    expect(find.text('Online Rights'), findsOneWidget);
    expect(find.text('Workspace Safety'), findsNothing);

    // A search that does not match the selected category shows the empty state.
    await tester.enterText(find.byType(TextField), 'traffic');
    await tester.pump();
    expect(find.text('No topics match your search'), findsOneWidget);
    expect(find.text('Online Rights'), findsNothing);
    expect(find.text('Traffic Rules'), findsNothing);

    // Clearing the search keeps the selected category filter.
    await tester.tap(find.byTooltip('Clear search'));
    await tester.pump();
    expect(find.text('Online Rights'), findsOneWidget);
    expect(find.text('Workspace Safety'), findsNothing);
    expect(find.text('No topics match your search'), findsNothing);

    // Switching categories replaces the results.
    await tester.tap(roadChip);
    await tester.pump();
    expect(find.text('Traffic Rules'), findsOneWidget);
    expect(find.text('Online Rights'), findsNothing);

    await tester.tap(allChip);
    await tester.pump();
    expect(find.text('Workspace Safety'), findsOneWidget);
    expect(find.text('Traffic Rules'), findsOneWidget);
    expect(find.text('Online Rights'), findsOneWidget);
  });

  testWidgets('shows No topics match your search when nothing matches', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1200, 1800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final state = AppState();
    await state.load();

    await tester.pumpWidget(_buildScreen(state));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'zzzz-no-match');
    await tester.pump();

    expect(find.byKey(const ValueKey('empty-search')), findsOneWidget);
    expect(find.text('No topics match your search'), findsOneWidget);
    expect(
      find.text('Try a different keyword or clear your search.'),
      findsOneWidget,
    );
    expect(find.text('Workspace Safety'), findsNothing);
    expect(find.text('Online Rights'), findsNothing);
    // Search, category chips and status filters remain available.
    expect(find.byType(TextField), findsOneWidget);
    expect(find.byType(ChoiceChip), findsNWidgets(11));

    await tester.tap(find.byTooltip('Clear search'));
    await tester.pump();
    expect(find.text('No topics match your search'), findsNothing);
    expect(find.text('Workspace Safety'), findsOneWidget);
  });

  testWidgets('groups topics into Continue Learning, Not Started and '
      'Completed sections with counts and alphabetical order', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 2600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final state = AppState();
    await state.load();
    // 1/3 and 1/2 -> In Progress (Continue Learning).
    await state.setBestScore('workspace-safety', 1);
    await state.setBestScore('online-rights', 1);
    // 1/1 each -> Completed.
    await state.setBestScore('consumer-protection', 1);
    await state.setBestScore('traffic-rules', 1);

    await tester.pumpWidget(_buildScreen(state));
    await tester.pumpAndSettle();

    // Three non-empty sections, each with a count of 2.
    expect(find.text('Continue Learning'), findsOneWidget);
    expect(_sectionCount('Continue Learning', '2'), findsOneWidget);
    expect(_sectionCount('Not Started', '2'), findsOneWidget);
    expect(_sectionCount('Completed', '2'), findsOneWidget);

    // Continue Learning: two In Progress badges.
    expect(_statusBadge(topicStatusInProgress), findsNWidgets(2));
    // Not Started: one Not Started badge (Right to Information). Harassment &
    // Reporting has no quiz and is placed in this section too.
    expect(_statusBadge(topicStatusNotStarted), findsOneWidget);
    expect(_statusBadge(topicStatusNoQuiz), findsOneWidget);
    // Completed: two badges.
    expect(_statusBadge(topicStatusCompleted), findsNWidgets(2));

    double topOf(String text) => tester.getTopLeft(find.text(text).first).dy;
    double topOfSection(String title) => tester.getTopLeft(_section(title)).dy;

    // Section order: Continue Learning -> Not Started -> Completed.
    expect(topOfSection('Continue Learning'), lessThan(topOf('Online Rights')));
    expect(topOf('Workspace Safety'), lessThan(topOfSection('Not Started')));
    expect(topOf('Right to Information'), lessThan(topOfSection('Completed')));

    // Alphabetical order inside each section.
    expect(topOf('Online Rights'), lessThan(topOf('Workspace Safety')));
    expect(
      topOf('Harassment & Reporting'),
      lessThan(topOf('Right to Information')),
    );
    expect(topOf('Consumer Protection'), lessThan(topOf('Traffic Rules')));
  });

  testWidgets('hides empty sections and counts all topics in the remaining '
      'section', (WidgetTester tester) async {
    await useTallSurface(tester);
    final state = AppState();
    await state.load();

    await tester.pumpWidget(_buildScreen(state));
    await tester.pumpAndSettle();

    // With no quiz attempts, only the Not Started section is shown.
    expect(_section('Continue Learning'), findsNothing);
    expect(_section('Completed'), findsNothing);
    expect(_section('Not Started'), findsOneWidget);
    expect(_statusBadge(topicStatusNotStarted), findsNWidgets(5));
    expect(_statusBadge(topicStatusNoQuiz), findsOneWidget);
    expect(_sectionCount('Not Started', '6'), findsOneWidget);

    // Sections with no matching topics after a search stay hidden.
    await tester.enterText(find.byType(TextField), 'traffic');
    await tester.pump();
    expect(_section('Not Started'), findsOneWidget);
    expect(_statusBadge(topicStatusNotStarted), findsOneWidget);
    expect(_section('Continue Learning'), findsNothing);
    expect(_section('Completed'), findsNothing);
    expect(_sectionCount('Not Started', '1'), findsOneWidget);
  });

  testWidgets('shows summary counts and completion progress dynamically', (
    WidgetTester tester,
  ) async {
    await useTallSurface(tester);
    final state = AppState();
    await state.load();

    await tester.pumpWidget(_buildScreen(state));
    await tester.pumpAndSettle();

    // Nothing has been started or bookmarked yet.
    expect(_summaryValue('total', '6'), findsOneWidget);
    expect(_summaryValue('bookmarked', '0'), findsOneWidget);
    expect(_summaryValue('in-progress', '0'), findsOneWidget);
    expect(_summaryValue('completed', '0'), findsOneWidget);
    expect(find.text('0 of 6 topics completed'), findsOneWidget);
    // The summary sits above the list.
    expect(
      tester.getTopLeft(find.byKey(const ValueKey('summary-total'))).dy,
      lessThan(tester.getTopLeft(_section('Not Started')).dy),
    );

    // A bookmark and quiz results update the counts reactively.
    await state.toggleBookmark('traffic-rules');
    await state.setBestScore('workspace-safety', 1); // 1/3 -> In Progress
    await state.setBestScore('consumer-protection', 1); // 1/1 -> Completed
    await tester.pump();

    expect(_summaryValue('total', '6'), findsOneWidget);
    expect(_summaryValue('bookmarked', '1'), findsOneWidget);
    expect(_summaryValue('in-progress', '1'), findsOneWidget);
    expect(_summaryValue('completed', '1'), findsOneWidget);
    expect(find.text('1 of 6 topics completed'), findsOneWidget);

    // Improving a score moves a topic from In Progress to Completed.
    await state.setBestScore('online-rights', 1); // 1/2 -> In Progress
    await tester.pump();
    expect(_summaryValue('in-progress', '2'), findsOneWidget);
    expect(_summaryValue('completed', '1'), findsOneWidget);

    await state.setBestScore('online-rights', 2); // 2/2 -> Completed
    await tester.pump();
    expect(_summaryValue('in-progress', '1'), findsOneWidget);
    expect(_summaryValue('completed', '2'), findsOneWidget);
    expect(find.text('2 of 6 topics completed'), findsOneWidget);

    // Toggling a bookmark from a card updates the summary too.
    await tester.tap(find.byTooltip('Bookmark topic').first);
    await tester.pumpAndSettle();
    expect(_summaryValue('bookmarked', '2'), findsOneWidget);
    expect(state.bookmarkedTopicIds, hasLength(2));
  });

  testWidgets('status filter chips filter the displayed topics and combine '
      'with search and category filters', (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(1200, 2600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final state = AppState();
    await state.load();
    await state.setBestScore('workspace-safety', 1); // 1/3 -> In Progress
    await state.setBestScore('consumer-protection', 1); // 1/1 -> Completed
    await state.setBestScore('traffic-rules', 1); // 1/1 -> Completed
    await state.toggleBookmark('online-rights');
    await state.toggleBookmark('consumer-protection');

    await tester.pumpWidget(_buildScreen(state));
    await tester.pumpAndSettle();

    final allFilter = _statusFilterChip('All');
    final bookmarkedFilter = _statusFilterChip('Bookmarked');
    final inProgressFilter = _statusFilterChip('In Progress');
    final completedFilter = _statusFilterChip('Completed');

    expect(allFilter, findsOneWidget);
    expect(bookmarkedFilter, findsOneWidget);
    expect(inProgressFilter, findsOneWidget);
    expect(completedFilter, findsOneWidget);
    expect(find.byType(TopicStatusBadge), findsNWidgets(6));
    expect(tester.widget<ChoiceChip>(allFilter).selected, isTrue);

    // Bookmarked shows bookmarked topics across status sections.
    await tester.tap(bookmarkedFilter);
    await tester.pump();
    expect(tester.widget<ChoiceChip>(bookmarkedFilter).selected, isTrue);
    expect(tester.widget<ChoiceChip>(allFilter).selected, isFalse);
    expect(find.byType(TopicStatusBadge), findsNWidgets(2));
    expect(find.text('Online Rights'), findsOneWidget);
    expect(find.text('Consumer Protection'), findsOneWidget);
    expect(find.text('Workspace Safety'), findsNothing);
    expect(_section('Continue Learning'), findsNothing);
    expect(_section('Not Started'), findsOneWidget);
    expect(_section('Completed'), findsOneWidget);

    // In Progress shows only partially completed topics.
    await tester.tap(inProgressFilter);
    await tester.pump();
    expect(tester.widget<ChoiceChip>(inProgressFilter).selected, isTrue);
    expect(find.byType(TopicStatusBadge), findsOneWidget);
    expect(find.text('Workspace Safety'), findsOneWidget);
    expect(find.text('Online Rights'), findsNothing);
    expect(_section('Continue Learning'), findsOneWidget);
    expect(_section('Not Started'), findsNothing);
    expect(_section('Completed'), findsNothing);

    // Completed shows only fully completed topics; summary counts remain
    // overall totals.
    await tester.tap(completedFilter);
    await tester.pump();
    expect(find.byType(TopicStatusBadge), findsNWidgets(2));
    expect(find.text('Consumer Protection'), findsOneWidget);
    expect(find.text('Traffic Rules'), findsOneWidget);
    expect(find.text('Workspace Safety'), findsNothing);
    expect(_section('Completed'), findsOneWidget);
    expect(_section('Continue Learning'), findsNothing);
    expect(_section('Not Started'), findsNothing);
    expect(_summaryValue('total', '6'), findsOneWidget);
    expect(_summaryValue('bookmarked', '2'), findsOneWidget);
    expect(_summaryValue('in-progress', '1'), findsOneWidget);
    expect(_summaryValue('completed', '2'), findsOneWidget);
    expect(find.text('2 of 6 topics completed'), findsOneWidget);

    // Status, category and search filters combine.
    await tester.tap(_categoryFilterChip('Road Safety'));
    await tester.pump();
    expect(find.byType(TopicStatusBadge), findsOneWidget);
    expect(find.text('Traffic Rules'), findsOneWidget);
    expect(find.text('Consumer Protection'), findsNothing);

    await tester.enterText(find.byType(TextField), 'online');
    await tester.pump();
    expect(find.text('No topics match your search'), findsOneWidget);
    expect(find.byType(TopicStatusBadge), findsNothing);

    await tester.tap(find.byTooltip('Clear search'));
    await tester.pump();
    expect(find.text('Traffic Rules'), findsOneWidget);

    // Switching back to All keeps the selected category.
    await tester.tap(allFilter);
    await tester.pump();
    expect(find.byType(TopicStatusBadge), findsOneWidget);
    expect(find.text('Traffic Rules'), findsOneWidget);

    await tester.tap(_categoryFilterChip('All'));
    await tester.pump();
    expect(find.byType(TopicStatusBadge), findsNWidgets(6));
    expect(find.text('Workspace Safety'), findsOneWidget);
    expect(find.text('Online Rights'), findsOneWidget);
    expect(find.text('Harassment & Reporting'), findsOneWidget);
  });

  testWidgets(
    'shows friendly empty states for bookmarked and grouped filters',
    (WidgetTester tester) async {
      await useTallSurface(tester);
      final state = AppState();
      await state.load();

      await tester.pumpWidget(_buildScreen(state));
      await tester.pumpAndSettle();

      await tester.tap(_statusFilterChip('Bookmarked'));
      await tester.pump();

      expect(find.byKey(const ValueKey('empty-bookmarked')), findsOneWidget);
      expect(find.text('No bookmarked topics yet'), findsOneWidget);
      expect(find.text('Tap the star to save one.'), findsOneWidget);
      expect(find.byType(TopicStatusBadge), findsNothing);
      expect(_summaryValue('total', '6'), findsOneWidget);
      expect(_summaryValue('bookmarked', '0'), findsOneWidget);
      expect(find.byType(RefreshIndicator), findsOneWidget);
      // Filter chips stay usable so the user can switch back.
      expect(_statusFilterChip('All'), findsOneWidget);
      expect(_categoryFilterChip('All'), findsOneWidget);

      await tester.tap(_statusFilterChip('In Progress'));
      await tester.pump();
      expect(find.byKey(const ValueKey('empty-in-progress')), findsOneWidget);
      expect(find.text('No topics here yet'), findsOneWidget);
      expect(
        find.text('Partially complete a quiz and it will show up here.'),
        findsOneWidget,
      );

      await tester.tap(_statusFilterChip('Completed'));
      await tester.pump();
      expect(find.byKey(const ValueKey('empty-completed')), findsOneWidget);
      expect(find.text('No topics here yet'), findsOneWidget);
      expect(find.text('Ace a quiz and it will show up here.'), findsOneWidget);

      await tester.tap(_statusFilterChip('All'));
      await tester.pump();
      expect(find.byType(TopicStatusBadge), findsNWidgets(6));
      expect(find.byKey(const ValueKey('empty-completed')), findsNothing);
    },
  );

  testWidgets('pull-to-refresh calls onRefresh from the list and empty state', (
    WidgetTester tester,
  ) async {
    await useTallSurface(tester);
    final state = AppState();
    await state.load();
    var refreshCount = 0;
    Future<void> onRefresh() async {
      refreshCount++;
    }

    await tester.pumpWidget(_buildScreen(state, onRefresh: onRefresh));
    await tester.pumpAndSettle();
    expect(find.byType(RefreshIndicator), findsOneWidget);

    await tester.fling(
      find.byKey(const ValueKey('topic-list')),
      const Offset(0, 320),
      1200,
    );
    await tester.pumpAndSettle();
    expect(refreshCount, 1);

    // The empty state is scrollable too, so refresh works with no topics.
    await tester.pumpWidget(
      _buildScreen(state, topics: const <Topic>[], onRefresh: onRefresh),
    );
    await tester.pumpAndSettle();
    await tester.fling(
      find.byKey(const ValueKey('empty-topics')),
      const Offset(0, 320),
      1200,
    );
    await tester.pumpAndSettle();
    expect(refreshCount, 2);
  });

  testWidgets('pull-to-refresh reloads bookmarks and scores by default', (
    WidgetTester tester,
  ) async {
    await useTallSurface(tester);
    final storage = _RefreshStorage();
    final state = AppState(storage: storage);
    await state.load();

    await tester.pumpWidget(_buildScreen(state));
    await tester.pumpAndSettle();
    expect(_summaryValue('bookmarked', '0'), findsOneWidget);
    expect(_summaryValue('in-progress', '0'), findsOneWidget);
    expect(find.byIcon(Icons.star_rounded), findsNothing);

    storage.bookmarks.add('traffic-rules');
    storage.scores['workspace-safety'] = 1;

    await tester.fling(
      find.byKey(const ValueKey('topic-list')),
      const Offset(0, 320),
      1200,
    );
    await tester.pumpAndSettle();

    expect(_summaryValue('bookmarked', '1'), findsOneWidget);
    expect(_summaryValue('in-progress', '1'), findsOneWidget);
    expect(find.byIcon(Icons.star_rounded), findsOneWidget);
    expect(_statusBadge(topicStatusInProgress), findsOneWidget);
    expect(find.text('0 of 6 topics completed'), findsOneWidget);
  });

  testWidgets('animates bookmark star and completion status transitions', (
    WidgetTester tester,
  ) async {
    await useTallSurface(tester);
    final state = AppState();
    await state.load();

    await tester.pumpWidget(_buildScreen(state));
    await tester.pumpAndSettle();

    expect(find.byType(BookmarkStar), findsNWidgets(6));
    expect(
      find.descendant(
        of: find.byType(TopicStatusBadge).first,
        matching: find.byType(AnimatedContainer),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(TopicStatusBadge).first,
        matching: find.byType(AnimatedSwitcher),
      ),
      findsOneWidget,
    );

    // Star swap keeps the outgoing outline star during the transition.
    final consumerCard = find.ancestor(
      of: find.text('Consumer Protection'),
      matching: find.byType(Card),
    );
    final bookmarkButton = find.descendant(
      of: consumerCard,
      matching: find.byTooltip('Bookmark topic'),
    );
    await tester.tap(bookmarkButton);
    await tester.pump(const Duration(milliseconds: 60));
    expect(find.byIcon(Icons.star_rounded), findsOneWidget);
    expect(find.byIcon(Icons.star_border_rounded), findsNWidgets(6));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.star_rounded), findsOneWidget);
    expect(find.byIcon(Icons.star_border_rounded), findsNWidgets(5));

    // Completion change swaps the badge icon smoothly and animates colours.
    await state.setBestScore('consumer-protection', 1);
    await tester.pump(const Duration(milliseconds: 60));
    expect(
      find.descendant(
        of: find.byType(TopicStatusBadge),
        matching: find.byIcon(Icons.check_circle_rounded),
      ),
      findsOneWidget,
    );
    expect(_statusBadge(topicStatusCompleted), findsOneWidget);
    await tester.pumpAndSettle();
    expect(_statusBadge(topicStatusCompleted), findsOneWidget);
    expect(_summaryValue('completed', '1'), findsOneWidget);
  });

  testWidgets('long topic titles are clamped to two lines without overflow', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 720));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final state = AppState();
    await state.load();
    const longTitle =
        'UnderstandingYourFundamentalRightsAndRemediesUnderIndianConsumer'
        'ProtectionAndWorkplaceSafetyLaws';
    const longTopic = Topic(
      id: 'long-title-topic',
      title: longTitle,
      category: 'A Very Long Category Name For Narrow Cards',
      summary: 'A short summary that still fits on a card.',
      explanation: 'Explanation.',
    );

    await tester.pumpWidget(
      _buildScreen(state, topics: const <Topic>[longTopic]),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    final titleText = tester.widget<Text>(find.text(longTitle));
    expect(titleText.maxLines, 2);
    expect(titleText.overflow, TextOverflow.ellipsis);
    expect(find.text(longTitle), findsOneWidget);
    expect(find.text('No topics here yet'), findsNothing);
  });
}
