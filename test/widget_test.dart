// This is a basic Flutter widget test for the CurFlut app.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:curflut_app/main.dart';
import 'package:curflut_app/screens/home_screen.dart';

void main() {
  testWidgets('CurFlut app smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const CurFlutApp());

    // Verify that the app title is displayed.
    expect(find.text('CurFlut - Pub Bill Manager'), findsOneWidget);

    // Verify that the home screen is loaded.
    expect(find.byType(HomeScreen), findsOneWidget);
  });
}
