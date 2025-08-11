import 'package:flutter_test/flutter_test.dart';
import 'package:curflut_app/models/models.dart';

void main() {
  group('Waitress Management Tests', () {
    test('should create a new waitress with correct properties', () {
      final waitress = Waitress.create(
        name: 'Test Waitress',
        pubIds: ['pub1'],
      );

      expect(waitress.name, equals('Test Waitress'));
      expect(waitress.pubIds, contains('pub1'));
      expect(waitress.id, isNotEmpty);
    });

    test('should copy waitress with updated pubIds', () {
      final originalWaitress = Waitress.create(
        name: 'Original Waitress',
        pubIds: ['pub1'],
      );

      final updatedWaitress = originalWaitress.copyWith(
        pubIds: ['pub1', 'pub2'],
      );

      expect(updatedWaitress.pubIds, containsAll(['pub1', 'pub2']));
      expect(updatedWaitress.name, equals(originalWaitress.name));
    });

    test('should serialize and deserialize waitress correctly', () {
      final originalWaitress = Waitress.create(
        name: 'Test Waitress',
        pubIds: ['pub1', 'pub2'],
      );

      final json = originalWaitress.toJson();
      final deserializedWaitress = Waitress.fromJson(json);

      expect(deserializedWaitress.name, equals(originalWaitress.name));
      expect(deserializedWaitress.pubIds, equals(originalWaitress.pubIds));
      expect(deserializedWaitress.id, equals(originalWaitress.id));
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
      expect(pub.drinkPrice, equals(10.0));
      expect(pub.id, isNotEmpty);
    });

    test('should calculate service cost correctly', () {
      final pub = Pub.create(
        name: 'Test Pub',
        address: '123 Test Street',
        hourlyRate: 20.0,
        drinkPrice: 10.0,
      );

      final duration = Duration(hours: 2, minutes: 30); // 2.5 hours
      final cost = pub.calculateServiceCost(duration);

      expect(cost, equals(50.0)); // 2.5 * 20.0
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
      expect(deserializedPub.drinkPrice, equals(originalPub.drinkPrice));
      expect(deserializedPub.id, equals(originalPub.id));
    });
  });
}
