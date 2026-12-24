import 'package:awareva_app/data/sample_topics.dart';
import 'package:awareva_app/models/topic.dart';
import 'package:awareva_app/screens/reference_screen.dart';
import 'package:awareva_app/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const Topic _topicWithoutNotes = Topic(
  id: 'empty-topic',
  title: 'Empty Topic',
  category: 'Demo',
  summary: 'Only a summary is available.',
  explanation: 'No extra notes.',
);

const Topic _topicWithKeyPointsOnly = Topic(
  id: 'key-points-topic',
  title: 'Key Points Only',
  category: 'Demo',
  summary: 'Summary that should stay hidden.',
  explanation: 'Explanation that should stay hidden.',
  examples: <String>['Example that should stay hidden.'],
  keyPoints: <String>['First key point.', 'Second key point.'],
);

Future<void> _pumpReferenceFromHost(WidgetTester tester, Topic topic) async {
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
                    builder: (_) => ReferenceScreen(topic: topic),
                  ),
                );
              },
              child: const Text('Open Reference'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Open Reference'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows only Key Points and Law References with a back button', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final topic = sampleTopics.first;

    await _pumpReferenceFromHost(tester, topic);

    expect(find.byType(ReferenceScreen), findsOneWidget);
    expect(find.text('Quick Reference'), findsOneWidget);
    expect(find.text(topic.title), findsOneWidget);
    expect(find.text('Key Points'), findsOneWidget);
    for (final point in topic.keyPoints) {
      expect(find.text(point), findsOneWidget);
    }
    expect(find.text('Law References'), findsOneWidget);
    for (final reference in topic.lawReferences) {
      expect(find.text(reference), findsOneWidget);
    }

    // Detail-only content is not repeated in the compact reference view.
    expect(find.text(topic.summary), findsNothing);
    expect(find.text(topic.explanation), findsNothing);
    expect(find.text('Explanation'), findsNothing);
    expect(find.text('Examples'), findsNothing);
    for (final example in topic.examples) {
      expect(find.text(example), findsNothing);
    }

    expect(find.byType(BackButton), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    expect(find.byType(ReferenceScreen), findsNothing);
    expect(find.text('Open Reference'), findsOneWidget);
  });

  testWidgets('shows only the available section when a topic has key points '
      'without law references', (WidgetTester tester) async {
    await _pumpReferenceFromHost(tester, _topicWithKeyPointsOnly);

    expect(find.text('Key Points Only'), findsOneWidget);
    expect(find.text('Key Points'), findsOneWidget);
    expect(find.text('First key point.'), findsOneWidget);
    expect(find.text('Second key point.'), findsOneWidget);
    expect(find.text('Law References'), findsNothing);
    expect(find.text(_topicWithKeyPointsOnly.summary), findsNothing);
    expect(find.text(_topicWithKeyPointsOnly.explanation), findsNothing);
    expect(find.text(_topicWithKeyPointsOnly.examples.first), findsNothing);
  });

  testWidgets('handles topics without key points or law references', (
    WidgetTester tester,
  ) async {
    await _pumpReferenceFromHost(tester, _topicWithoutNotes);

    expect(find.text('Empty Topic'), findsOneWidget);
    expect(
      find.text('No quick reference notes for this topic.'),
      findsOneWidget,
    );
    expect(find.text('Key Points'), findsNothing);
    expect(find.text('Law References'), findsNothing);
    expect(find.text(_topicWithoutNotes.summary), findsNothing);
  });
}
