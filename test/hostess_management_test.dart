import 'package:flutter_test/flutter_test.dart';
import 'package:curflut_app/models/models.dart';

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
