import 'package:awareva_app/data/sample_quizzes.dart';
import 'package:awareva_app/data/sample_topics.dart';
import 'package:awareva_app/models/quiz_questions.dart';
import 'package:awareva_app/models/topic.dart';
import 'package:awareva_app/screens/topic_list_screen.dart';
import 'package:awareva_app/state/app_state.dart';
import 'package:awareva_app/theme/app_theme.dart';
import 'package:awareva_app/utils/progress.dart';
import 'package:awareva_app/utils/storage.dart';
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

Widget _buildScreen(
  AppState state, {
  ValueChanged<Topic>? onTopicTap,
  List<Topic> topics = sampleTopics,
}) {
  return MaterialApp(
    theme: AppTheme.light,
    home: TopicListScreen(
      appState: state,
      topics: topics,
      quizzes: _allQuizzes,
      onTopicTap: onTopicTap,
    ),
  );
}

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

    Finder statusBadge(String text) => find.descendant(
      of: find.byType(TopicStatusBadge),
      matching: find.text(text),
    );

    expect(statusBadge(topicStatusCompleted), findsOneWidget);
    expect(statusBadge(topicStatusInProgress), findsOneWidget);
    expect(statusBadge(topicStatusNotStarted), findsNWidgets(3));
    expect(statusBadge(topicStatusNoQuiz), findsOneWidget);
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

  testWidgets('shows an empty message when there are no topics', (
    WidgetTester tester,
  ) async {
    final state = AppState();
    await state.load();

    await tester.pumpWidget(_buildScreen(state, topics: const <Topic>[]));
    await tester.pumpAndSettle();

    expect(find.text('No topics available yet.'), findsOneWidget);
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
    expect(find.byType(ChoiceChip), findsNWidgets(7));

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

    final allChip = find.widgetWithText(ChoiceChip, 'All');
    final digitalChip = find.widgetWithText(ChoiceChip, 'Digital & Privacy');
    final roadChip = find.widgetWithText(ChoiceChip, 'Road Safety');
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

    expect(find.text('No topics match your search'), findsOneWidget);
    expect(find.text('Workspace Safety'), findsNothing);
    expect(find.text('Online Rights'), findsNothing);
    // Search and category chips remain available.
    expect(find.byType(TextField), findsOneWidget);
    expect(find.byType(ChoiceChip), findsNWidgets(7));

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
    expect(find.text('2'), findsNWidgets(3));

    // Continue Learning: two In Progress badges.
    expect(find.text(topicStatusInProgress), findsNWidgets(2));
    // Not Started: section header + Right to Information badge. Harassment &
    // Reporting has no quiz and is placed in this section too.
    expect(find.text(topicStatusNotStarted), findsNWidgets(2));
    expect(find.text(topicStatusNoQuiz), findsOneWidget);
    // Completed: section header + two badges.
    expect(find.text(topicStatusCompleted), findsNWidgets(3));

    double topOf(String text) => tester.getTopLeft(find.text(text).first).dy;

    // Section order: Continue Learning -> Not Started -> Completed.
    expect(topOf('Continue Learning'), lessThan(topOf('Online Rights')));
    expect(topOf('Workspace Safety'), lessThan(topOf('Not Started')));
    expect(topOf('Right to Information'), lessThan(topOf('Completed')));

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
    expect(find.text('Continue Learning'), findsNothing);
    expect(find.text('Completed'), findsNothing);
    expect(find.text(topicStatusNotStarted), findsNWidgets(6));
    expect(find.text(topicStatusNoQuiz), findsOneWidget);
    expect(find.text('6'), findsOneWidget);

    // Sections with no matching topics after a search stay hidden.
    await tester.enterText(find.byType(TextField), 'traffic');
    await tester.pump();
    expect(find.text('Not Started'), findsNWidgets(2));
    expect(find.text('Continue Learning'), findsNothing);
    expect(find.text('Completed'), findsNothing);
    expect(find.text('1'), findsOneWidget);
  });
}
