import 'package:awareva_app/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('WelcomeScreen renders Awareva branding and Explore Topics button',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Awareva'), findsOneWidget);
    expect(find.text('Know your rights. Learn safety.'), findsOneWidget);
    expect(find.text('Explore Topics'), findsOneWidget);
    expect(find.byIcon(Icons.balance), findsOneWidget);
  });
}
