import 'package:flutter_test/flutter_test.dart';
import 'package:rainwater_calculator/data/data.dart';

void main() {
  group('Sample legal data', () {
    test('contains 6 legal topics with law references', () {
      expect(sampleLegalTopics.length, 6);
      for (final topic in sampleLegalTopics) {
        expect(topic.summary, isNotEmpty);
        expect(topic.explanation, isNotEmpty);
        expect(topic.examples, isNotEmpty);
        expect(topic.keyPoints, isNotEmpty);
        expect(topic.lawRefs, isNotEmpty);
      }
    });

    test('contains quiz questions for at least 3 topics', () {
      final topicIds = sampleQuizQuestions.map((q) => q.topicId).toSet();
      expect(topicIds.length, greaterThanOrEqualTo(3));
      for (final q in sampleQuizQuestions) {
        expect(q.options.length, 4);
        expect(q.correctIndex, inInclusiveRange(0, 3));
        expect(q.explanation, isNotEmpty);
      }
    });
  });
}
