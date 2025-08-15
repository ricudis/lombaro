import 'package:flutter_test/flutter_test.dart';
import 'package:lombaro/models/order.dart';
import 'package:lombaro/models/order_item.dart';
import 'package:lombaro/models/pub.dart';

void main() {
  group('Order Model Tests', () {
    test('should create order with required fields', () {
      final timestamp = DateTime(2024, 1, 1, 10, 0);
      final order = Order(
        id: 'test-id',
        hostessId: 'hostess-1',
        items: [],
        timestamp: timestamp,
      );

      expect(order.id, equals('test-id'));
      expect(order.hostessId, equals('hostess-1'));
      expect(order.items, isEmpty);
      expect(order.timestamp, equals(timestamp));
    });

    test('should create order using factory method', () {
      final order = Order.create(hostessId: 'hostess-1');

      expect(order.hostessId, equals('hostess-1'));
      expect(order.id, isNotEmpty);
      expect(order.timestamp, isA<DateTime>());
      expect(order.items, isEmpty);
    });

    test('should create order with items using factory method', () {
      final menuItem = MenuItem.create(
        name: 'Test Drink',
        price: 8.0,
        category: ItemCategory.drink,
      );
      final orderItem = OrderItem.create(menuItem: menuItem, quantity: 2);

      final order = Order.create(
        hostessId: 'hostess-1',
        items: [orderItem],
      );

      expect(order.hostessId, equals('hostess-1'));
      expect(order.items.length, equals(1));
      expect(order.items.first, equals(orderItem));
    });

    test('should copy order with new values', () {
      final timestamp = DateTime(2024, 1, 1, 10, 0);
      final original = Order(
        id: '1',
        hostessId: 'hostess-1',
        items: [],
        timestamp: timestamp,
      );

      final copied = original.copyWith(
        hostessId: 'hostess-2',
        timestamp: DateTime(2024, 1, 1, 11, 0),
      );

      expect(copied.hostessId, equals('hostess-2'));
      expect(copied.timestamp, equals(DateTime(2024, 1, 1, 11, 0)));
      expect(copied.id, equals('1')); // Should remain unchanged
      expect(copied.items, isEmpty); // Should remain unchanged
    });

    test('should serialize and deserialize correctly', () {
      final timestamp = DateTime(2024, 1, 1, 10, 0);
      final menuItem = MenuItem.create(
        name: 'Test Drink',
        price: 8.0,
        category: ItemCategory.drink,
      );
      final orderItem = OrderItem.create(menuItem: menuItem, quantity: 2);

      final order = Order(
        id: 'test-id',
        hostessId: 'hostess-1',
        items: [orderItem],
        timestamp: timestamp,
      );

      final json = order.toJson();
      final deserialized = Order.fromJson(json);

      expect(deserialized.id, equals(order.id));
      expect(deserialized.hostessId, equals(order.hostessId));
      expect(deserialized.timestamp, equals(order.timestamp));
      expect(deserialized.items.length, equals(order.items.length));
      expect(deserialized.items.first.id, equals(order.items.first.id));
    });

    test('should calculate total cost correctly', () {
      final menuItem1 = MenuItem.create(
        name: 'Drink 1',
        price: 8.0,
        category: ItemCategory.drink,
      );
      final menuItem2 = MenuItem.create(
        name: 'Drink 2',
        price: 10.0,
        category: ItemCategory.drink,
      );

      final orderItem1 = OrderItem.create(menuItem: menuItem1, quantity: 2);
      final orderItem2 = OrderItem.create(menuItem: menuItem2, quantity: 1);

      final order = Order.create(
        hostessId: 'hostess-1',
        items: [orderItem1, orderItem2],
      );

      final totalCost = order.totalCost;
      expect(totalCost, equals(26.0)); // (8.0 * 2) + (10.0 * 1)
    });

    test('should return zero cost for empty order', () {
      final order = Order.create(hostessId: 'hostess-1');
      final totalCost = order.totalCost;
      expect(totalCost, equals(0.0));
    });

    test('should add item to order', () {
      final menuItem = MenuItem.create(
        name: 'Test Drink',
        price: 8.0,
        category: ItemCategory.drink,
      );
      final orderItem = OrderItem.create(menuItem: menuItem, quantity: 1);

      final order = Order.create(hostessId: 'hostess-1');
      final updatedOrder = order.addItem(orderItem);

      expect(updatedOrder.items.length, equals(1));
      expect(updatedOrder.items.first, equals(orderItem));
      expect(updatedOrder.totalCost, equals(8.0));
    });

    test('should remove item from order', () {
      final menuItem1 = MenuItem.create(
        name: 'Drink 1',
        price: 8.0,
        category: ItemCategory.drink,
      );
      final menuItem2 = MenuItem.create(
        name: 'Drink 2',
        price: 10.0,
        category: ItemCategory.drink,
      );

      final orderItem1 = OrderItem.create(menuItem: menuItem1, quantity: 1);
      final orderItem2 = OrderItem.create(menuItem: menuItem2, quantity: 1);

      final order = Order.create(
        hostessId: 'hostess-1',
        items: [orderItem1, orderItem2],
      );

      final updatedOrder = order.removeItem(orderItem1.id);

      expect(updatedOrder.items.length, equals(1));
      expect(updatedOrder.items.first, equals(orderItem2));
      expect(updatedOrder.totalCost, equals(10.0));
    });

    test('should handle removing non-existent item', () {
      final menuItem = MenuItem.create(
        name: 'Test Drink',
        price: 8.0,
        category: ItemCategory.drink,
      );
      final orderItem = OrderItem.create(menuItem: menuItem, quantity: 1);

      final order = Order.create(
        hostessId: 'hostess-1',
        items: [orderItem],
      );

      final updatedOrder = order.removeItem('non-existent-id');

      expect(updatedOrder.items.length, equals(1));
      expect(updatedOrder.items.first, equals(orderItem));
      expect(updatedOrder.totalCost, equals(8.0));
    });
  });
}
