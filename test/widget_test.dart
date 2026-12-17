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
    expect(find.text('Workplace Safety'), findsOneWidget);
    expect(find.text('Not Started'), findsWidgets);

    await tester.tap(find.byIcon(Icons.star_border).first);
    await tester.pump();

    expect(find.byIcon(Icons.star), findsOneWidget);
  });
}
