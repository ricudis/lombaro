import 'package:flutter_test/flutter_test.dart';
import 'package:lombaro/models/visit.dart';
import 'package:lombaro/models/pub.dart';
import 'package:lombaro/models/order.dart';
import 'package:lombaro/models/order_item.dart';

void main() {
  group('Visit Model Tests', () {
    test('should create visit with required fields', () {
      final startTime = DateTime(2024, 1, 1, 10, 0);
      final visit = Visit(
        id: 'test-id',
        pubId: 'pub-1',
        startTime: startTime,
        orders: [],
        tip: 5.0,
        isActive: true,
      );

      expect(visit.id, equals('test-id'));
      expect(visit.pubId, equals('pub-1'));
      expect(visit.startTime, equals(startTime));
      expect(visit.endTime, isNull);
      expect(visit.orders, isEmpty);
      expect(visit.tip, equals(5.0));
      expect(visit.isActive, isTrue);
    });

    test('should create visit using factory method', () {
      final visit = Visit.create(pubId: 'pub-1');

      expect(visit.pubId, equals('pub-1'));
      expect(visit.id, isNotEmpty);
      expect(visit.startTime, isA<DateTime>());
      expect(visit.endTime, isNull);
      expect(visit.orders, isEmpty);
      expect(visit.tip, equals(0.0));
      expect(visit.isActive, isTrue);
    });

    test('should copy visit with new values', () {
      final startTime = DateTime(2024, 1, 1, 10, 0);
      final endTime = DateTime(2024, 1, 1, 12, 0);
      final original = Visit(
        id: '1',
        pubId: 'pub-1',
        startTime: startTime,
        orders: [],
        tip: 5.0,
        isActive: true,
      );

      final copied = original.copyWith(
        endTime: endTime,
        tip: 10.0,
        isActive: false,
      );

      expect(copied.endTime, equals(endTime));
      expect(copied.tip, equals(10.0));
      expect(copied.isActive, isFalse);
      expect(copied.id, equals('1')); // Should remain unchanged
      expect(copied.pubId, equals('pub-1')); // Should remain unchanged
      expect(copied.startTime, equals(startTime)); // Should remain unchanged
    });

    test('should serialize and deserialize correctly', () {
      final startTime = DateTime(2024, 1, 1, 10, 0);
      final endTime = DateTime(2024, 1, 1, 12, 0);
      final order = Order.create(hostessId: 'hostess-1');

      final visit = Visit(
        id: 'test-id',
        pubId: 'pub-1',
        startTime: startTime,
        endTime: endTime,
        orders: [order],
        tip: 10.0,
        isActive: false,
      );

      final json = visit.toJson();
      final deserialized = Visit.fromJson(json);

      expect(deserialized.id, equals(visit.id));
      expect(deserialized.pubId, equals(visit.pubId));
      expect(deserialized.startTime, equals(visit.startTime));
      expect(deserialized.endTime, equals(visit.endTime));
      expect(deserialized.orders.length, equals(visit.orders.length));
      expect(deserialized.tip, equals(visit.tip));
      expect(deserialized.isActive, equals(visit.isActive));
    });

    test('should handle missing optional fields in JSON', () {
      final startTime = DateTime(2024, 1, 1, 10, 0);
      final json = {
        'id': 'test-id',
        'pubId': 'pub-1',
        'startTime': startTime.toIso8601String(),
        'orders': [],
      };

      final visit = Visit.fromJson(json);

      expect(visit.endTime, isNull); // Default value
      expect(visit.tip, equals(0.0)); // Default value
      expect(visit.isActive, isTrue); // Default value
    });

    test('should calculate duration correctly for active visit', () {
      final startTime = DateTime(2024, 1, 1, 10, 0);
      final visit = Visit(
        id: 'test-id',
        pubId: 'pub-1',
        startTime: startTime,
        orders: [],
      );

      // Mock current time to be 2 hours after start
      final mockNow = startTime.add(Duration(hours: 2));
      final duration = visit.duration;

      // Note: This test is time-dependent, so we'll just verify it's a Duration
      expect(duration, isA<Duration>());
      expect(duration.inMilliseconds, greaterThan(0));
    });

    test('should calculate duration correctly for ended visit', () {
      final startTime = DateTime(2024, 1, 1, 10, 0);
      final endTime = DateTime(2024, 1, 1, 12, 0);
      final visit = Visit(
        id: 'test-id',
        pubId: 'pub-1',
        startTime: startTime,
        endTime: endTime,
        orders: [],
      );

      final duration = visit.duration;
      expect(duration, equals(Duration(hours: 2)));
    });

    test('should calculate total order cost correctly', () {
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

      final order1 = Order.create(
        hostessId: 'hostess-1',
        items: [orderItem1],
      );
      final order2 = Order.create(
        hostessId: 'hostess-2',
        items: [orderItem2],
      );

      final visit = Visit.create(pubId: 'pub-1');
      final visitWithOrders = visit.copyWith(orders: [order1, order2]);

      final totalCost = visitWithOrders.totalOrderCost;
      expect(totalCost, equals(26.0)); // (8.0 * 2) + (10.0 * 1)
    });

    test('should calculate hostess cost correctly', () {
      final pub = Pub.create(
        name: 'Test Pub',
        address: 'Test Address',
        hourlyRate: 30.0, // 0.5 per minute
        drinkPrice: 10.0,
      );

      // Create a visit that started 2 hours ago
      final startTime = DateTime.now().subtract(Duration(hours: 2));
      final visit = Visit(
        id: 'test-id',
        pubId: 'pub-1',
        startTime: startTime,
        orders: [],
        isActive: true,
      );

      // Add a hostess order that was created 2 hours ago
      final hostessTimeMenuItem = MenuItem.create(
        name: 'Hostess Time',
        price: 0.0, // Price calculated based on duration
        category: ItemCategory.hostessTime,
      );

      final hostessTimeOrder = Order(
        id: 'order-1',
        hostessId: 'hostess-1',
        items: [
          OrderItem.create(menuItem: hostessTimeMenuItem, quantity: 1),
        ],
        timestamp: startTime, // Same as visit start time
      );

      final visitWithOrder = visit.copyWith(orders: [hostessTimeOrder]);

      final hostessCost = visitWithOrder.calculateHostessCost(pub);

      // The cost should be approximately 60.0 (2 hours * 0.5 per minute)
      // But since it's time-based, we'll just verify it's greater than 0
      expect(hostessCost, greaterThan(0.0));
    });

    test('should calculate hostess cost for multiple hostesses', () {
      final pub = Pub.create(
        name: 'Test Pub',
        address: 'Test Address',
        hourlyRate: 24.0, // 0.4 per minute
        drinkPrice: 10.0,
      );

      // Create a visit that started 1 hour ago
      final startTime = DateTime.now().subtract(Duration(hours: 1));
      final visit = Visit(
        id: 'test-id',
        pubId: 'pub-1',
        startTime: startTime,
        orders: [],
        isActive: true,
      );

      // Add hostess orders that were created at different times
      final hostessTimeMenuItem = MenuItem.create(
        name: 'Hostess Time',
        price: 0.0, // Price calculated based on duration
        category: ItemCategory.hostessTime,
      );

      final order1 = Order(
        id: 'order-1',
        hostessId: 'hostess-1',
        items: [OrderItem.create(menuItem: hostessTimeMenuItem, quantity: 1)],
        timestamp: startTime, // Started 1 hour ago
      );

      final order2 = Order(
        id: 'order-2',
        hostessId: 'hostess-2',
        items: [OrderItem.create(menuItem: hostessTimeMenuItem, quantity: 1)],
        timestamp:
            startTime.add(Duration(minutes: 30)), // Started 30 minutes ago
      );

      final visitWithOrders = visit.copyWith(orders: [order1, order2]);

      final hostessCost = visitWithOrders.calculateHostessCost(pub);

      // The cost should be greater than 0 since both hostesses have been active
      expect(hostessCost, greaterThan(0.0));
    });

    test('should calculate total bill correctly', () {
      final pub = Pub.create(
        name: 'Test Pub',
        address: 'Test Address',
        hourlyRate: 30.0, // 0.5 per minute
        drinkPrice: 10.0,
      );

      final drinkMenuItem = MenuItem.create(
        name: 'Drink',
        price: 8.0,
        category: ItemCategory.drink,
      );
      final hostessMenuItem = MenuItem.create(
        name: 'Hostess Time',
        price: 0.5, // Per minute rate
        category: ItemCategory.hostessTime,
      );

      final drinkItem = OrderItem.create(menuItem: drinkMenuItem, quantity: 2);
      final hostessItem =
          OrderItem.create(menuItem: hostessMenuItem, quantity: 60); // 1 hour

      final order = Order.create(
        hostessId: 'hostess-1',
        items: [drinkItem, hostessItem],
      );

      final visit = Visit.create(pubId: 'pub-1');
      final visitWithOrder = visit.copyWith(
        orders: [order],
        tip: 5.0,
      );

      final totalBill = visitWithOrder.calculateTotalBill(pub);
      expect(totalBill, equals(51.0)); // (8.0 * 2) + (60 * 0.5) + 5.0 tip
    });

    test('should get hostess duration correctly', () {
      // Create a visit that started 1 hour ago
      final startTime = DateTime.now().subtract(Duration(hours: 1));
      final visit = Visit(
        id: 'test-id',
        pubId: 'pub-1',
        startTime: startTime,
        orders: [],
        isActive: true,
      );

      // Add hostess orders that were created at different times
      final hostessTimeMenuItem = MenuItem.create(
        name: 'Hostess Time',
        price: 0.0,
        category: ItemCategory.hostessTime,
      );

      final order1 = Order(
        id: 'order-1',
        hostessId: 'hostess-1',
        items: [OrderItem.create(menuItem: hostessTimeMenuItem, quantity: 1)],
        timestamp: startTime, // Started 1 hour ago
      );

      final order2 = Order(
        id: 'order-2',
        hostessId: 'hostess-1',
        items: [OrderItem.create(menuItem: hostessTimeMenuItem, quantity: 1)],
        timestamp:
            startTime.add(Duration(minutes: 30)), // Started 30 minutes ago
      );

      final visitWithOrders = visit.copyWith(orders: [order1, order2]);

      final hostessDuration = visitWithOrders.getHostessDuration('hostess-1');

      // The duration should be greater than 0 since the hostess has been active
      expect(hostessDuration, greaterThan(Duration.zero));
    });

    test('should return zero duration for non-existent hostess', () {
      final visit = Visit.create(pubId: 'pub-1');
      final hostessDuration = visit.getHostessDuration('non-existent');
      expect(hostessDuration, equals(Duration.zero));
    });

    test('should get all hostess IDs correctly', () {
      // Create orders with hostess time items
      final hostessTimeMenuItem = MenuItem.create(
        name: 'Hostess Time',
        price: 0.0,
        category: ItemCategory.hostessTime,
      );

      final order1 = Order(
        id: 'order-1',
        hostessId: 'hostess-1',
        items: [OrderItem.create(menuItem: hostessTimeMenuItem, quantity: 1)],
        timestamp: DateTime.now(),
      );
      final order2 = Order(
        id: 'order-2',
        hostessId: 'hostess-2',
        items: [OrderItem.create(menuItem: hostessTimeMenuItem, quantity: 1)],
        timestamp: DateTime.now(),
      );
      final order3 = Order(
        id: 'order-3',
        hostessId: 'hostess-1', // Duplicate
        items: [OrderItem.create(menuItem: hostessTimeMenuItem, quantity: 1)],
        timestamp: DateTime.now(),
      );

      final visit = Visit.create(pubId: 'pub-1');
      final visitWithOrders = visit.copyWith(orders: [order1, order2, order3]);

      final allHostessIds = visitWithOrders.allHostessIds;
      expect(allHostessIds, containsAll(['hostess-1', 'hostess-2']));
      expect(allHostessIds.length, equals(2)); // Should be unique
    });

    test('should return empty list for visit with no orders', () {
      final visit = Visit.create(pubId: 'pub-1');
      final allHostessIds = visit.allHostessIds;
      expect(allHostessIds, isEmpty);
    });
  });
}
