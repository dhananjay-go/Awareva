import 'package:awareva_app/data/sample_quizzes.dart';
import 'package:awareva_app/models/quiz_question.dart';
import 'package:awareva_app/state/app_state.dart';
import 'package:awareva_app/utils/progress.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('getQuizPercentage', () {
    test('returns 0 when total <= 0 or score <= 0', () {
      expect(getQuizPercentage(0, 4), 0);
      expect(getQuizPercentage(-1, 4), 0);
      expect(getQuizPercentage(3, 0), 0);
    });

    test('returns 100 when score >= total', () {
      expect(getQuizPercentage(4, 4), 100);
      expect(getQuizPercentage(6, 4), 100);
    });

    test('rounds percentage accurately', () {
      expect(getQuizPercentage(3, 4), 75);
      expect(getQuizPercentage(2, 3), 67);
    });
  });

  group('formatScore', () {
    test('formats score and percentage cleanly', () {
      expect(formatScore(3, 4), '3/4 (75%)');
      expect(formatScore(0, 5), '0/5 (0%)');
      expect(formatScore(4, 4), '4/4 (100%)');
      expect(formatScore(0, 0), '0/0 (0%)');
    });
  });

  group('getTopicStatus', () {
    final numericQuizzes = [
      const QuizQuestion(
        id: 'q1',
        topicId: '1',
        question: 'Q1',
        options: ['A', 'B', 'C', 'D'],
        correctIndex: 0,
        explanation: 'E1',
      ),
      const QuizQuestion(
        id: 'q2',
        topicId: '1',
        question: 'Q2',
        options: ['A', 'B', 'C', 'D'],
        correctIndex: 1,
        explanation: 'E2',
      ),
      const QuizQuestion(
        id: 'q3',
        topicId: '1',
        question: 'Q3',
        options: ['A', 'B', 'C', 'D'],
        correctIndex: 2,
        explanation: 'E3',
      ),
      const QuizQuestion(
        id: 'q4',
        topicId: '1',
        question: 'Q4',
        options: ['A', 'B', 'C', 'D'],
        correctIndex: 3,
        explanation: 'E4',
      ),
    ];

    test('returns Not Started when no best score exists', () {
      final state = AppState();
      expect(getTopicStatus(1, state, numericQuizzes), 'Not Started');
    });

    test('returns In Progress when score is below 70%', () {
      final state = AppState();
      state.setBestScore(1, 2); // 50%
      expect(getTopicStatus(1, state, numericQuizzes), 'In Progress');
    });

    test('returns Completed when score is >= 70%', () {
      final state = AppState();
      state.setBestScore(1, 3); // 75%
      expect(getTopicStatus(1, state, numericQuizzes), 'Completed');
    });

    test('works with sampleTopics index and sampleQuizzes', () {
      final state = AppState();
      state.setBestScore(0, 4); // workplace-safety has 4 questions
      expect(getTopicStatus(0, state, sampleQuizzes), 'Completed');
    });
  });
}
