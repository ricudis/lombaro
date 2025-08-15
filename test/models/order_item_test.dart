import 'package:flutter_test/flutter_test.dart';
import 'package:lombaro/models/order_item.dart';
import 'package:lombaro/models/pub.dart';

void main() {
  group('OrderItem Model Tests', () {
    test('should create order item with required fields', () {
      final timestamp = DateTime(2024, 1, 1, 10, 0);
      final orderItem = OrderItem(
        id: 'test-id',
        menuItemId: 'menu-1',
        name: 'Test Drink',
        price: 8.0,
        quantity: 2,
        category: ItemCategory.drink,
        timestamp: timestamp,
      );

      expect(orderItem.id, equals('test-id'));
      expect(orderItem.menuItemId, equals('menu-1'));
      expect(orderItem.name, equals('Test Drink'));
      expect(orderItem.price, equals(8.0));
      expect(orderItem.quantity, equals(2));
      expect(orderItem.category, equals(ItemCategory.drink));
      expect(orderItem.timestamp, equals(timestamp));
    });

    test('should create order item using factory method', () {
      final menuItem = MenuItem.create(
        name: 'Test Drink',
        price: 8.0,
        category: ItemCategory.drink,
      );

      final orderItem = OrderItem.create(
        menuItem: menuItem,
        quantity: 3,
      );

      expect(orderItem.menuItemId, equals(menuItem.id));
      expect(orderItem.name, equals(menuItem.name));
      expect(orderItem.price, equals(menuItem.price));
      expect(orderItem.category, equals(menuItem.category));
      expect(orderItem.quantity, equals(3));
      expect(orderItem.id, isNotEmpty);
      expect(orderItem.timestamp, isA<DateTime>());
    });

    test('should copy order item with new values', () {
      final timestamp = DateTime(2024, 1, 1, 10, 0);
      final original = OrderItem(
        id: '1',
        menuItemId: 'menu-1',
        name: 'Original Item',
        price: 8.0,
        quantity: 2,
        category: ItemCategory.drink,
        timestamp: timestamp,
      );

      final copied = original.copyWith(
        name: 'Updated Item',
        price: 10.0,
        quantity: 3,
        category: ItemCategory.food,
      );

      expect(copied.name, equals('Updated Item'));
      expect(copied.price, equals(10.0));
      expect(copied.quantity, equals(3));
      expect(copied.category, equals(ItemCategory.food));
      expect(copied.id, equals('1')); // Should remain unchanged
      expect(copied.menuItemId, equals('menu-1')); // Should remain unchanged
      expect(copied.timestamp, equals(timestamp)); // Should remain unchanged
    });

    test('should serialize and deserialize correctly', () {
      final timestamp = DateTime(2024, 1, 1, 10, 0);
      final orderItem = OrderItem(
        id: 'test-id',
        menuItemId: 'menu-1',
        name: 'Test Drink',
        price: 8.0,
        quantity: 2,
        category: ItemCategory.drink,
        timestamp: timestamp,
      );

      final json = orderItem.toJson();
      final deserialized = OrderItem.fromJson(json);

      expect(deserialized.id, equals(orderItem.id));
      expect(deserialized.menuItemId, equals(orderItem.menuItemId));
      expect(deserialized.name, equals(orderItem.name));
      expect(deserialized.price, equals(orderItem.price));
      expect(deserialized.quantity, equals(orderItem.quantity));
      expect(deserialized.category, equals(orderItem.category));
      expect(deserialized.timestamp, equals(orderItem.timestamp));
    });

    test('should calculate total cost correctly', () {
      final orderItem = OrderItem(
        id: 'test-id',
        menuItemId: 'menu-1',
        name: 'Test Drink',
        price: 8.0,
        quantity: 3,
        category: ItemCategory.drink,
        timestamp: DateTime.now(),
      );

      final totalCost = orderItem.totalCost;
      expect(totalCost, equals(24.0)); // 8.0 * 3
    });

    test('should calculate total cost for zero quantity', () {
      final orderItem = OrderItem(
        id: 'test-id',
        menuItemId: 'menu-1',
        name: 'Test Drink',
        price: 8.0,
        quantity: 0,
        category: ItemCategory.drink,
        timestamp: DateTime.now(),
      );

      final totalCost = orderItem.totalCost;
      expect(totalCost, equals(0.0)); // 8.0 * 0
    });

    test('should handle different item categories', () {
      final categories = [
        ItemCategory.drink,
        ItemCategory.food,
        ItemCategory.service,
        ItemCategory.hostessTime,
        ItemCategory.hostessDrink,
        ItemCategory.hostessTip,
      ];

      for (final category in categories) {
        final orderItem = OrderItem(
          id: 'test-id',
          menuItemId: 'menu-1',
          name: 'Test Item',
          price: 10.0,
          quantity: 1,
          category: category,
          timestamp: DateTime.now(),
        );

        expect(orderItem.category, equals(category));
        expect(orderItem.totalCost, equals(10.0));
      }
    });

    test('should handle edge cases for price and quantity', () {
      // Zero price
      final zeroPriceItem = OrderItem(
        id: 'test-id',
        menuItemId: 'menu-1',
        name: 'Free Item',
        price: 0.0,
        quantity: 5,
        category: ItemCategory.drink,
        timestamp: DateTime.now(),
      );
      expect(zeroPriceItem.totalCost, equals(0.0));

      // Negative price (edge case)
      final negativePriceItem = OrderItem(
        id: 'test-id',
        menuItemId: 'menu-1',
        name: 'Discount Item',
        price: -2.0,
        quantity: 3,
        category: ItemCategory.drink,
        timestamp: DateTime.now(),
      );
      expect(negativePriceItem.totalCost, equals(-6.0));

      // Large quantity
      final largeQuantityItem = OrderItem(
        id: 'test-id',
        menuItemId: 'menu-1',
        name: 'Bulk Item',
        price: 1.0,
        quantity: 1000,
        category: ItemCategory.drink,
        timestamp: DateTime.now(),
      );
      expect(largeQuantityItem.totalCost, equals(1000.0));
    });
  });
}
