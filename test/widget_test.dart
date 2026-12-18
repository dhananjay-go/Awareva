import 'package:awareva_app/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('WelcomeScreen navigates to TopicListScreen and toggles bookmark',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Awareva'), findsOneWidget);
    expect(find.text('Know your rights. Learn safety.'), findsOneWidget);
    expect(find.text('Explore Topics'), findsOneWidget);

    await tester.tap(find.text('Explore Topics'));
    await tester.pumpAndSettle();

    expect(find.text('Legal Topics'), findsOneWidget);
    expect(find.text('Not Started (6)'), findsOneWidget);
    expect(find.text('Continue Learning (0)'), findsNothing);
    expect(find.text('Completed (0)'), findsNothing);
    expect(find.text('Consumer Protection'), findsOneWidget);
    expect(find.text('Not Started'), findsWidgets);

    await tester.tap(find.byIcon(Icons.star_border).first);
    await tester.pump();

    expect(find.byIcon(Icons.star), findsOneWidget);

    await tester.drag(find.byType(ListView).last, const Offset(0, -800));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Workplace Safety'));
    await tester.pumpAndSettle();

    expect(find.text('Examples'), findsOneWidget);
    expect(find.text('Key Points'), findsOneWidget);
    expect(find.text('Law References'), findsOneWidget);
    expect(find.text('Test Your Knowledge'), findsOneWidget);
    expect(find.text('Quick Reference'), findsOneWidget);

    await tester.ensureVisible(find.text('Quick Reference'));
    await tester.tap(find.text('Quick Reference'));
    await tester.pumpAndSettle();

    expect(find.text('Workplace Safety — Reference'), findsOneWidget);
    await tester.ensureVisible(find.text('Back to Topic'));
    await tester.tap(find.text('Back to Topic'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Test Your Knowledge'));
    await tester.tap(find.text('Test Your Knowledge'));
    await tester.pumpAndSettle();

    expect(find.text('Workplace Safety Quiz'), findsOneWidget);
    expect(find.text('Question 1 of 4'), findsOneWidget);

    // Select an incorrect option on Question 1
    await tester.tap(find.text('The employee must purchase it out of pocket'));
    await tester.pumpAndSettle();

    expect(find.text('Not quite right'), findsOneWidget);
    expect(find.textContaining('Employers have a legal duty'), findsOneWidget);
    expect(find.text('Next Question'), findsOneWidget);

    await tester.ensureVisible(find.text('Next Question'));
    await tester.tap(find.text('Next Question'));
    await tester.pumpAndSettle();

    expect(find.text('Question 2 of 4'), findsOneWidget);

    // Select the correct option on Question 2
    await tester.tap(
      find.text('Investigate and address the hazard without retaliating'),
    );
    await tester.pumpAndSettle();

    expect(find.text('Correct!'), findsOneWidget);

    // Finish remaining 2 questions
    await tester.ensureVisible(find.text('Next Question'));
    await tester.tap(find.text('Next Question'));
    await tester.pumpAndSettle();

    await tester.tap(
      find.text('When the task poses an imminent danger to life or health'),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Next Question'));
    await tester.tap(find.text('Next Question'));
    await tester.pumpAndSettle();

    await tester.tap(
      find.text('To support medical care and statutory compensation claims'),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Finish Quiz'));
    await tester.tap(find.text('Finish Quiz'));
    await tester.pumpAndSettle();

    expect(find.text('Quiz Complete'), findsOneWidget);
    expect(find.text('3 / 4'), findsOneWidget);
    expect(find.text('75%'), findsOneWidget);
    expect(find.text('Retry Quiz'), findsOneWidget);
    expect(find.text('Back to Topic'), findsOneWidget);

    await tester.ensureVisible(find.text('Retry Quiz'));
    await tester.tap(find.text('Retry Quiz'));
    await tester.pumpAndSettle();

    expect(find.text('Question 1 of 4'), findsOneWidget);
  });

  testWidgets('TopicListScreen filters by search query and category chips',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.tap(find.text('Explore Topics'));
    await tester.pumpAndSettle();

    // Filter by category chip
    await tester.tap(find.widgetWithText(ChoiceChip, 'Digital & Privacy'));
    await tester.pumpAndSettle();
    expect(find.text('Online Rights'), findsOneWidget);
    expect(find.text('Workplace Safety'), findsNothing);

    // Reset to All
    await tester.tap(find.widgetWithText(ChoiceChip, 'All'));
    await tester.pumpAndSettle();
    expect(find.text('Consumer Protection'), findsOneWidget);

    // Case-insensitive search
    await tester.enterText(find.byType(TextField), 'helmet');
    await tester.pumpAndSettle();
    expect(find.text('No topics match your search'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'TRAFFIC');
    await tester.pumpAndSettle();
    expect(find.text('Traffic Rules'), findsOneWidget);
    expect(find.text('Online Rights'), findsNothing);
  });

  testWidgets('TopicDetailScreen disables quiz button when no quiz exists',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.tap(find.text('Explore Topics'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Right to Information');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Right to Information').last);
    await tester.pumpAndSettle();

    expect(find.text('Quiz coming soon'), findsOneWidget);
    expect(find.text('Test Your Knowledge'), findsNothing);
  });
}
