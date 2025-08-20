import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lombaro/widgets/pub_form_dialog.dart';
import 'package:lombaro/models/models.dart';
import '../utils/test_utils.dart';

void main() {
  group('PubFormDialog Widget Tests', () {
    late ProviderContainer container;

    setUp(() {
      container = TestUtils.createTestContainer();
    });

    tearDown(() {
      container.dispose();
    });

    Widget createTestWidget({Pub? pub}) {
      return MaterialApp(
        home: ProviderScope(
          parent: container,
          child: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) => PubFormDialog(pub: pub),
                  );
                },
                child: const Text('Show Dialog'),
              ),
            ),
          ),
        ),
      );
    }

    testWidgets('should display tiered pricing section',
        (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());

      // Open the dialog
      await tester.tap(find.text('Show Dialog'));
      await tester.pumpAndSettle();

      // Check that tiered pricing section is present
      expect(find.text('Tiered Hostess Pricing'), findsOneWidget);
      expect(
          find.text(
              'Enable tiered pricing: First X minutes cost \$Y, then \$Z per minute'),
          findsOneWidget);
    });

    testWidgets('should display basic pub form fields',
        (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());

      // Open the dialog
      await tester.tap(find.text('Show Dialog'));
      await tester.pumpAndSettle();

      // Check that basic form fields are present
      expect(find.text('Pub Name'), findsOneWidget);
      expect(find.text('Address'), findsOneWidget);
      expect(find.text('Hourly Rate (\$)'), findsOneWidget);
      expect(find.text('Drink Price (\$)'), findsOneWidget);
    });

    testWidgets('should show tiered pricing toggle',
        (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());

      // Open the dialog
      await tester.tap(find.text('Show Dialog'));
      await tester.pumpAndSettle();

      // Check that the toggle switch is present
      expect(find.byType(Switch), findsOneWidget);
    });

    testWidgets('should load existing pub data when editing',
        (WidgetTester tester) async {
      final existingPub = Pub.create(
        name: 'Test Pub',
        address: '123 Test Street',
        initialMinutes: 30,
        initialCost: 20.0,
        subsequentRatePerMinute: 0.5,
      );

      await tester.pumpWidget(createTestWidget(pub: existingPub));

      // Open the dialog
      await tester.tap(find.text('Show Dialog'));
      await tester.pumpAndSettle();

      // Check that the dialog title shows "Edit Pub"
      expect(find.text('Edit Pub'), findsOneWidget);
    });
  });
}
