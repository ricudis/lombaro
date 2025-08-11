import 'package:flutter_test/flutter_test.dart';
import 'package:curflut_app/models/models.dart';

void main() {
  group('Multiple Waitress Tests', () {
    test('should create a visit with multiple waitresses', () {
      final waitress1 = Waitress.create(name: 'Sarah');
      final waitress2 = Waitress.create(name: 'Emma');
      
      final visit = Visit.create(
        pubId: 'pub1',
        selectedWaitressIds: [waitress1.id, waitress2.id],
      );

      expect(visit.selectedWaitressIds, containsAll([waitress1.id, waitress2.id]));
      expect(visit.selectedWaitressIds.length, equals(2));
      expect(visit.isActive, isTrue);
    });

    test('should get current waitress from most recent order', () {
      final waitress1 = Waitress.create(name: 'Sarah');
      final waitress2 = Waitress.create(name: 'Emma');
      
      final visit = Visit.create(
        pubId: 'pub1',
        selectedWaitressIds: [waitress1.id, waitress2.id],
      );

      // Initially, current waitress should be the first selected
      expect(visit.currentWaitressId, equals(waitress1.id));

      // Add an order with the second waitress
      final order = Order.create(waitressId: waitress2.id);
      final visitWithOrder = visit.addOrder(order);

      // Now current waitress should be the second waitress
      expect(visitWithOrder.currentWaitressId, equals(waitress2.id));
    });

    test('should handle visit with no selected waitresses', () {
      final visit = Visit.create(pubId: 'pub1');
      
      expect(visit.selectedWaitressIds, isEmpty);
      expect(visit.currentWaitressId, isNull);
    });

    test('should serialize and deserialize visit with multiple waitresses', () {
      final waitress1 = Waitress.create(name: 'Sarah');
      final waitress2 = Waitress.create(name: 'Emma');
      
      final originalVisit = Visit.create(
        pubId: 'pub1',
        selectedWaitressIds: [waitress1.id, waitress2.id],
      );

      final json = originalVisit.toJson();
      final deserializedVisit = Visit.fromJson(json);

      expect(deserializedVisit.selectedWaitressIds, equals(originalVisit.selectedWaitressIds));
      expect(deserializedVisit.pubId, equals(originalVisit.pubId));
      expect(deserializedVisit.isActive, equals(originalVisit.isActive));
    });

    test('should handle backward compatibility with old visit data', () {
      // Simulate old visit data without selectedWaitressIds
      final oldVisitData = {
        'id': 'visit1',
        'pubId': 'pub1',
        'startTime': DateTime.now().toIso8601String(),
        'orders': [],
        'tip': 0.0,
        'isActive': true,
      };

      final visit = Visit.fromJson(oldVisitData);
      
      expect(visit.selectedWaitressIds, isEmpty);
      expect(visit.currentWaitressId, isNull);
    });
  });
}
