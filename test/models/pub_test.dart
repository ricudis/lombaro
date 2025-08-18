import 'package:flutter_test/flutter_test.dart';
import 'package:lombaro/models/pub.dart';

void main() {
  group('Pub Model Tests', () {
    test('should create pub with required fields', () {
      const pub = Pub(
        id: 'test-id',
        name: 'Test Pub',
        address: '123 Test Street',
        hourlyRate: 20.0,
        minuteRate: 0.333,
        drinkPrice: 10.0,
        hostessIds: ['hostess1', 'hostess2'],
        menuItems: [],
      );

      expect(pub.id, equals('test-id'));
      expect(pub.name, equals('Test Pub'));
      expect(pub.address, equals('123 Test Street'));
      expect(pub.hourlyRate, equals(20.0));
      expect(pub.minuteRate, equals(0.333));
      expect(pub.drinkPrice, equals(10.0));
      expect(pub.hostessIds, equals(['hostess1', 'hostess2']));
      expect(pub.menuItems, isEmpty);
      expect(pub.totalSpent, equals(0.0));
      expect(pub.imagePath, isNull);
    });

    test('should create pub using factory method', () {
      final pub = Pub.create(
        name: 'Test Pub',
        address: '123 Test Street',
        hourlyRate: 25.0,
        drinkPrice: 12.0,
        hostessIds: ['hostess1'],
      );

      expect(pub.name, equals('Test Pub'));
      expect(pub.address, equals('123 Test Street'));
      expect(pub.hourlyRate, equals(25.0));
      expect(pub.minuteRate, equals(25.0 / 60.0)); // Calculated automatically
      expect(pub.drinkPrice, equals(12.0));
      expect(pub.hostessIds, equals(['hostess1']));
      expect(pub.id, isNotEmpty);
      expect(pub.menuItems, isEmpty);
      expect(pub.totalSpent, equals(0.0));
      expect(pub.imagePath, isNull);
    });

    test('should create pub with custom minute rate', () {
      final pub = Pub.create(
        name: 'Test Pub',
        address: '123 Test Street',
        hourlyRate: 30.0,
        minuteRate: 0.6, // Custom rate
        drinkPrice: 15.0,
      );

      expect(pub.hourlyRate, equals(30.0));
      expect(pub.minuteRate, equals(0.6)); // Should use custom rate
    });

    test('should copy pub with new values', () {
      const original = Pub(
        id: '1',
        name: 'Original Pub',
        address: 'Original Address',
        hourlyRate: 20.0,
        minuteRate: 0.333,
        drinkPrice: 10.0,
        hostessIds: ['hostess1'],
        menuItems: [],
      );

      final copied = original.copyWith(
        name: 'Updated Pub',
        address: 'Updated Address',
        hourlyRate: 25.0,
        minuteRate: 0.417,
        drinkPrice: 12.0,
        hostessIds: ['hostess1', 'hostess2'],
        totalSpent: 150.0,
        imagePath: '/path/to/image.jpg',
      );

      expect(copied.name, equals('Updated Pub'));
      expect(copied.address, equals('Updated Address'));
      expect(copied.hourlyRate, equals(25.0));
      expect(copied.minuteRate, equals(0.417));
      expect(copied.drinkPrice, equals(12.0));
      expect(copied.hostessIds, equals(['hostess1', 'hostess2']));
      expect(copied.totalSpent, equals(150.0));
      expect(copied.imagePath, equals('/path/to/image.jpg'));
      expect(copied.id, equals('1')); // Should remain unchanged
    });

    test('should serialize and deserialize correctly', () {
      final menuItem = MenuItem.create(
        name: 'Test Drink',
        price: 8.0,
        category: ItemCategory.drink,
      );

      final pub = Pub.create(
        name: 'Test Pub',
        address: '123 Test Street',
        hourlyRate: 20.0,
        drinkPrice: 10.0,
        hostessIds: ['hostess1'],
        menuItems: [menuItem],
        imagePath: '/path/to/image.jpg',
      );

      final json = pub.toJson();
      final deserialized = Pub.fromJson(json);

      expect(deserialized.id, equals(pub.id));
      expect(deserialized.name, equals(pub.name));
      expect(deserialized.address, equals(pub.address));
      expect(deserialized.hourlyRate, equals(pub.hourlyRate));
      expect(deserialized.minuteRate, equals(pub.minuteRate));
      expect(deserialized.drinkPrice, equals(pub.drinkPrice));
      expect(deserialized.hostessIds, equals(pub.hostessIds));
      expect(deserialized.menuItems.length, equals(pub.menuItems.length));
      expect(deserialized.totalSpent, equals(pub.totalSpent));
      expect(deserialized.imagePath, equals(pub.imagePath));
    });

    test('should handle missing optional fields in JSON', () {
      final json = {
        'id': 'test-id',
        'name': 'Test Pub',
        'address': '123 Test Street',
        'hourlyRate': 20.0,
        'minuteRate': 0.333,
        'drinkPrice': 10.0,
        'hostessIds': ['hostess1'],
        'menuItems': [],
      };

      final pub = Pub.fromJson(json);

      expect(pub.totalSpent, equals(0.0)); // Default value
      expect(pub.imagePath, isNull); // Default value
    });

    test('should calculate service cost correctly', () {
      final pub = Pub.create(
        name: 'Test Pub',
        address: '123 Test Street',
        hourlyRate: 30.0, // 0.5 per minute
        drinkPrice: 10.0,
      );

      // 2 hours = 120 minutes
      final duration = Duration(hours: 2);
      final cost = pub.calculateServiceCost(duration);

      expect(cost, equals(60.0)); // 120 minutes * 0.5 per minute
    });

    test('should calculate service cost for partial hours', () {
      final pub = Pub.create(
        name: 'Test Pub',
        address: '123 Test Street',
        hourlyRate: 24.0, // 0.4 per minute
        drinkPrice: 10.0,
      );

      // 1 hour 30 minutes = 90 minutes
      final duration = Duration(hours: 1, minutes: 30);
      final cost = pub.calculateServiceCost(duration);

      expect(cost, equals(36.0)); // 90 minutes * 0.4 per minute
    });

    test('should check if pub uses tiered pricing', () {
      // Pub with tiered pricing
      final tieredPub = Pub.create(
        name: 'Tiered Pub',
        address: '123 Tiered Street',
        initialMinutes: 30,
        initialCost: 20.0,
        subsequentRatePerMinute: 0.5,
      );
      expect(tieredPub.usesTieredPricing, isTrue);

      // Pub without tiered pricing
      final regularPub = Pub.create(
        name: 'Regular Pub',
        address: '456 Regular Street',
      );
      expect(regularPub.usesTieredPricing, isFalse);

      // Pub with partial tiered pricing (should be false)
      final partialPub = Pub.create(
        name: 'Partial Pub',
        address: '789 Partial Street',
        initialMinutes: 30,
        initialCost: 0.0, // Invalid
        subsequentRatePerMinute: 0.5,
      );
      expect(partialPub.usesTieredPricing, isFalse);
    });

    test('should calculate tiered service cost correctly', () {
      final pub = Pub.create(
        name: 'Tiered Pub',
        address: '123 Tiered Street',
        initialMinutes: 30,
        initialCost: 20.0,
        subsequentRatePerMinute: 0.5,
      );

      // Within initial period
      final shortDuration = Duration(minutes: 15);
      final shortCost = pub.calculateTieredServiceCost(shortDuration);
      expect(shortCost, equals(20.0));

      // Exactly at initial period
      final exactDuration = Duration(minutes: 30);
      final exactCost = pub.calculateTieredServiceCost(exactDuration);
      expect(exactCost, equals(20.0));

      // Beyond initial period
      final longDuration = Duration(minutes: 90);
      final longCost = pub.calculateTieredServiceCost(longDuration);
      // Initial 30 minutes: $20.00
      // Remaining 60 minutes: 60 * $0.50 = $30.00
      // Total: $50.00
      expect(longCost, equals(50.0));
    });

    test('should serialize and deserialize tiered pricing correctly', () {
      final pub = Pub.create(
        name: 'Tiered Pub',
        address: '123 Tiered Street',
        initialMinutes: 30,
        initialCost: 20.0,
        subsequentRatePerMinute: 0.5,
      );

      final json = pub.toJson();
      final deserialized = Pub.fromJson(json);

      expect(deserialized.initialMinutes, equals(30));
      expect(deserialized.initialCost, equals(20.0));
      expect(deserialized.subsequentRatePerMinute, equals(0.5));
      expect(deserialized.usesTieredPricing, isTrue);
    });
  });

  group('MenuItem Model Tests', () {
    test('should create menu item with required fields', () {
      const menuItem = MenuItem(
        id: 'test-id',
        name: 'Test Drink',
        price: 8.0,
        category: ItemCategory.drink,
      );

      expect(menuItem.id, equals('test-id'));
      expect(menuItem.name, equals('Test Drink'));
      expect(menuItem.price, equals(8.0));
      expect(menuItem.category, equals(ItemCategory.drink));
    });

    test('should create menu item using factory method', () {
      final menuItem = MenuItem.create(
        name: 'Test Food',
        price: 15.0,
        category: ItemCategory.food,
      );

      expect(menuItem.name, equals('Test Food'));
      expect(menuItem.price, equals(15.0));
      expect(menuItem.category, equals(ItemCategory.food));
      expect(menuItem.id, isNotEmpty);
    });

    test('should copy menu item with new values', () {
      const original = MenuItem(
        id: '1',
        name: 'Original Item',
        price: 10.0,
        category: ItemCategory.drink,
      );

      final copied = original.copyWith(
        name: 'Updated Item',
        price: 12.0,
        category: ItemCategory.food,
      );

      expect(copied.name, equals('Updated Item'));
      expect(copied.price, equals(12.0));
      expect(copied.category, equals(ItemCategory.food));
      expect(copied.id, equals('1')); // Should remain unchanged
    });

    test('should serialize and deserialize correctly', () {
      final menuItem = MenuItem.create(
        name: 'Test Service',
        price: 25.0,
        category: ItemCategory.service,
      );

      final json = menuItem.toJson();
      final deserialized = MenuItem.fromJson(json);

      expect(deserialized.id, equals(menuItem.id));
      expect(deserialized.name, equals(menuItem.name));
      expect(deserialized.price, equals(menuItem.price));
      expect(deserialized.category, equals(menuItem.category));
    });
  });

  group('ItemCategory Enum Tests', () {
    test('should have all expected categories', () {
      expect(ItemCategory.values, hasLength(6));
      expect(ItemCategory.values, contains(ItemCategory.drink));
      expect(ItemCategory.values, contains(ItemCategory.food));
      expect(ItemCategory.values, contains(ItemCategory.service));
      expect(ItemCategory.values, contains(ItemCategory.hostessTime));
      expect(ItemCategory.values, contains(ItemCategory.hostessDrink));
      expect(ItemCategory.values, contains(ItemCategory.hostessTip));
    });

    test('should convert to and from string correctly', () {
      for (final category in ItemCategory.values) {
        final categoryString = category.name;
        final convertedCategory = ItemCategory.values.firstWhere(
          (e) => e.name == categoryString,
        );
        expect(convertedCategory, equals(category));
      }
    });
  });
}
