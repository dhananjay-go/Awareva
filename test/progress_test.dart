import 'package:awareva_app/models/quiz_question.dart';
import 'package:awareva_app/state/app_state.dart';
import 'package:awareva_app/utils/progress.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeAppState extends AppState {
  _FakeAppState([Map<int, int> scores = const {}]) : _scores = scores;

  final Map<int, int> _scores;

  @override
  int? getBestScore(int topicId) => _scores[topicId];
}

QuizQuestion _question({
  required String id,
  required String topicId,
  int correctIndex = 0,
}) {
  return QuizQuestion(
    id: id,
    topicId: topicId,
    question: 'Question $id?',
    options: const ['A', 'B', 'C', 'D'],
    correctIndex: correctIndex,
    explanation: 'Explanation for $id',
  );
}

List<QuizQuestion> _quizzesFor(String topicId, int count) {
  return [
    for (var i = 0; i < count; i++)
      _question(id: '$topicId-q$i', topicId: topicId),
  ];
}

void main() {
  group('getQuizPercentage', () {
    test('returns 0 when total <= 0 or score <= 0', () {
      expect(getQuizPercentage(0, 4), 0);
      expect(getQuizPercentage(-1, 4), 0);
      expect(getQuizPercentage(3, 0), 0);
      expect(getQuizPercentage(3, -2), 0);
      expect(getQuizPercentage(0, 0), 0);
    });

    test('returns 100 when score >= total', () {
      expect(getQuizPercentage(4, 4), 100);
      expect(getQuizPercentage(6, 4), 100);
      expect(getQuizPercentage(1, 1), 100);
    });

    test('rounds percentage accurately', () {
      expect(getQuizPercentage(3, 4), 75);
      expect(getQuizPercentage(2, 3), 67);
      expect(getQuizPercentage(1, 3), 33);
      expect(getQuizPercentage(1, 8), 13);
      expect(getQuizPercentage(5, 8), 63);
    });
  });

  group('formatScore', () {
    test('formats score and percentage cleanly', () {
      expect(formatScore(3, 4), '3/4 (75%)');
      expect(formatScore(0, 5), '0/5 (0%)');
      expect(formatScore(4, 4), '4/4 (100%)');
      expect(formatScore(0, 0), '0/0 (0%)');
    });

    test('clamps negative inputs and caps percentage', () {
      expect(formatScore(-2, 4), '0/4 (0%)');
      expect(formatScore(3, -1), '3/0 (0%)');
      expect(formatScore(-3, -1), '0/0 (0%)');
      expect(formatScore(5, 4), '5/4 (100%)');
    });
  });

  group('countTopicQuestions', () {
    final numericQuizzes = [
      ..._quizzesFor('1', 2),
      ..._quizzesFor('2', 1),
    ];

    test('counts questions with a direct numeric string topicId', () {
      expect(countTopicQuestions(1, numericQuizzes), 2);
      expect(countTopicQuestions(2, numericQuizzes), 1);
      expect(countTopicQuestions(3, numericQuizzes), 0);
    });

    test('falls back to sample topic slug by index', () {
      final slugQuizzes = [
        ..._quizzesFor('workplace-safety', 4),
        ..._quizzesFor('online-rights', 2),
      ];

      expect(countTopicQuestions(0, slugQuizzes), 4);
      expect(countTopicQuestions(1, slugQuizzes), 2);
    });

    test('returns 0 for unknown or out-of-range topic ids', () {
      final slugQuizzes = _quizzesFor('workplace-safety', 3);

      expect(countTopicQuestions(-1, slugQuizzes), 0);
      expect(countTopicQuestions(99, slugQuizzes), 0);
      expect(countTopicQuestions(2, slugQuizzes), 0);
    });

    test('prefers direct numeric match over sample slug match', () {
      final mixedQuizzes = [
        ..._quizzesFor('0', 1),
        ..._quizzesFor('workplace-safety', 3),
      ];

      expect(countTopicQuestions(0, mixedQuizzes), 1);
    });
  });

  group('getTopicStatus', () {
    final topicOneQuizzes = _quizzesFor('1', 4);

    test('returns Not Started when no best score exists', () {
      final state = _FakeAppState();
      expect(getTopicStatus(1, state, topicOneQuizzes), 'Not Started');
    });

    test('returns In Progress when score is below 70%', () {
      final state = _FakeAppState({1: 2}); // 50%
      expect(getTopicStatus(1, state, topicOneQuizzes), 'In Progress');
    });

    test('returns Completed when score is >= 70%', () {
      final state = _FakeAppState({1: 3}); // 75%
      expect(getTopicStatus(1, state, topicOneQuizzes), 'Completed');
    });

    test('treats exactly 70% as Completed', () {
      final state = _FakeAppState({1: 7});
      final tenQuestionQuizzes = _quizzesFor('1', 10);
      expect(getTopicStatus(1, state, tenQuestionQuizzes), 'Completed');
    });

    test('returns In Progress when score exists but topic has no questions', () {
      final state = _FakeAppState({99: 3});
      expect(getTopicStatus(99, state, topicOneQuizzes), 'In Progress');
    });

    test('works with sampleTopics index and sample slug quizzes', () {
      final slugQuizzes = _quizzesFor('workplace-safety', 4);
      final state = _FakeAppState({0: 4});
      expect(getTopicStatus(0, state, slugQuizzes), 'Completed');

      final partialState = _FakeAppState({0: 2});
      expect(getTopicStatus(0, partialState, slugQuizzes), 'In Progress');
    });

    test('evaluates each topic independently', () {
      final quizzes = [
        ..._quizzesFor('1', 4),
        ..._quizzesFor('2', 4),
      ];
      final state = _FakeAppState({1: 2, 2: 4});

      expect(getTopicStatus(1, state, quizzes), 'In Progress');
      expect(getTopicStatus(2, state, quizzes), 'Completed');
      expect(getTopicStatus(3, state, quizzes), 'Not Started');
    });
  });
}
