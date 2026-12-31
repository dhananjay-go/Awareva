import 'package:flutter_test/flutter_test.dart';
import 'package:rainwater_calculator/models/models.dart';

void main() {
  group('Models JSON serialization', () {
    test('Topic round-trips through JSON', () {
      const topic = Topic(
        id: 't1',
        title: 'Workplace Safety',
        description: 'Safety rights',
        category: 'Labor',
        summary: 'Summary text',
        explanation: 'Explanation text',
        examples: ['Example 1'],
        keyPoints: ['Point 1'],
        lawRefs: ['Act 2020'],
      );
      final restored = Topic.fromJson(topic.toJson());
      expect(restored.id, topic.id);
      expect(restored.title, topic.title);
      expect(restored.lawRefs, ['Act 2020']);
    });

    test('QuizQuestion isCorrect checks selected index', () {
      const q = QuizQuestion(
        id: 'q1',
        topicId: 't1',
        question: 'Sample?',
        options: ['A', 'B', 'C', 'D'],
        correctIndex: 2,
        explanation: 'Because C',
      );
      expect(q.isCorrect(2), isTrue);
      expect(q.isCorrect(0), isFalse);
      final restored = QuizQuestion.fromJson(q.toJson());
      expect(restored.correctIndex, 2);
    });

    test('UserProfile round-trips through JSON', () {
      final profile = UserProfile(
        id: 'u1',
        displayName: 'Alex',
        points: 50,
        streakDays: 2,
        completedTopicIds: const ['t1'],
        quizScores: const {'t1': 100},
        lastActiveDate: DateTime(2026, 12, 31),
      );
      final restored = UserProfile.fromJson(profile.toJson());
      expect(restored.displayName, 'Alex');
      expect(restored.quizScores['t1'], 100);
    });
  });
}
