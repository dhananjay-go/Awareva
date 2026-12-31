import 'package:flutter_test/flutter_test.dart';
import 'package:rainwater_calculator/utils/progress_utils.dart';

void main() {
  group('ProgressUtils', () {
    test(
      'getQuizPercentage calculates rounded percentage and handles edge cases',
      () {
        expect(ProgressUtils.getQuizPercentage(3, 4), 75);
        expect(ProgressUtils.getQuizPercentage(2, 3), 67);
        expect(ProgressUtils.getQuizPercentage(0, 4), 0);
        expect(ProgressUtils.getQuizPercentage(4, 4), 100);
        expect(ProgressUtils.getQuizPercentage(1, 0), 0);
        expect(ProgressUtils.getQuizPercentage(10, 4), 100);
      },
    );

    test('formatScore formats score with percentage', () {
      expect(ProgressUtils.formatScore(3, 4), '3/4 (75%)');
      expect(ProgressUtils.formatScore(0, 5), '0/5 (0%)');
    });

    test('getTopicStatus returns completed, inProgress, or notStarted', () {
      const completed = ['workplace_safety'];
      const scores = {'online_rights': 50, 'workplace_safety': 100};

      expect(
        ProgressUtils.getTopicStatus(
          topicId: 'workplace_safety',
          completedTopicIds: completed,
          quizScores: scores,
        ),
        TopicStatus.completed,
      );
      expect(
        ProgressUtils.getTopicStatus(
          topicId: 'online_rights',
          completedTopicIds: completed,
          quizScores: scores,
        ),
        TopicStatus.inProgress,
      );
      expect(
        ProgressUtils.getTopicStatus(
          topicId: 'traffic_rules',
          completedTopicIds: completed,
          quizScores: scores,
        ),
        TopicStatus.notStarted,
      );
    });

    test('topicStatusLabel returns human-readable labels', () {
      expect(
        ProgressUtils.topicStatusLabel(TopicStatus.notStarted),
        'Not Started',
      );
      expect(
        ProgressUtils.topicStatusLabel(TopicStatus.inProgress),
        'In Progress',
      );
      expect(
        ProgressUtils.topicStatusLabel(TopicStatus.completed),
        'Completed',
      );
    });

    test('formatDate and isActiveToday work with mock dates', () {
      final today = DateTime(2026, 12, 31, 10, 30);
      final sameDay = DateTime(2026, 12, 31, 22, 15);
      final yesterday = DateTime(2026, 12, 30, 10, 30);

      expect(ProgressUtils.formatDate(today), '2026-12-31');
      expect(ProgressUtils.isActiveToday(sameDay, now: today), isTrue);
      expect(ProgressUtils.isActiveToday(yesterday, now: today), isFalse);
      expect(ProgressUtils.isActiveToday(null, now: today), isFalse);
    });
  });
}
