// This is a basic Flutter widget test for the Lombaro app.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lombaro/main.dart';
import 'package:lombaro/screens/home_screen.dart';
import 'utils/test_utils.dart';

void main() {
  testWidgets('Lombaro app smoke test', (WidgetTester tester) async {
    // Create a test container with TestDataService
    final container = TestUtils.createTestContainer();

    // Build our app and trigger a frame.
    await tester.pumpWidget(
      ProviderScope(
        parent: container,
        child: const LombaroApp(),
      ),
    );

    // Verify that the app title is displayed.
    expect(find.text('Lombaro - Pub Bill Manager'), findsOneWidget);

    // Verify that the home screen is loaded.
    expect(find.byType(HomeScreen), findsOneWidget);

    container.dispose();
  });
}
