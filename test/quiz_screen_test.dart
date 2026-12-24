import 'package:awareva_app/models/quiz_questions.dart';
import 'package:awareva_app/models/topic.dart';
import 'package:awareva_app/screens/quiz_screen.dart';
import 'package:awareva_app/state/app_state.dart';
import 'package:awareva_app/theme/app_theme.dart';
import 'package:awareva_app/utils/progress.dart';
import 'package:awareva_app/utils/storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

const Topic _topic = Topic(
  id: 'demo-topic',
  title: 'Demo Topic',
  category: 'Demo',
  summary: 'A short summary.',
  explanation: 'A longer explanation.',
);

const List<QuizQuestion> _quizzes = <QuizQuestion>[
  QuizQuestion(
    id: 'demo-1',
    topicID: 'demo-topic',
    question: 'First question?',
    options: <String>['Right A', 'Wrong B', 'Wrong C', 'Wrong D'],
    correctIndex: 0,
    explanation: 'First explanation.',
  ),
  QuizQuestion(
    id: 'demo-2',
    topicID: 'demo-topic',
    question: 'Second question?',
    options: <String>['Wrong A', 'Right B', 'Wrong C', 'Wrong D'],
    correctIndex: 1,
    explanation: 'Second explanation.',
  ),
  QuizQuestion(
    id: 'other-1',
    topicID: 'other-topic',
    question: 'Other topic question?',
    options: <String>['A', 'B', 'C', 'D'],
    correctIndex: 0,
    explanation: 'Other explanation.',
  ),
];

Future<void> _pumpQuizFromHost(
  WidgetTester tester,
  AppState state, {
  Topic topic = _topic,
  List<QuizQuestion> quizzes = _quizzes,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: ElevatedButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => QuizScreen(
                      topic: topic,
                      appState: state,
                      quizzes: quizzes,
                    ),
                  ),
                );
              },
              child: const Text('Open Quiz'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Open Quiz'));
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  Future<void> useTallSurface(WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
  }

  testWidgets('walks through the quiz, shows feedback and saves the score', (
    WidgetTester tester,
  ) async {
    await useTallSurface(tester);
    final state = AppState();
    await state.load();

    await _pumpQuizFromHost(tester, state);

    expect(find.text('Quiz'), findsOneWidget);
    expect(find.text('Question 1 of 2'), findsOneWidget);
    expect(find.text('First question?'), findsOneWidget);
    expect(find.text('Right A'), findsOneWidget);
    expect(find.text('Wrong B'), findsOneWidget);
    expect(find.text('Wrong C'), findsOneWidget);
    expect(find.text('Wrong D'), findsOneWidget);
    expect(find.text('Other topic question?'), findsNothing);
    expect(find.text('Next Question'), findsOneWidget);

    // Before answering, the primary button is disabled.
    final nextButton = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Next Question'),
    );
    expect(nextButton.onPressed, isNull);

    await tester.tap(find.text('Right A'));
    await tester.pump();

    expect(find.text('Correct!'), findsOneWidget);
    expect(find.text('First explanation.'), findsOneWidget);

    await tester.tap(find.text('Next Question'));
    await tester.pumpAndSettle();

    expect(find.text('Question 2 of 2'), findsOneWidget);
    expect(find.text('Second question?'), findsOneWidget);
    expect(find.text('See Results'), findsOneWidget);

    await tester.tap(find.text('Wrong A'));
    await tester.pump();

    expect(find.text('Not quite'), findsOneWidget);
    expect(find.text('Correct answer: Right B'), findsOneWidget);
    expect(find.text('Second explanation.'), findsOneWidget);

    await tester.tap(find.text('See Results'));
    await tester.pumpAndSettle();

    expect(find.text('Quiz Results'), findsOneWidget);
    expect(find.text('Quiz Complete'), findsOneWidget);
    expect(find.text('1/2'), findsOneWidget);
    expect(find.text('50%'), findsOneWidget);
    expect(find.text('Best score: 1/2'), findsOneWidget);
    expect(find.text(topicStatusInProgress), findsOneWidget);

    expect(state.getBestScore('demo-topic'), 1);
    expect(await const AppStorage().loadBestScores(), <String, int>{
      'demo-topic': 1,
    });

    await tester.tap(find.text('Back to Topic'));
    await tester.pumpAndSettle();

    expect(find.byType(QuizScreen), findsNothing);
    expect(find.text('Open Quiz'), findsOneWidget);
  });

  testWidgets('a perfect score shows Completed and saves the best score', (
    WidgetTester tester,
  ) async {
    await useTallSurface(tester);
    final state = AppState();
    await state.load();

    await _pumpQuizFromHost(tester, state);

    await tester.tap(find.text('Right A'));
    await tester.pump();
    await tester.tap(find.text('Next Question'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Right B'));
    await tester.pump();
    await tester.tap(find.text('See Results'));
    await tester.pumpAndSettle();

    expect(find.text('2/2'), findsOneWidget);
    expect(find.text('100%'), findsOneWidget);
    expect(find.text('Best score: 2/2'), findsOneWidget);
    expect(find.text(topicStatusCompleted), findsOneWidget);
    expect(state.getBestScore('demo-topic'), 2);
    expect(await const AppStorage().loadBestScores(), <String, int>{
      'demo-topic': 2,
    });
  });

  testWidgets('a lower retake score does not overwrite the best score', (
    WidgetTester tester,
  ) async {
    await useTallSurface(tester);
    final state = AppState();
    await state.load();
    await state.setBestScore('demo-topic', 2);

    await _pumpQuizFromHost(tester, state);

    await tester.tap(find.text('Wrong B'));
    await tester.pump();
    await tester.tap(find.text('Next Question'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Wrong A'));
    await tester.pump();
    await tester.tap(find.text('See Results'));
    await tester.pumpAndSettle();

    expect(find.text('0/2'), findsOneWidget);
    expect(find.text('0%'), findsOneWidget);
    expect(find.text('Best score: 2/2'), findsOneWidget);
    expect(find.text(topicStatusCompleted), findsOneWidget);
    expect(state.getBestScore('demo-topic'), 2);
  });

  testWidgets('Retry Quiz resets progress and keeps the best score', (
    WidgetTester tester,
  ) async {
    await useTallSurface(tester);
    final state = AppState();
    await state.load();

    await _pumpQuizFromHost(tester, state);

    await tester.tap(find.text('Right A'));
    await tester.pump();
    await tester.tap(find.text('Next Question'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Right B'));
    await tester.pump();
    await tester.tap(find.text('See Results'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Retry Quiz'));
    await tester.pumpAndSettle();

    expect(find.text('Question 1 of 2'), findsOneWidget);
    expect(find.text('First question?'), findsOneWidget);
    expect(find.text('Correct!'), findsNothing);
    expect(state.getBestScore('demo-topic'), 2);
  });

  testWidgets('shows an empty state and pops back when there are no quizzes', (
    WidgetTester tester,
  ) async {
    final state = AppState();
    await state.load();

    await _pumpQuizFromHost(tester, state, quizzes: const <QuizQuestion>[]);

    expect(find.text('No quiz available yet'), findsOneWidget);
    expect(find.textContaining('Demo Topic'), findsOneWidget);

    await tester.tap(find.text('Back to Topic'));
    await tester.pumpAndSettle();

    expect(find.byType(QuizScreen), findsNothing);
    expect(find.text('Open Quiz'), findsOneWidget);
  });

  testWidgets('only asks questions with exactly four options', (
    WidgetTester tester,
  ) async {
    await useTallSurface(tester);
    final state = AppState();
    await state.load();

    await _pumpQuizFromHost(
      tester,
      state,
      quizzes: const <QuizQuestion>[
        QuizQuestion(
          id: 'three-options',
          topicID: 'demo-topic',
          question: 'Unsupported question?',
          options: <String>['A', 'B', 'C'],
          correctIndex: 0,
          explanation: 'Should be skipped.',
        ),
        QuizQuestion(
          id: 'valid',
          topicID: 'demo-topic',
          question: 'Valid question?',
          options: <String>['A', 'B', 'C', 'D'],
          correctIndex: 2,
          explanation: 'Valid explanation.',
        ),
      ],
    );

    expect(find.text('Question 1 of 1'), findsOneWidget);
    expect(find.text('Valid question?'), findsOneWidget);
    expect(find.text('Unsupported question?'), findsNothing);
  });

  testWidgets('app bar back button returns to the previous screen', (
    WidgetTester tester,
  ) async {
    final state = AppState();
    await state.load();

    await _pumpQuizFromHost(tester, state);
    expect(find.byType(QuizScreen), findsOneWidget);
    expect(find.byType(BackButton), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    expect(find.byType(QuizScreen), findsNothing);
    expect(find.text('Open Quiz'), findsOneWidget);
  });
}
