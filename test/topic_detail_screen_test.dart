import 'package:awareva_app/data/sample_quizzes.dart';
import 'package:awareva_app/data/sample_topics.dart';
import 'package:awareva_app/models/quiz_questions.dart';
import 'package:awareva_app/models/topic.dart';
import 'package:awareva_app/screens/quiz_screen.dart';
import 'package:awareva_app/screens/reference_screen.dart';
import 'package:awareva_app/screens/topic_detail_screen.dart';
import 'package:awareva_app/state/app_state.dart';
import 'package:awareva_app/theme/app_theme.dart';
import 'package:awareva_app/utils/progress.dart';
import 'package:awareva_app/utils/storage.dart';
import 'package:awareva_app/widgets/progress_indicators.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Topic get _topic => sampleTopics.first;

Widget _buildScreen(
  Topic topic,
  AppState state, {
  List<QuizQuestion> quizzes = sampleQuizQuestions,
  VoidCallback? onTestKnowledge,
  VoidCallback? onQuickReference,
}) {
  return MaterialApp(
    theme: AppTheme.light,
    home: TopicDetailScreen(
      topic: topic,
      appState: state,
      quizzes: quizzes,
      onTestKnowledge: onTestKnowledge,
      onQuickReference: onQuickReference,
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  Future<void> useTallSurface(WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 2600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
  }

  testWidgets('renders all topic sections and action buttons', (
    WidgetTester tester,
  ) async {
    await useTallSurface(tester);
    final state = AppState();
    await state.load();
    final topic = _topic;

    await tester.pumpWidget(_buildScreen(topic, state));
    await tester.pumpAndSettle();

    // Title appears in the app bar and as the page heading.
    expect(find.text(topic.title), findsNWidgets(2));
    expect(find.text(topic.category), findsOneWidget);
    expect(find.text(topic.summary), findsOneWidget);

    expect(find.text('Explanation'), findsOneWidget);
    expect(find.text(topic.explanation), findsOneWidget);

    expect(find.text('Examples'), findsOneWidget);
    for (final example in topic.examples) {
      expect(find.text(example), findsOneWidget);
    }

    expect(find.text('Key Points'), findsOneWidget);
    for (final point in topic.keyPoints) {
      expect(find.text(point), findsOneWidget);
    }

    expect(find.text('Law References'), findsOneWidget);
    for (final reference in topic.lawReferences) {
      expect(find.text(reference), findsOneWidget);
    }

    expect(find.text('Test your knowledge'), findsOneWidget);
    expect(find.text('Quick Reference'), findsOneWidget);

    // A topic with no recorded score starts as Not Started and has no score
    // chip yet.
    expect(find.text(topicStatusNotStarted), findsOneWidget);
    expect(find.textContaining('Best score:'), findsNothing);
  });

  testWidgets('shows progress badge, colours and best score chip', (
    WidgetTester tester,
  ) async {
    await useTallSurface(tester);
    final state = AppState();
    await state.load();
    final topic = _topic;
    const quizzes = <QuizQuestion>[
      QuizQuestion(
        id: 'progress-q1',
        topicID: 'workspace-safety',
        question: 'Progress question 1?',
        options: <String>['A', 'B', 'C', 'D'],
        correctIndex: 0,
        explanation: 'Explanation 1.',
      ),
      QuizQuestion(
        id: 'progress-q2',
        topicID: 'workspace-safety',
        question: 'Progress question 2?',
        options: <String>['A', 'B', 'C', 'D'],
        correctIndex: 1,
        explanation: 'Explanation 2.',
      ),
    ];

    await state.setBestScore(topic.id, 1);
    await tester.pumpWidget(_buildScreen(topic, state, quizzes: quizzes));
    await tester.pumpAndSettle();

    // Partial best score -> In Progress (orange) with a score chip.
    expect(find.text(topicStatusInProgress), findsOneWidget);
    expect(find.text(topicStatusNotStarted), findsNothing);
    expect(find.text('Best score: 1/2'), findsOneWidget);
    expect(
      tester.widget<Icon>(find.byIcon(Icons.timelapse_rounded)).color,
      AppColors.statusOrange,
    );

    // A perfect best score updates the badge and chip reactively.
    await state.setBestScore(topic.id, 2);
    await tester.pump();

    expect(find.text(topicStatusCompleted), findsOneWidget);
    expect(find.text(topicStatusInProgress), findsNothing);
    expect(find.text('Best score: 2/2'), findsOneWidget);
    expect(
      tester
          .widget<Icon>(
            find.descendant(
              of: find.byType(TopicStatusBadge),
              matching: find.byIcon(Icons.check_circle_rounded),
            ),
          )
          .color,
      AppColors.statusGreen,
    );
  });

  testWidgets('shows a grey Not Started badge for an unattempted quiz', (
    WidgetTester tester,
  ) async {
    await useTallSurface(tester);
    final state = AppState();
    await state.load();

    await tester.pumpWidget(_buildScreen(_topic, state));
    await tester.pumpAndSettle();

    expect(find.text(topicStatusNotStarted), findsOneWidget);
    expect(
      tester
          .widget<Icon>(find.byIcon(Icons.radio_button_unchecked_rounded))
          .color,
      AppColors.textSecondary,
    );
  });

  testWidgets('app bar bookmark toggle updates and persists state', (
    WidgetTester tester,
  ) async {
    final state = AppState();
    await state.load();
    final topic = _topic;

    await tester.pumpWidget(_buildScreen(topic, state));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.star_border_rounded), findsOneWidget);
    expect(find.byTooltip('Bookmark topic'), findsOneWidget);

    await tester.tap(find.byTooltip('Bookmark topic'));
    await tester.pumpAndSettle();

    expect(state.isBookmarked(topic.id), isTrue);
    expect(find.byIcon(Icons.star_rounded), findsOneWidget);
    expect(find.byTooltip('Remove bookmark'), findsOneWidget);
    expect(await const AppStorage().loadBookmarks(), <String>{topic.id});

    await tester.tap(find.byTooltip('Remove bookmark'));
    await tester.pumpAndSettle();

    expect(state.isBookmarked(topic.id), isFalse);
    expect(find.byIcon(Icons.star_border_rounded), findsOneWidget);
    expect(await const AppStorage().loadBookmarks(), isEmpty);
  });

  testWidgets('shows a filled star when the topic is already bookmarked', (
    WidgetTester tester,
  ) async {
    final topic = _topic;
    SharedPreferences.setMockInitialValues(<String, Object>{
      AppStorage.bookmarksKey: <String>[topic.id],
    });
    final state = AppState();
    await state.load();

    await tester.pumpWidget(_buildScreen(topic, state));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.star_rounded), findsOneWidget);
    expect(find.byTooltip('Remove bookmark'), findsOneWidget);
  });

  testWidgets('Test your knowledge invokes the provided callback', (
    WidgetTester tester,
  ) async {
    await useTallSurface(tester);
    final state = AppState();
    await state.load();
    var tapped = 0;

    await tester.pumpWidget(
      _buildScreen(_topic, state, onTestKnowledge: () => tapped++),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Test your knowledge'));
    await tester.pump();

    expect(tapped, 1);
    expect(find.text('Quiz for this topic is coming soon.'), findsNothing);
  });

  testWidgets('Test your knowledge opens the quiz screen without a callback', (
    WidgetTester tester,
  ) async {
    await useTallSurface(tester);
    final state = AppState();
    await state.load();

    await tester.pumpWidget(_buildScreen(_topic, state));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Test your knowledge'));
    await tester.pumpAndSettle();

    expect(find.byType(QuizScreen), findsOneWidget);
    expect(find.text('Question 1 of 1'), findsOneWidget);
    expect(find.byType(BackButton), findsOneWidget);

    // The quiz is opened with only this topic's questions.
    final quizScreen = tester.widget<QuizScreen>(find.byType(QuizScreen));
    final expected = sampleQuizQuestions
        .where((quiz) => quiz.topicID == _topic.id)
        .toList(growable: false);
    expect(quizScreen.quizzes, isNotNull);
    expect(
      quizScreen.quizzes!.map((quiz) => quiz.id),
      orderedEquals(expected.map((quiz) => quiz.id)),
    );

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    expect(find.byType(TopicDetailScreen), findsOneWidget);
    expect(find.byType(QuizScreen), findsNothing);
  });

  testWidgets('shows a disabled Quiz comming soon button when no quiz exists', (
    WidgetTester tester,
  ) async {
    await useTallSurface(tester);
    final state = AppState();
    await state.load();
    final topic = sampleTopics.firstWhere(
      (topic) => sampleQuizQuestions.every((quiz) => quiz.topicID != topic.id),
    );

    await tester.pumpWidget(_buildScreen(topic, state));
    await tester.pumpAndSettle();

    expect(find.text('Test your knowledge'), findsNothing);
    expect(find.text('Quiz comming soon'), findsOneWidget);
    expect(find.text(topicStatusNoQuiz), findsOneWidget);
    expect(find.textContaining('Best score:'), findsNothing);
    final button = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Quiz comming soon'),
    );
    expect(button.onPressed, isNull);

    await tester.tap(find.text('Quiz comming soon'), warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(find.byType(QuizScreen), findsNothing);
    expect(find.byType(TopicDetailScreen), findsOneWidget);
  });

  testWidgets('Quick Reference invokes the provided callback', (
    WidgetTester tester,
  ) async {
    await useTallSurface(tester);
    final state = AppState();
    await state.load();
    var tapped = 0;

    await tester.pumpWidget(
      _buildScreen(_topic, state, onQuickReference: () => tapped++),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Quick Reference'));
    await tester.pumpAndSettle();

    expect(tapped, 1);
    expect(find.byType(BottomSheet), findsNothing);
  });

  testWidgets('Quick Reference opens the reference screen by default', (
    WidgetTester tester,
  ) async {
    await useTallSurface(tester);
    final state = AppState();
    await state.load();
    final topic = _topic;

    await tester.pumpWidget(_buildScreen(topic, state));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Quick Reference'));
    await tester.pumpAndSettle();

    expect(find.byType(ReferenceScreen), findsOneWidget);
    expect(find.text('Quick Reference'), findsOneWidget);
    expect(find.text('Key Points'), findsOneWidget);
    expect(find.text('Law References'), findsOneWidget);
    expect(find.text(topic.summary), findsNothing);
    for (final reference in topic.lawReferences) {
      expect(find.text(reference), findsOneWidget);
    }
    expect(find.byType(BackButton), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    expect(find.byType(TopicDetailScreen), findsOneWidget);
    expect(find.byType(ReferenceScreen), findsNothing);
  });
}
