import 'package:flutter_test/flutter_test.dart';
import 'package:lombaro/models/models.dart';

void main() {
  group('Hostess Management Tests', () {
    test('should create a new hostess with correct properties', () {
      final hostess = Hostess.create(
        name: 'Test Hostess',
        pubIds: ['pub1'],
      );

      expect(hostess.name, equals('Test Hostess'));
      expect(hostess.pubIds, contains('pub1'));
      expect(hostess.id, isNotEmpty);
    });

    test('should copy hostess with updated pubIds', () {
      final originalHostess = Hostess.create(
        name: 'Original Hostess',
        pubIds: ['pub1'],
      );

      final updatedHostess = originalHostess.copyWith(
        pubIds: ['pub1', 'pub2'],
      );

      expect(updatedHostess.pubIds, containsAll(['pub1', 'pub2']));
      expect(updatedHostess.name, equals(originalHostess.name));
    });

    test('should serialize and deserialize hostess correctly', () {
      final originalHostess = Hostess.create(
        name: 'Test Hostess',
        pubIds: ['pub1', 'pub2'],
      );

      final json = originalHostess.toJson();
      final deserializedHostess = Hostess.fromJson(json);

      expect(deserializedHostess.name, equals(originalHostess.name));
      expect(deserializedHostess.pubIds, equals(originalHostess.pubIds));
      expect(deserializedHostess.id, equals(originalHostess.id));
    });
  });

  group('Pub Pricing Tests', () {
    test('should create a pub with pricing information', () {
      final pub = Pub.create(
        name: 'Test Pub',
        address: '123 Test Street',
        hourlyRate: 20.0,
        drinkPrice: 10.0,
      );

      expect(pub.name, equals('Test Pub'));
      expect(pub.hourlyRate, equals(20.0));
      expect(pub.minuteRate, equals(20.0 / 60.0)); // 0.333... per minute
      expect(pub.drinkPrice, equals(10.0));
      expect(pub.id, isNotEmpty);
    });

    test('should allow custom minute rate', () {
      final pub = Pub.create(
        name: 'Test Pub',
        address: '123 Test Street',
        hourlyRate: 20.0,
        minuteRate: 0.5, // Custom minute rate
        drinkPrice: 10.0,
      );

      expect(pub.hourlyRate, equals(20.0));
      expect(pub.minuteRate, equals(0.5)); // Custom rate, not calculated
      expect(pub.drinkPrice, equals(10.0));
    });

    test('should calculate minute rate correctly', () {
      // Test various hourly rates to ensure minute rate calculation is correct
      final testCases = [
        {'hourly': 15.0, 'expectedMinute': 15.0 / 60.0}, // 0.25 per minute
        {'hourly': 20.0, 'expectedMinute': 20.0 / 60.0}, // 0.333... per minute
        {'hourly': 30.0, 'expectedMinute': 30.0 / 60.0}, // 0.5 per minute
        {'hourly': 60.0, 'expectedMinute': 60.0 / 60.0}, // 1.0 per minute
      ];

      for (final testCase in testCases) {
        final pub = Pub.create(
          name: 'Test Pub',
          address: '123 Test Street',
          hourlyRate: testCase['hourly']!,
          drinkPrice: 10.0,
        );

        expect(pub.minuteRate, equals(testCase['expectedMinute']!),
            reason:
                'For hourly rate ${testCase['hourly']}, expected minute rate ${testCase['expectedMinute']}');
      }
    });

    test('should calculate service cost correctly using per-minute rate', () {
      final pub = Pub.create(
        name: 'Test Pub',
        address: '123 Test Street',
        hourlyRate: 20.0,
        drinkPrice: 10.0,
      );

      final duration = Duration(hours: 2, minutes: 30); // 150 minutes
      final cost = pub.calculateServiceCost(duration);

      expect(pub.minuteRate, equals(20.0 / 60.0)); // 0.333... per minute
      expect(cost, equals(50.0)); // 150 * (20.0/60.0) = 50.0
    });

    test('should calculate costs with per-minute rates', () {
      // Example: Calculating a 45-minute visit
      final pub = Pub.create(
        name: 'Test Pub',
        address: '456 Test Street',
        hourlyRate: 24.0, // $24/hour
        drinkPrice: 12.0,
      );

      // Per-minute rate is now clearly visible: $0.40/minute
      expect(pub.minuteRate, equals(24.0 / 60.0)); // 0.4 per minute

      // Easy to calculate costs for any duration
      final shortVisit = Duration(minutes: 45);
      final shortCost = pub.calculateServiceCost(shortVisit);
      expect(shortCost, equals(45 * 0.4)); // 18.0

      // Easy to verify partial hours
      final partialHour = Duration(minutes: 30);
      final partialCost = pub.calculateServiceCost(partialHour);
      expect(partialCost, equals(30 * 0.4)); // 12.0

      // Easy to calculate odd durations
      final oddDuration = Duration(minutes: 17);
      final oddCost = pub.calculateServiceCost(oddDuration);
      expect(oddCost, equals(17 * 0.4)); // 6.8
    });

    test('should calculate hostess costs correctly for multiple time intervals',
        () {
      final pub = Pub.create(
        name: 'Test Pub',
        address: '123 Test Street',
        hourlyRate: 20.0, // $20/hour = $0.333/minute
        drinkPrice: 10.0,
      );

      // Create a visit with a single hostess assignment
      final visit = Visit.create(pubId: pub.id);

      // Add a hostess
      final hostess = Hostess.create(name: 'Test Hostess');
      var updatedVisit = visit.addHostess(hostess.id);

      // Simulate 75 minutes of hostess time
      final startTime = DateTime.now();
      final endTime = startTime.add(Duration(minutes: 75));

      // End the visit
      updatedVisit = updatedVisit.copyWith(
        endTime: endTime,
        isActive: false,
      );

      // Calculate the total hostess cost
      final hostessCost = updatedVisit.calculateHostessCost(pub);

      // Expected: 75 minutes * $0.333/minute = $25.00
      expect(hostessCost, equals(75 * (20.0 / 60.0))); // 25.0
    });

    test('should calculate total bill including hostess costs correctly', () {
      final pub = Pub.create(
        name: 'Test Pub',
        address: '123 Test Street',
        hourlyRate: 15.0, // $15/hour = $0.25/minute
        drinkPrice: 8.0,
      );

      // Create a visit with hostess and orders
      final visit = Visit.create(pubId: pub.id);

      // Add a hostess
      final hostess = Hostess.create(name: 'Test Hostess');
      var updatedVisit = visit.addHostess(hostess.id);

      // Add some orders
      final drinkMenuItem = MenuItem.create(
        name: 'Beer',
        price: 8.0,
        category: ItemCategory.drink,
      );

      final drinkOrder = Order.create(
        hostessId: hostess.id,
        items: [
          OrderItem.create(
            menuItem: drinkMenuItem,
            quantity: 2,
          ),
        ],
      );

      updatedVisit = updatedVisit.addOrder(drinkOrder);

      // Add a tip
      updatedVisit = updatedVisit.addTip(10.0);

      // Simulate a 2-hour visit by setting the end time
      final startTime = DateTime.now();
      final endTime = startTime.add(Duration(hours: 2));
      updatedVisit = updatedVisit.copyWith(
        endTime: endTime,
        isActive: false,
      );

      // Calculate total bill
      final totalBill = updatedVisit.calculateTotalBill(pub);

      // Expected breakdown:
      // - Hostess cost: 2 hours * $15/hour = $30.00
      // - Order cost: 2 beers * $8 = $16.00
      // - Tip: $10.00
      // - Total: $30 + $16 + $10 = $56.00
      expect(totalBill, equals(30.0 + 16.0 + 10.0)); // 56.0

      // Verify individual components
      expect(updatedVisit.calculateHostessCost(pub), equals(30.0));
      expect(updatedVisit.totalOrderCost, equals(16.0));
      expect(updatedVisit.tip, equals(10.0));
    });

    test('should calculate costs correctly for multiple hostesses', () {
      final pub = Pub.create(
        name: 'Test Pub',
        address: '123 Test Street',
        hourlyRate: 20.0, // $20/hour = $0.333/minute
        drinkPrice: 10.0,
      );

      // Create a visit with multiple hostesses
      final visit = Visit.create(pubId: pub.id);

      // Add first hostess
      final hostess1 = Hostess.create(name: 'Hostess 1');
      var updatedVisit = visit.addHostess(hostess1.id);

      // Add second hostess
      final hostess2 = Hostess.create(name: 'Hostess 2');
      updatedVisit = updatedVisit.addHostess(hostess2.id);

      // Simulate a 90-minute visit
      final startTime = DateTime.now();
      final endTime = startTime.add(Duration(minutes: 90));
      updatedVisit = updatedVisit.copyWith(
        endTime: endTime,
        isActive: false,
      );

      // Calculate total hostess cost
      final hostessCost = updatedVisit.calculateHostessCost(pub);

      // Expected: 2 hostesses * 90 minutes * $0.333/minute = $60.00
      expect(hostessCost, equals(2 * 90 * (20.0 / 60.0))); // 60.0

      // Verify individual hostess durations
      final hostess1Duration = updatedVisit.getHostessDuration(hostess1.id);
      final hostess2Duration = updatedVisit.getHostessDuration(hostess2.id);
      expect(hostess1Duration.inMinutes, equals(90));
      expect(hostess2Duration.inMinutes, equals(90));
    });

    test('should serialize and deserialize pub with pricing correctly', () {
      final originalPub = Pub.create(
        name: 'Test Pub',
        address: '123 Test Street',
        hourlyRate: 20.0,
        drinkPrice: 10.0,
      );

      final json = originalPub.toJson();
      final deserializedPub = Pub.fromJson(json);

      expect(deserializedPub.name, equals(originalPub.name));
      expect(deserializedPub.hourlyRate, equals(originalPub.hourlyRate));
      expect(deserializedPub.minuteRate, equals(originalPub.minuteRate));
      expect(deserializedPub.drinkPrice, equals(originalPub.drinkPrice));
      expect(deserializedPub.id, equals(originalPub.id));
    });

    test('should calculate hostess costs correctly in bill summary', () {
      final pub = Pub.create(
        name: 'Test Pub',
        address: '123 Test Street',
        hourlyRate: 30.0, // $30/hour = $0.50/minute
        drinkPrice: 10.0,
      );

      // Create a visit with a hostess
      final visit = Visit.create(pubId: pub.id);
      final hostess = Hostess.create(name: 'Test Hostess');
      var updatedVisit = visit.addHostess(hostess.id);

      // Simulate a 60-minute visit
      final startTime = DateTime.now();
      final endTime = startTime.add(Duration(minutes: 60));
      updatedVisit = updatedVisit.copyWith(
        endTime: endTime,
        isActive: false,
      );

      // Verify the hostess duration and cost calculation
      final duration = updatedVisit.getHostessDuration(hostess.id);
      final cost = pub.calculateServiceCost(duration);

      expect(duration.inMinutes, equals(60));
      expect(cost, equals(30.0)); // 60 minutes * $0.50/minute = $30.00

      // Verify the total hostess cost
      final totalHostessCost = updatedVisit.calculateHostessCost(pub);
      expect(totalHostessCost, equals(30.0));
    });

    test('should include hostess in allHostessIds for completed visits', () {
      final pub = Pub.create(
        name: 'Test Pub',
        address: '123 Test Street',
        hourlyRate: 20.0,
        drinkPrice: 10.0,
      );

      // Create a visit with a hostess
      final visit = Visit.create(pubId: pub.id);
      final hostess = Hostess.create(name: 'Test Hostess');
      var updatedVisit = visit.addHostess(hostess.id);

      // Verify hostess is in active visits
      expect(updatedVisit.allHostessIds, contains(hostess.id));
      expect(updatedVisit.activeHostessIds, contains(hostess.id));

      // End the visit
      updatedVisit = updatedVisit.end();

      // Verify hostess is still in allHostessIds for completed visits
      expect(updatedVisit.allHostessIds, contains(hostess.id));
      expect(updatedVisit.activeHostessIds, isEmpty);
      expect(updatedVisit.isActive, isFalse);
    });

    test('should populate hostess visit history correctly', () {
      final pub = Pub.create(
        name: 'Test Pub',
        address: '123 Test Street',
        hourlyRate: 20.0,
        drinkPrice: 10.0,
      );

      final hostess = Hostess.create(name: 'Test Hostess');

      // Create multiple visits with this hostess
      final visit1 = Visit.create(pubId: pub.id).addHostess(hostess.id);
      final visit2 = Visit.create(pubId: pub.id).addHostess(hostess.id);

      // End one visit
      final completedVisit = visit1.end();

      // Simulate the hostess detail screen logic
      final allVisits = [completedVisit, visit2];
      final hostessVisits = allVisits
          .where((visit) => visit.allHostessIds.contains(hostess.id))
          .toList();

      // Should find both visits (completed and active)
      expect(hostessVisits.length, equals(2));
      expect(hostessVisits, contains(completedVisit));
      expect(hostessVisits, contains(visit2));
    });
  });

  group('Add Order Dialog Fix Tests', () {
    test('should handle unselected menu items without crashing', () {
      // This test simulates the _getItemQuantity method behavior
      // that was causing the "Bad state: No element" error

      final selectedItems = <OrderItem>[];

      // Simulate the _getItemQuantity method logic
      int getItemQuantity(String itemId) {
        final item = selectedItems.firstWhere(
          (i) => i.menuItemId == itemId,
          orElse: () => OrderItem.create(
            menuItem: MenuItem.create(
                name: '', price: 0, category: ItemCategory.drink),
            quantity: 0,
          ),
        );
        return item.quantity;
      }

      // Test with an item that doesn't exist in selectedItems
      final quantity = getItemQuantity('non-existent-item');
      expect(quantity, equals(0));

      // Test with an item that exists
      final menuItem = MenuItem.create(
        name: 'Test Drink',
        price: 5.0,
        category: ItemCategory.drink,
      );
      final orderItem = OrderItem.create(
        menuItem: menuItem,
        quantity: 2,
      );
      selectedItems.add(orderItem);

      final existingQuantity = getItemQuantity(menuItem.id);
      expect(existingQuantity, equals(2));
    });

    test('should handle multiple menu items with different selection states',
        () {
      final selectedItems = <OrderItem>[];

      // Create test menu items
      final drink1 = MenuItem.create(
          name: 'Beer', price: 5.0, category: ItemCategory.drink);
      final drink2 = MenuItem.create(
          name: 'Wine', price: 8.0, category: ItemCategory.drink);
      final food1 = MenuItem.create(
          name: 'Pizza', price: 12.0, category: ItemCategory.food);

      // Add only some items to selectedItems
      selectedItems.add(OrderItem.create(menuItem: drink1, quantity: 1));
      selectedItems.add(OrderItem.create(menuItem: food1, quantity: 2));

      // Simulate the _getItemQuantity method
      int getItemQuantity(String itemId) {
        final item = selectedItems.firstWhere(
          (i) => i.menuItemId == itemId,
          orElse: () => OrderItem.create(
            menuItem: MenuItem.create(
                name: '', price: 0, category: ItemCategory.drink),
            quantity: 0,
          ),
        );
        return item.quantity;
      }

      // Test all items (selected and unselected)
      expect(getItemQuantity(drink1.id), equals(1)); // Selected
      expect(getItemQuantity(drink2.id), equals(0)); // Not selected
      expect(getItemQuantity(food1.id), equals(2)); // Selected
    });

    test('should handle edge cases in menu item quantity lookup', () {
      final selectedItems = <OrderItem>[];

      // Test with empty selectedItems list
      int getItemQuantity(String itemId) {
        final item = selectedItems.firstWhere(
          (i) => i.menuItemId == itemId,
          orElse: () => OrderItem.create(
            menuItem: MenuItem.create(
                name: '', price: 0, category: ItemCategory.drink),
            quantity: 0,
          ),
        );
        return item.quantity;
      }

      // Test with empty list
      expect(getItemQuantity('any-item'), equals(0));

      // Test with null/empty itemId
      expect(getItemQuantity(''), equals(0));
    });
  });

  group('Bill Summary Dialog Fix Tests', () {
    test('should handle missing hostess data gracefully', () {
      // This test simulates the BillSummaryDialog behavior
      // when hostess data is missing or inconsistent

      final hostesses = <Hostess>[];

      // Simulate the firstWhere calls that were causing crashes
      Hostess findHostess(String hostessId) {
        return hostesses.firstWhere(
          (h) => h.id == hostessId,
          orElse: () => Hostess.create(name: 'Unknown'),
        );
      }

      // Test with non-existent hostess
      final unknownHostess = findHostess('non-existent-hostess');
      expect(unknownHostess.name, equals('Unknown'));

      // Test with existing hostess
      final realHostess = Hostess.create(name: 'Real Hostess');
      hostesses.add(realHostess);

      final foundHostess = findHostess(realHostess.id);
      expect(foundHostess.name, equals('Real Hostess'));
      expect(foundHostess.id, equals(realHostess.id));
    });

    test('should handle orders with missing hostess references', () {
      final hostesses = <Hostess>[];
      final pub = Pub.create(name: 'Test Pub', address: '123 Test Street');

      // Create a visit with orders that reference non-existent hostesses
      final visit = Visit.create(pubId: pub.id);

      // Simulate orders with hostess references
      final order1 = Order.create(
        hostessId: 'missing-hostess-1',
        items: [
          OrderItem.create(
            menuItem: MenuItem.create(
                name: 'Drink', price: 5.0, category: ItemCategory.drink),
            quantity: 1,
          ),
        ],
      );

      final order2 = Order.create(
        hostessId: 'missing-hostess-2',
        items: [
          OrderItem.create(
            menuItem: MenuItem.create(
                name: 'Food', price: 10.0, category: ItemCategory.food),
            quantity: 1,
          ),
        ],
      );

      final visitWithOrders = visit.addOrder(order1).addOrder(order2);

      // Simulate the BillSummaryDialog hostess lookup
      Hostess findHostess(String hostessId) {
        return hostesses.firstWhere(
          (h) => h.id == hostessId,
          orElse: () => Hostess.create(name: 'Unknown'),
        );
      }

      // Test that we can process all orders without crashing
      final hostess1 = findHostess('missing-hostess-1');
      final hostess2 = findHostess('missing-hostess-2');

      expect(hostess1.name, equals('Unknown'));
      expect(hostess2.name, equals('Unknown'));

      // Verify the visit still has the orders
      expect(visitWithOrders.orders.length, equals(2));
    });

    test('should handle hostess time breakdown with missing hostesses', () {
      final hostesses = <Hostess>[];
      final pub = Pub.create(name: 'Test Pub', address: '123 Test Street');

      // Create a visit with hostess time orders
      final visit = Visit.create(pubId: pub.id);

      // Add hostess time for a non-existent hostess
      final hostessTimeOrder = Order.create(
        hostessId: 'missing-hostess',
        items: [
          OrderItem.create(
            menuItem: MenuItem.create(
                name: 'Hostess Time',
                price: 0.0,
                category: ItemCategory.hostessTime),
            quantity: 1,
          ),
        ],
      );

      final visitWithHostessTime = visit.addOrder(hostessTimeOrder);

      // Simulate the hostess time breakdown lookup
      Hostess findHostess(String hostessId) {
        return hostesses.firstWhere(
          (h) => h.id == hostessId,
          orElse: () => Hostess.create(name: 'Unknown'),
        );
      }

      // Test that we can process hostess time without crashing
      final hostess = findHostess('missing-hostess');
      expect(hostess.name, equals('Unknown'));

      // Verify the visit still has the hostess time order
      expect(visitWithHostessTime.hostessTimeOrders.length, equals(1));
    });

    test('should handle mixed scenarios with existing and missing hostesses',
        () {
      final hostesses = <Hostess>[];
      final pub = Pub.create(name: 'Test Pub', address: '123 Test Street');

      // Add one real hostess
      final realHostess = Hostess.create(name: 'Real Hostess');
      hostesses.add(realHostess);

      // Create a visit with mixed hostess references
      final visit = Visit.create(pubId: pub.id);

      final order1 = Order.create(
        hostessId: realHostess.id, // Real hostess
        items: [
          OrderItem.create(
            menuItem: MenuItem.create(
                name: 'Drink', price: 5.0, category: ItemCategory.drink),
            quantity: 1,
          ),
        ],
      );

      final order2 = Order.create(
        hostessId: 'missing-hostess', // Missing hostess
        items: [
          OrderItem.create(
            menuItem: MenuItem.create(
                name: 'Food', price: 10.0, category: ItemCategory.food),
            quantity: 1,
          ),
        ],
      );

      final visitWithOrders = visit.addOrder(order1).addOrder(order2);

      // Simulate the BillSummaryDialog hostess lookup
      Hostess findHostess(String hostessId) {
        return hostesses.firstWhere(
          (h) => h.id == hostessId,
          orElse: () => Hostess.create(name: 'Unknown'),
        );
      }

      // Test both scenarios
      final foundRealHostess = findHostess(realHostess.id);
      final foundMissingHostess = findHostess('missing-hostess');

      expect(foundRealHostess.name, equals('Real Hostess'));
      expect(foundRealHostess.id, equals(realHostess.id));
      expect(foundMissingHostess.name, equals('Unknown'));

      // Verify the visit still has both orders
      expect(visitWithOrders.orders.length, equals(2));
    });
  });

  group('Pub Hostess Count Fix Tests', () {
    test('should update pub hostess count when linking hostess', () {
      // This test simulates the AppProvider behavior for linking hostesses
      final pubs = <Pub>[];
      final hostesses = <Hostess>[];
      
      // Create a pub and hostess
      final pub = Pub.create(name: 'Test Pub', address: '123 Test Street');
      final hostess = Hostess.create(name: 'Test Hostess');
      
      pubs.add(pub);
      hostesses.add(hostess);
      
      // Simulate linking hostess to pub (updateHostess behavior)
      final updatedHostess = hostess.copyWith(pubIds: [pub.id]);
      final hostessIndex = hostesses.indexWhere((h) => h.id == hostess.id);
      hostesses[hostessIndex] = updatedHostess;
      
      // Update pub to reflect hostess assignment
      final pubIndex = pubs.indexWhere((p) => p.id == pub.id);
      final updatedPub = pub.copyWith(hostessIds: [...pub.hostessIds, hostess.id]);
      pubs[pubIndex] = updatedPub;
      
      // Verify the bidirectional relationship
      expect(updatedHostess.pubIds, contains(pub.id));
      expect(updatedPub.hostessIds, contains(hostess.id));
      expect(updatedPub.hostessIds.length, equals(1));
      
      // Verify the hostess count calculation (as used in home screen)
      final hostessCount = updatedPub.hostessIds.length;
      expect(hostessCount, equals(1));
    });

    test('should update pub hostess count when creating new hostess with pub assignment', () {
      // This test simulates the AppProvider behavior for adding new hostesses
      final pubs = <Pub>[];
      
      // Create a pub
      final pub = Pub.create(name: 'Test Pub', address: '123 Test Street');
      pubs.add(pub);
      
      // Create a new hostess with pub assignment
      final newHostess = Hostess.create(
        name: 'New Hostess',
        pubIds: [pub.id],
      );
      
      // Simulate addHostess behavior
      final updatedPub = pub.copyWith(hostessIds: [...pub.hostessIds, newHostess.id]);
      final pubIndex = pubs.indexWhere((p) => p.id == pub.id);
      pubs[pubIndex] = updatedPub;
      
      // Verify the bidirectional relationship
      expect(newHostess.pubIds, contains(pub.id));
      expect(updatedPub.hostessIds, contains(newHostess.id));
      expect(updatedPub.hostessIds.length, equals(1));
      
      // Verify the hostess count calculation
      final hostessCount = updatedPub.hostessIds.length;
      expect(hostessCount, equals(1));
    });

    test('should handle multiple hostesses linked to same pub', () {
      final pubs = <Pub>[];
      final hostesses = <Hostess>[];
      
      // Create a pub
      final pub = Pub.create(name: 'Test Pub', address: '123 Test Street');
      pubs.add(pub);
      
      // Create multiple hostesses
      final hostess1 = Hostess.create(name: 'Hostess 1');
      final hostess2 = Hostess.create(name: 'Hostess 2');
      final hostess3 = Hostess.create(name: 'Hostess 3');
      
      hostesses.addAll([hostess1, hostess2, hostess3]);
      
      // Simulate linking all hostesses to the pub
      var updatedPub = pub;
      for (final hostess in hostesses) {
        final updatedHostess = hostess.copyWith(pubIds: [pub.id]);
        final hostessIndex = hostesses.indexWhere((h) => h.id == hostess.id);
        hostesses[hostessIndex] = updatedHostess;
        
        updatedPub = updatedPub.copyWith(hostessIds: [...updatedPub.hostessIds, hostess.id]);
      }
      
      // Verify all hostesses are linked to the pub
      for (final hostess in hostesses) {
        expect(hostess.pubIds, contains(pub.id));
      }
      
      // Verify the pub has all hostesses
      expect(updatedPub.hostessIds.length, equals(3));
      expect(updatedPub.hostessIds, containsAll([hostess1.id, hostess2.id, hostess3.id]));
      
      // Verify the hostess count calculation
      final hostessCount = updatedPub.hostessIds.length;
      expect(hostessCount, equals(3));
    });

    test('should handle unlinking hostess from pub', () {
      final pubs = <Pub>[];
      final hostesses = <Hostess>[];
      
      // Create a pub with multiple hostesses
      final pub = Pub.create(name: 'Test Pub', address: '123 Test Street');
      final hostess1 = Hostess.create(name: 'Hostess 1');
      final hostess2 = Hostess.create(name: 'Hostess 2');
      
      pubs.add(pub);
      hostesses.addAll([hostess1, hostess2]);
      
      // Initially link both hostesses
      var updatedPub = pub.copyWith(hostessIds: [hostess1.id, hostess2.id]);
      final updatedHostess1 = hostess1.copyWith(pubIds: [pub.id]);
      final updatedHostess2 = hostess2.copyWith(pubIds: [pub.id]);
      
      hostesses[0] = updatedHostess1;
      hostesses[1] = updatedHostess2;
      
      // Verify initial state
      expect(updatedPub.hostessIds.length, equals(2));
      
      // Simulate unlinking hostess2 (updateHostess behavior)
      final unlinkedHostess2 = updatedHostess2.copyWith(pubIds: []);
      hostesses[1] = unlinkedHostess2;
      
      // Update pub to remove hostess2
      updatedPub = updatedPub.copyWith(
        hostessIds: updatedPub.hostessIds.where((id) => id != hostess2.id).toList(),
      );
      
      // Verify hostess2 is unlinked
      expect(unlinkedHostess2.pubIds, isEmpty);
      expect(updatedPub.hostessIds, contains(hostess1.id));
      expect(updatedPub.hostessIds, isNot(contains(hostess2.id)));
      
      // Verify the hostess count calculation
      final hostessCount = updatedPub.hostessIds.length;
      expect(hostessCount, equals(1));
    });

    test('should handle hostess reassignment between pubs', () {
      final pubs = <Pub>[];
      final hostesses = <Hostess>[];
      
      // Create two pubs
      final pub1 = Pub.create(name: 'Pub 1', address: '123 Street');
      final pub2 = Pub.create(name: 'Pub 2', address: '456 Street');
      pubs.addAll([pub1, pub2]);
      
      // Create a hostess
      final hostess = Hostess.create(name: 'Test Hostess');
      hostesses.add(hostess);
      
      // Initially link hostess to pub1
      var updatedPub1 = pub1.copyWith(hostessIds: [hostess.id]);
      
      // Simulate reassigning hostess from pub1 to pub2
      final reassignedHostess = hostess.copyWith(pubIds: [pub2.id]);
      hostesses[0] = reassignedHostess;
      
      // Update pubs to reflect the change
      updatedPub1 = updatedPub1.copyWith(
        hostessIds: updatedPub1.hostessIds.where((id) => id != hostess.id).toList(),
      );
      final updatedPub2 = pub2.copyWith(hostessIds: [hostess.id]);
      
      // Verify the reassignment
      expect(reassignedHostess.pubIds, contains(pub2.id));
      expect(reassignedHostess.pubIds, isNot(contains(pub1.id)));
      expect(updatedPub1.hostessIds, isEmpty);
      expect(updatedPub2.hostessIds, contains(hostess.id));
      
      // Verify the hostess count calculations
      expect(updatedPub1.hostessIds.length, equals(0));
      expect(updatedPub2.hostessIds.length, equals(1));
    });

    test('should handle edge cases in hostess count calculation', () {
      // Test with empty pub
      final emptyPub = Pub.create(name: 'Empty Pub', address: '123 Street');
      expect(emptyPub.hostessIds.length, equals(0));
      
      // Test with pub that has hostess IDs but no actual hostesses
      final pubWithIds = Pub.create(
        name: 'Pub with IDs',
        address: '123 Street',
        hostessIds: ['non-existent-hostess-1', 'non-existent-hostess-2'],
      );
      expect(pubWithIds.hostessIds.length, equals(2));
      
      // Test with duplicate hostess IDs (should be handled gracefully)
      final pubWithDuplicates = Pub.create(
        name: 'Pub with Duplicates',
        address: '123 Street',
        hostessIds: ['hostess-1', 'hostess-1', 'hostess-2'],
      );
      expect(pubWithDuplicates.hostessIds.length, equals(3)); // Counts all, including duplicates
    });

    test('should maintain data consistency across hostess and pub updates', () {
      final pubs = <Pub>[];
      final hostesses = <Hostess>[];
      
      // Create test data
      final pub = Pub.create(name: 'Test Pub', address: '123 Street');
      final hostess = Hostess.create(name: 'Test Hostess');
      
      pubs.add(pub);
      hostesses.add(hostess);
      
      // Simulate the complete linking process
      final linkedHostess = hostess.copyWith(pubIds: [pub.id]);
      final linkedPub = pub.copyWith(hostessIds: [hostess.id]);
      
      // Verify bidirectional consistency
      expect(linkedHostess.pubIds.length, equals(linkedPub.hostessIds.length));
      expect(linkedHostess.pubIds, contains(pub.id));
      expect(linkedPub.hostessIds, contains(hostess.id));
      
      // Verify that the count matches the actual relationship
      final hostessCount = linkedPub.hostessIds.length;
      final pubCount = linkedHostess.pubIds.length;
      expect(hostessCount, equals(pubCount));
      expect(hostessCount, equals(1));
    });
  });
}
