import 'package:flutter_test/flutter_test.dart';
import 'package:lombaro/services/hostess_price_service.dart';
import 'package:lombaro/models/models.dart';

void main() {
  group('HostessPriceService Tests', () {
    late Pub testPub;

    setUp(() {
      testPub = Pub.create(
        name: 'Test Pub',
        address: '123 Test Street',
        hourlyRate: 20.0, // $20/hour = $0.333/minute
        drinkPrice: 10.0,
      );
    });

    group('calculateServiceCost', () {
      test('should calculate service cost correctly for duration', () {
        final duration = Duration(minutes: 90); // 1.5 hours
        final cost = HostessPriceService.calculateServiceCost(duration, testPub.minuteRate);
        
        // 90 minutes * $0.333/minute = $30.00
        expect(cost, equals(30.0));
      });

      test('should calculate service cost for zero duration', () {
        final duration = Duration.zero;
        final cost = HostessPriceService.calculateServiceCost(duration, testPub.minuteRate);
        
        expect(cost, equals(0.0));
      });

      test('should calculate service cost for partial minutes', () {
        final duration = Duration(minutes: 30); // 30 minutes
        final cost = HostessPriceService.calculateServiceCost(duration, testPub.minuteRate);
        
        // 30 minutes * $0.333/minute = $10.00
        expect(cost, equals(10.0));
      });

      test('should calculate service cost for different rates', () {
        final duration = Duration(minutes: 60); // 1 hour
        final highRatePub = Pub.create(
          name: 'High Rate Pub',
          address: '456 High Street',
          hourlyRate: 30.0, // $30/hour = $0.5/minute
          drinkPrice: 15.0,
        );
        
        final cost = HostessPriceService.calculateServiceCost(duration, highRatePub.minuteRate);
        
        // 60 minutes * $0.5/minute = $30.00
        expect(cost, equals(30.0));
      });
    });

    group('calculateTieredServiceCost', () {
      test('should calculate tiered service cost correctly', () {
        final duration = Duration(minutes: 90); // 1.5 hours
        final cost = HostessPriceService.calculateTieredServiceCost(
          duration, 
          30, // 30 minutes initial
          20.0, // $20 initial cost
          0.5, // $0.50 per minute after
        );
        
        // Initial 30 minutes: $20.00
        // Remaining 60 minutes: 60 * $0.50 = $30.00
        // Total: $50.00
        expect(cost, equals(50.0));
      });

      test('should calculate tiered service cost within initial period', () {
        final duration = Duration(minutes: 15); // 15 minutes
        final cost = HostessPriceService.calculateTieredServiceCost(
          duration, 
          30, // 30 minutes initial
          20.0, // $20 initial cost
          0.5, // $0.50 per minute after
        );
        
        // Within initial period: $20.00
        expect(cost, equals(20.0));
      });

      test('should calculate tiered service cost exactly at initial period', () {
        final duration = Duration(minutes: 30); // 30 minutes
        final cost = HostessPriceService.calculateTieredServiceCost(
          duration, 
          30, // 30 minutes initial
          20.0, // $20 initial cost
          0.5, // $0.50 per minute after
        );
        
        // Exactly at initial period: $20.00
        expect(cost, equals(20.0));
      });

      test('should return zero for invalid tiered pricing configuration', () {
        final duration = Duration(minutes: 60);
        final cost = HostessPriceService.calculateTieredServiceCost(
          duration, 
          0, // Invalid: 0 initial minutes
          20.0, 
          0.5,
        );
        
        expect(cost, equals(0.0));
      });

      test('should return zero for zero duration', () {
        final duration = Duration.zero;
        final cost = HostessPriceService.calculateTieredServiceCost(
          duration, 
          30, 
          20.0, 
          0.5,
        );
        
        expect(cost, equals(0.0));
      });
    });

    group('calculateTotalBill', () {
      test('should calculate total bill with orders and tip', () {
        final visit = Visit.create(pubId: testPub.id);
        
        // Add regular order
        final drinkItem = OrderItem.create(
          menuItem: MenuItem.create(
            name: 'Beer',
            price: 10.0,
            category: ItemCategory.drink,
          ),
          quantity: 2,
        );
        
        final regularOrder = Order.create(
          hostessId: '',
          items: [drinkItem],
        );
        
        final visitWithOrder = visit.copyWith(
          orders: [regularOrder],
          tip: 5.0,
        );
        
        final totalBill = HostessPriceService.calculateTotalBill(visitWithOrder, testPub);
        
        // Orders: 2 beers * $10 = $20.00
        // Hostess: $0.00 (no hostess orders)
        // Tip: $5.00
        // Total: $25.00
        expect(totalBill, equals(25.0));
      });

      test('should calculate total bill with zero tip', () {
        final visit = Visit.create(pubId: testPub.id);
        
        // Add regular order
        final drinkItem = OrderItem.create(
          menuItem: MenuItem.create(
            name: 'Beer',
            price: 10.0,
            category: ItemCategory.drink,
          ),
          quantity: 1,
        );
        
        final regularOrder = Order.create(
          hostessId: '',
          items: [drinkItem],
        );
        
        final visitWithOrder = visit.copyWith(
          orders: [regularOrder],
          tip: 0.0,
        );
        
        final totalBill = HostessPriceService.calculateTotalBill(visitWithOrder, testPub);
        
        // Orders: 1 beer * $10 = $10.00
        // Hostess: $0.00 (no hostess orders)
        // Tip: $0.00
        // Total: $10.00
        expect(totalBill, equals(10.0));
      });
    });

    group('calculateHostessCost', () {
      test('should return zero cost for visit without hostess orders', () {
        final visit = Visit.create(pubId: testPub.id);
        final hostessCost = HostessPriceService.calculateHostessCost(visit, testPub);
        
        expect(hostessCost, equals(0.0));
      });

      test('should return zero cost for visit with only regular orders', () {
        final visit = Visit.create(pubId: testPub.id);
        
        // Add regular order (not hostess order)
        final drinkItem = OrderItem.create(
          menuItem: MenuItem.create(
            name: 'Beer',
            price: 10.0,
            category: ItemCategory.drink,
          ),
          quantity: 1,
        );
        
        final regularOrder = Order.create(
          hostessId: '',
          items: [drinkItem],
        );
        
        final visitWithOrder = visit.copyWith(orders: [regularOrder]);
        final hostessCost = HostessPriceService.calculateHostessCost(visitWithOrder, testPub);
        
        expect(hostessCost, equals(0.0));
      });
    });

    group('calculateIndividualHostessCost', () {
      test('should return zero for non-existent hostess', () {
        final visit = Visit.create(pubId: testPub.id);
        final individualCost = HostessPriceService.calculateIndividualHostessCost(
          visit, 
          testPub, 
          'non-existent-id',
        );
        
        expect(individualCost, equals(0.0));
      });
    });

    group('calculateHostessDuration', () {
      test('should return zero duration for non-existent hostess', () {
        final visit = Visit.create(pubId: testPub.id);
        final duration = HostessPriceService.calculateHostessDuration(
          visit, 
          'non-existent-id',
        );
        
        expect(duration, equals(Duration.zero));
      });
    });

    group('getIndividualHostessCosts', () {
      test('should return empty map for visit without hostess orders', () {
        final visit = Visit.create(pubId: testPub.id);
        final individualCosts = HostessPriceService.getIndividualHostessCosts(visit, testPub);
        
        expect(individualCosts, isEmpty);
      });
    });

    group('getIndividualHostessDurations', () {
      test('should return empty map for visit without hostess orders', () {
        final visit = Visit.create(pubId: testPub.id);
        final individualDurations = HostessPriceService.getIndividualHostessDurations(visit);
        
        expect(individualDurations, isEmpty);
      });
    });
  });
}
