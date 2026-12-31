import 'package:flutter_test/flutter_test.dart';

import 'package:rainwater_calculator/app.dart';

void main() {
  testWidgets('Welcome screen renders Awareva actions', (tester) async {
    await tester.pumpWidget(const AwarevaApp());
    expect(find.text('Awareva'), findsOneWidget);
    expect(find.text('know your rights. Learn Safety.'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
    expect(find.text('Explore'), findsOneWidget);
  });
}
