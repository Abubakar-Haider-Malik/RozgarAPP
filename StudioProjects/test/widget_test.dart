// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:service_hub/main.dart';

void main() {
  testWidgets('App splash screen smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const RozgarApp());

    // Verify that our app starts with the splash screen text.
    expect(find.text('Rozgar'), findsOneWidget);
    expect(find.text('SKILLED PEOPLE • REAL OPPORTUNITIES'), findsOneWidget);

    // After 3 seconds, it should transition to /welcome
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    // Verify that we navigated to the 'Welcome' screen.
    expect(find.text('Welcome to Rozgar'), findsWidgets);
  });
}
