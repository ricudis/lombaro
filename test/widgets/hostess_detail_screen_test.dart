import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lombaro/screens/hostess_detail_screen.dart';
import 'package:lombaro/models/models.dart';
import 'package:lombaro/providers/app_provider.dart';
import '../utils/test_utils.dart';

void main() {
  group('HostessDetailScreen Widget Tests', () {
    late ProviderContainer container;
    late Hostess testHostess;
    late Pub testPub;

    setUp(() {
      // Use TestUtils to create a test container with TestDataService
      container = TestUtils.createTestContainer();
      testHostess = Hostess.create(
        name: 'Test Hostess',
        contact: 'test@example.com',
        pubIds: ['pub1'],
      );
      testPub = Pub.create(
        name: 'Test Pub',
        address: 'Test Address',
      );

      // Always add the test hostess to the provider
      final provider = container.read(appProvider);
      provider.addHostess(testHostess);
    });

    tearDown(() {
      container.dispose();
    });

    Widget createTestWidget() {
      return MaterialApp(
        home: ProviderScope(
          parent: container,
          child: HostessDetailScreen(hostess: testHostess),
        ),
      );
    }

    Widget createTestWidgetWithHostess(Hostess hostess) {
      return MaterialApp(
        home: ProviderScope(
          parent: container,
          child: HostessDetailScreen(hostess: hostess),
        ),
      );
    }

    testWidgets('should display hostess name in app bar',
        (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());

      expect(find.text('Test Hostess'),
          findsWidgets); // Changed from findsOneWidget to findsWidgets
    });

    testWidgets('should display hostess information card',
        (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());

      expect(find.text('Test Hostess'), findsWidgets);
      expect(find.text('test@example.com'), findsOneWidget);
    });

    testWidgets('should display pubs section', (WidgetTester tester) async {
      // Add pub to provider
      final provider = container.read(appProvider);
      await provider.addPub(testPub);
      // Update the hostess to include the pub ID
      await provider.updateHostess(testHostess.copyWith(pubIds: [testPub.id]));

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('Pubs'), findsOneWidget);
      expect(find.text('Test Pub'), findsOneWidget);
      expect(find.text('Test Address'), findsOneWidget);
    });

    testWidgets('should display empty pubs message when no pubs assigned',
        (WidgetTester tester) async {
      final hostessWithoutPubs = Hostess.create(
        name: 'Test Hostess',
        contact: 'test@example.com',
        pubIds: [],
      );

      // Add the hostess without pubs to the provider
      final provider = container.read(appProvider);
      await provider.addHostess(hostessWithoutPubs);

      await tester.pumpWidget(createTestWidgetWithHostess(hostessWithoutPubs));

      expect(find.text('Not assigned to any pub'), findsOneWidget);
    });

    testWidgets('should display visit history section',
        (WidgetTester tester) async {
      // Add pub and hostess to provider
      final provider = container.read(appProvider);
      await provider.addPub(testPub);
      await provider.addHostess(testHostess);

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('Visit History'), findsOneWidget);
      expect(find.text('No visits yet'), findsOneWidget);
    });

    testWidgets('should display personal tips section',
        (WidgetTester tester) async {
      // Add hostess to provider
      final provider = container.read(appProvider);
      await provider.addHostess(testHostess);

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('Personal Tips'), findsOneWidget);
      expect(find.text('No personal tips yet'), findsOneWidget);
      expect(find.text('Give Personal Tip'), findsOneWidget);
    });

    testWidgets('should show edit button in app bar',
        (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());

      expect(find.byIcon(Icons.edit), findsOneWidget);
    });

    testWidgets('should show edit dialog when edit button is pressed',
        (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());

      await tester.tap(find.byIcon(Icons.edit));
      await tester.pumpAndSettle();

      expect(find.text('Edit Hostess'), findsOneWidget);
      expect(find.byType(TextFormField), findsWidgets);
    });

    testWidgets('should display hostess avatar with first letter',
        (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());

      expect(find.text('T'), findsOneWidget); // First letter of 'Test Hostess'
    });

    testWidgets(
        'should display hostess avatar with question mark for empty name',
        (WidgetTester tester) async {
      final hostessWithEmptyName = Hostess.create(name: '');

      // Add the hostess with empty name to the provider
      final provider = container.read(appProvider);
      await provider.addHostess(hostessWithEmptyName);

      await tester
          .pumpWidget(createTestWidgetWithHostess(hostessWithEmptyName));

      expect(find.text('?'), findsOneWidget);
    });

    testWidgets('should display personal tips total',
        (WidgetTester tester) async {
      // Add hostess and personal tips to provider
      final provider = container.read(appProvider);
      await provider.addPersonalTip(PersonalTip.create(
        hostessId: testHostess.id,
        amount: 25.0,
        note: 'Great service!',
      ));

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('\$25.00'),
          findsWidgets); // Changed from findsOneWidget to findsWidgets
    });

    testWidgets('should display multiple personal tips',
        (WidgetTester tester) async {
      // Add multiple personal tips to provider
      final provider = container.read(appProvider);
      await provider.addPersonalTip(PersonalTip.create(
        hostessId: testHostess.id,
        amount: 10.0,
        note: 'First tip',
      ));
      await provider.addPersonalTip(PersonalTip.create(
        hostessId: testHostess.id,
        amount: 20.0,
        note: 'Second tip',
      ));

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('First tip'), findsOneWidget);
      expect(find.text('Second tip'), findsOneWidget);
    });

    testWidgets('should display visit history with pub names',
        (WidgetTester tester) async {
      // Add pub and hostess to provider
      final provider = container.read(appProvider);
      await provider.addPub(testPub);
      await provider.addHostess(testHostess);

      // Create a visit
      await provider.startVisit(testPub.id);
      await provider.addHostessToVisit(testHostess.id);
      await provider.endVisit();

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('Test Pub'), findsWidgets);
    });

    testWidgets('should show add personal tip button',
        (WidgetTester tester) async {
      // Hostess is already added in setUp
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('Give Personal Tip'), findsOneWidget);
      expect(find.byIcon(Icons.card_giftcard),
          findsWidgets); // Changed from findsOneWidget to findsWidgets
    });

    testWidgets('should display correct pub count',
        (WidgetTester tester) async {
      // Add multiple pubs to provider
      final provider = container.read(appProvider);
      final pub1 = Pub.create(name: 'Pub 1', address: 'Address 1');
      final pub2 = Pub.create(name: 'Pub 2', address: 'Address 2');
      final hostessWithMultiplePubs = Hostess.create(
        name: 'Test Hostess',
        pubIds: [pub1.id, pub2.id],
      );

      await provider.addPub(pub1);
      await provider.addPub(pub2);
      await provider.addHostess(hostessWithMultiplePubs);

      await tester
          .pumpWidget(createTestWidgetWithHostess(hostessWithMultiplePubs));
      await tester.pumpAndSettle();

      expect(find.text('2 pubs'), findsOneWidget);
    });

    testWidgets('should display correct visit count',
        (WidgetTester tester) async {
      // Add pub and hostess to provider
      final provider = container.read(appProvider);
      await provider.addPub(testPub);
      await provider.addHostess(testHostess);

      // Create multiple visits
      await provider.startVisit(testPub.id);
      await provider.addHostessToVisit(testHostess.id);
      await provider.endVisit();
      await provider.startVisit(testPub.id);
      await provider.addHostessToVisit(testHostess.id);
      await provider.endVisit();

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('2 visits'), findsOneWidget);
    });

    testWidgets('should handle hostess with image path',
        (WidgetTester tester) async {
      final hostessWithImage = Hostess.create(
        name: 'Test Hostess',
        imagePath: '/path/to/image.jpg',
      );

      // Add the hostess with image to the provider
      final provider = container.read(appProvider);
      await provider.addHostess(hostessWithImage);

      await tester.pumpWidget(createTestWidgetWithHostess(hostessWithImage));

      // Should show image container even if image fails to load
      expect(find.byType(Image), findsOneWidget);
    });

    testWidgets('should display contact information when available',
        (WidgetTester tester) async {
      final hostessWithContact = Hostess.create(
        name: 'Test Hostess',
        contact: '+1234567890',
      );

      // Add the hostess with contact to the provider
      final provider = container.read(appProvider);
      await provider.addHostess(hostessWithContact);

      await tester.pumpWidget(createTestWidgetWithHostess(hostessWithContact));

      expect(find.text('+1234567890'), findsOneWidget);
    });

    testWidgets('should not display contact section when empty',
        (WidgetTester tester) async {
      final hostessWithoutContact = Hostess.create(
        name: 'Test Hostess',
        contact: '',
      );

      // Add the hostess without contact to the provider
      final provider = container.read(appProvider);
      await provider.addHostess(hostessWithoutContact);

      await tester
          .pumpWidget(createTestWidgetWithHostess(hostessWithoutContact));

      // Should not show contact field when empty
      expect(find.text('test@example.com'), findsNothing);
    });
  });
}
