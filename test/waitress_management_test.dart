import 'package:flutter_test/flutter_test.dart';
import 'package:curflut_app/models/models.dart';

void main() {
  group('Waitress Management Tests', () {
    test('should create a new waitress with correct properties', () {
      final waitress = Waitress.create(
        name: 'Test Waitress',
        hourlyRate: 15.0,
        drinkPrice: 8.0,
        pubIds: ['pub1'],
      );

      expect(waitress.name, equals('Test Waitress'));
      expect(waitress.hourlyRate, equals(15.0));
      expect(waitress.drinkPrice, equals(8.0));
      expect(waitress.pubIds, contains('pub1'));
      expect(waitress.id, isNotEmpty);
    });

    test('should copy waitress with updated pubIds', () {
      final originalWaitress = Waitress.create(
        name: 'Original Waitress',
        hourlyRate: 15.0,
        drinkPrice: 8.0,
        pubIds: ['pub1'],
      );

      final updatedWaitress = originalWaitress.copyWith(
        pubIds: ['pub1', 'pub2'],
      );

      expect(updatedWaitress.pubIds, containsAll(['pub1', 'pub2']));
      expect(updatedWaitress.name, equals(originalWaitress.name));
      expect(updatedWaitress.hourlyRate, equals(originalWaitress.hourlyRate));
      expect(updatedWaitress.drinkPrice, equals(originalWaitress.drinkPrice));
    });

    test('should serialize and deserialize waitress correctly', () {
      final originalWaitress = Waitress.create(
        name: 'Test Waitress',
        hourlyRate: 15.0,
        drinkPrice: 8.0,
        pubIds: ['pub1', 'pub2'],
      );

      final json = originalWaitress.toJson();
      final deserializedWaitress = Waitress.fromJson(json);

      expect(deserializedWaitress.name, equals(originalWaitress.name));
      expect(
          deserializedWaitress.hourlyRate, equals(originalWaitress.hourlyRate));
      expect(
          deserializedWaitress.drinkPrice, equals(originalWaitress.drinkPrice));
      expect(deserializedWaitress.pubIds, equals(originalWaitress.pubIds));
      expect(deserializedWaitress.id, equals(originalWaitress.id));
    });

    test('should calculate service cost correctly', () {
      final waitress = Waitress.create(
        name: 'Test Waitress',
        hourlyRate: 20.0,
        drinkPrice: 10.0,
      );

      final duration = Duration(hours: 2, minutes: 30); // 2.5 hours
      final cost = waitress.calculateServiceCost(duration);

      expect(cost, equals(50.0)); // 2.5 * 20.0
    });
  });
}
