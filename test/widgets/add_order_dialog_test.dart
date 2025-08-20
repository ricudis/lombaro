import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lombaro/widgets/add_order_dialog.dart';
import 'package:lombaro/models/models.dart';
import '../utils/test_utils.dart';

void main() {
  group('AddOrderDialog Widget Tests', () {
    late ProviderContainer container;
    late List<MenuItem> testMenuItems;

    setUp(() {
      container = TestUtils.createTestContainer();
      testMenuItems = [
        MenuItem.create(
          name: 'Test Drink',
          price: 10.0,
          category: ItemCategory.drink,
        ),
        MenuItem.create(
          name: 'Test Food',
          price: 15.0,
          category: ItemCategory.food,
        ),
      ];
    });

    tearDown(() {
      container.dispose();
    });

    Widget createTestWidget() {
      return MaterialApp(
        home: ProviderScope(
          parent: container,
          child: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) => AddOrderDialog(
                      menuItems: testMenuItems,
                    ),
                  );
                },
                child: const Text('Show Dialog'),
              ),
            ),
          ),
        ),
      );
    }

    testWidgets('should display menu items in dialog',
        (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());

      // Open the dialog
      await tester.tap(find.text('Show Dialog'));
      await tester.pumpAndSettle();

      // Check that menu items are displayed
      expect(find.text('Test Drink'), findsOneWidget);
      expect(find.text('Test Food'), findsOneWidget);
      expect(find.text('Add Custom Item:'), findsOneWidget);
    });

    testWidgets('should show custom item section', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());

      // Open the dialog
      await tester.tap(find.text('Show Dialog'));
      await tester.pumpAndSettle();

      // Check that custom item section is present
      expect(find.text('Add Custom Item:'), findsOneWidget);
      expect(find.byIcon(Icons.add_circle), findsOneWidget);
    });

    testWidgets('should open custom item dialog when add button is pressed',
        (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());

      // Open the main dialog
      await tester.tap(find.text('Show Dialog'));
      await tester.pumpAndSettle();

      // Tap the add custom item button
      await tester.tap(find.byIcon(Icons.add_circle));
      await tester.pumpAndSettle();

      // Check that custom item dialog is shown
      expect(find.text('Add Custom Item'), findsOneWidget);
      expect(find.text('Item Name'), findsOneWidget);
      expect(find.text('Price'), findsOneWidget);
      expect(find.text('Category'), findsOneWidget);
      expect(find.text('Quantity'), findsOneWidget);
    });

    testWidgets('should show custom item dialog with form fields',
        (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());

      // Open the main dialog
      await tester.tap(find.text('Show Dialog'));
      await tester.pumpAndSettle();

      // Open custom item dialog
      await tester.tap(find.byIcon(Icons.add_circle));
      await tester.pumpAndSettle();

      // Check that all form fields are present
      expect(find.text('Add Custom Item'), findsOneWidget);
      expect(find.text('Item Name'), findsOneWidget);
      expect(find.text('Price'), findsOneWidget);
      expect(find.text('Category'), findsOneWidget);
      expect(find.text('Quantity'), findsOneWidget);
      expect(find.text('Add Item'), findsOneWidget);
      expect(find.text('Cancel'),
          findsNWidgets(2)); // One in main dialog, one in custom dialog
    });
  });
}
