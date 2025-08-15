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
}
