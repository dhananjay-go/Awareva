import 'package:awareva_app/data/sample_topics.dart';
import 'package:awareva_app/models/topic.dart';
import 'package:awareva_app/screens/quick_reference_screen.dart';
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
                    builder: (_) => QuickReferenceScreen(topic: topic),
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
  testWidgets('shows summary, key points, law references and back button', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final topic = sampleTopics.first;

    await _pumpReferenceFromHost(tester, topic);

    expect(find.byType(QuickReferenceScreen), findsOneWidget);
    expect(find.text('Quick Reference'), findsOneWidget);
    expect(find.text(topic.title), findsOneWidget);
    expect(find.text(topic.summary), findsOneWidget);
    expect(find.text('Key Points'), findsOneWidget);
    for (final point in topic.keyPoints) {
      expect(find.text(point), findsOneWidget);
    }
    expect(find.text('Law References'), findsOneWidget);
    for (final reference in topic.lawReferences) {
      expect(find.text(reference), findsOneWidget);
    }
    expect(find.byType(BackButton), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    expect(find.byType(QuickReferenceScreen), findsNothing);
    expect(find.text('Open Reference'), findsOneWidget);
  });

  testWidgets('Back to Topic button pops the screen', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await _pumpReferenceFromHost(tester, sampleTopics.first);

    await tester.tap(find.text('Back to Topic'));
    await tester.pumpAndSettle();

    expect(find.byType(QuickReferenceScreen), findsNothing);
    expect(find.text('Open Reference'), findsOneWidget);
  });

  testWidgets('handles topics without key points or law references', (
    WidgetTester tester,
  ) async {
    await _pumpReferenceFromHost(tester, _topicWithoutNotes);

    expect(find.text('Empty Topic'), findsOneWidget);
    expect(find.text('Only a summary is available.'), findsOneWidget);
    expect(
      find.text('No quick reference notes for this topic.'),
      findsOneWidget,
    );
    expect(find.text('Key Points'), findsNothing);
    expect(find.text('Law References'), findsNothing);
  });
}
