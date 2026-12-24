import 'package:awareva_app/models/quiz_questions.dart';
import 'package:awareva_app/state/app_state.dart';
import 'package:awareva_app/utils/progress.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const List<QuizQuestion> _quizzes = <QuizQuestion>[
  QuizQuestion(
    id: 'demo-q1',
    topicID: 'demo',
    question: 'Question 1?',
    options: <String>['A', 'B', 'C', 'D'],
    correctIndex: 0,
    explanation: 'Explanation 1.',
  ),
  QuizQuestion(
    id: 'demo-q2',
    topicID: 'demo',
    question: 'Question 2?',
    options: <String>['A', 'B', 'C', 'D'],
    correctIndex: 1,
    explanation: 'Explanation 2.',
  ),
  QuizQuestion(
    id: 'demo-q3',
    topicID: 'demo',
    question: 'Question 3?',
    options: <String>['A', 'B', 'C', 'D'],
    correctIndex: 2,
    explanation: 'Explanation 3.',
  ),
  QuizQuestion(
    id: 'other-q1',
    topicID: 'other',
    question: 'Other question?',
    options: <String>['A', 'B', 'C', 'D'],
    correctIndex: 3,
    explanation: 'Other explanation.',
  ),
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('getQuizPercentage', () {
    test('returns rounded percentages', () {
      expect(getQuizPercentage(0, 5), 0);
      expect(getQuizPercentage(1, 5), 20);
      expect(getQuizPercentage(3, 5), 60);
      expect(getQuizPercentage(5, 5), 100);
      expect(getQuizPercentage(2, 3), 67);
      expect(getQuizPercentage(1, 3), 33);
    });

    test('handles zero, negative and out-of-range inputs', () {
      expect(getQuizPercentage(3, 0), 0);
      expect(getQuizPercentage(3, -2), 0);
      expect(getQuizPercentage(-1, 5), 0);
      expect(getQuizPercentage(7, 5), 100);
    });
  });

  group('formatScore', () {
    test('formats score over total', () {
      expect(formatScore(3, 5), '3/5');
      expect(formatScore(0, 0), '0/0');
      expect(formatScore(5, 5), '5/5');
    });

    test('clamps negative and out-of-range inputs', () {
      expect(formatScore(-2, 5), '0/5');
      expect(formatScore(9, 5), '5/5');
      expect(formatScore(2, -1), '0/0');
      expect(formatScore(2, 0), '0/0');
    });
  });

  group('getTopicQuestionCount', () {
    test('counts only questions belonging to the topic', () {
      expect(getTopicQuestionCount('demo', _quizzes), 3);
      expect(getTopicQuestionCount('other', _quizzes), 1);
      expect(getTopicQuestionCount('missing', _quizzes), 0);
      expect(getTopicQuestionCount('demo', const <QuizQuestion>[]), 0);
    });
  });

  group('getTopicBestScore', () {
    test('returns null until a score has been recorded', () async {
      final state = AppState();
      await state.load();

      expect(getTopicBestScore('demo', state), isNull);

      await state.setBestScore('demo', 2);
      expect(getTopicBestScore('demo', state), 2);

      // Lower scores do not replace the recorded best score.
      await state.setBestScore('demo', 1);
      expect(getTopicBestScore('demo', state), 2);
    });

    test('returns zero when a zero score was recorded', () async {
      final state = AppState();
      await state.load();
      await state.setBestScore('demo', 0);

      expect(getTopicBestScore('demo', state), 0);
    });
  });

  group('getTopicStatus', () {
    test('returns No quiz when the topic has no questions', () {
      final state = AppState();
      expect(getTopicStatus('missing', state, _quizzes), topicStatusNoQuiz);
      expect(
        getTopicStatus('demo', state, const <QuizQuestion>[]),
        topicStatusNoQuiz,
      );
    });

    test('returns Not started when there is no score', () async {
      final state = AppState();
      await state.load();

      expect(getTopicStatus('demo', state, _quizzes), topicStatusNotStarted);
    });

    test('returns In progress for a partial best score', () async {
      final state = AppState();
      await state.load();
      await state.setBestScore('demo', 2);

      expect(getTopicStatus('demo', state, _quizzes), topicStatusInProgress);
    });

    test(
      'returns Completed when every question is answered correctly',
      () async {
        final state = AppState();
        await state.load();
        await state.setBestScore('demo', 3);

        expect(getTopicStatus('demo', state, _quizzes), topicStatusCompleted);
      },
    );

    test('counts only questions belonging to the topic', () async {
      final state = AppState();
      await state.load();
      await state.setBestScore('other', 1);

      expect(getTopicStatus('other', state, _quizzes), topicStatusCompleted);
      expect(getTopicStatus('demo', state, _quizzes), topicStatusNotStarted);
    });

    test('bookmarks do not change the status', () async {
      final state = AppState();
      await state.load();
      await state.toggleBookmark('demo');

      expect(getTopicStatus('demo', state, _quizzes), topicStatusNotStarted);
    });
  });
}
