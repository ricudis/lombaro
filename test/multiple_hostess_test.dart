import 'package:flutter_test/flutter_test.dart';
import 'package:curflut_app/models/models.dart';

void main() {
  group('Multiple Hostess Tests', () {
    test('should create a visit with multiple hostesses', () {
      final hostess1 = Hostess.create(name: 'Sarah');
      final hostess2 = Hostess.create(name: 'Emma');
      
      final visit = Visit.create(
        pubId: 'pub1',
        selectedHostessIds: [hostess1.id, hostess2.id],
      );

      expect(visit.selectedHostessIds, containsAll([hostess1.id, hostess2.id]));
      expect(visit.selectedHostessIds.length, equals(2));
      expect(visit.isActive, isTrue);
    });

    test('should get current hostess from most recent service order', () {
      final hostess1 = Hostess.create(name: 'Sarah');
      final hostess2 = Hostess.create(name: 'Emma');
      
      final visit = Visit.create(
        pubId: 'pub1',
        selectedHostessIds: [hostess1.id, hostess2.id],
      );

      // Initially, current hostess should be the first selected
      expect(visit.currentHostessId, equals(hostess1.id));

      // Add a service order with the second hostess
      final serviceItem = OrderItem.create(
        menuItem: MenuItem.create(
          name: 'Hostess Service',
          price: 10.0,
          category: ItemCategory.service,
        ),
        quantity: 1,
      );
      final order = Order.create(hostessId: hostess2.id, items: [serviceItem]);
      final visitWithOrder = visit.addOrder(order);

      // Now current hostess should be the second hostess
      expect(visitWithOrder.currentHostessId, equals(hostess2.id));
    });

    test('should handle visit with no selected hostesses', () {
      final visit = Visit.create(pubId: 'pub1');
      
      expect(visit.selectedHostessIds, isEmpty);
      expect(visit.currentHostessId, isNull);
    });

    test('should serialize and deserialize visit with multiple hostesses', () {
      final hostess1 = Hostess.create(name: 'Sarah');
      final hostess2 = Hostess.create(name: 'Emma');
      
      final originalVisit = Visit.create(
        pubId: 'pub1',
        selectedHostessIds: [hostess1.id, hostess2.id],
      );

      final json = originalVisit.toJson();
      final deserializedVisit = Visit.fromJson(json);

      expect(deserializedVisit.selectedHostessIds, equals(originalVisit.selectedHostessIds));
      expect(deserializedVisit.pubId, equals(originalVisit.pubId));
      expect(deserializedVisit.isActive, equals(originalVisit.isActive));
    });

    test('should handle backward compatibility with old visit data', () {
      // Simulate old visit data without selectedHostessIds
      final oldVisitData = {
        'id': 'visit1',
        'pubId': 'pub1',
        'startTime': DateTime.now().toIso8601String(),
        'orders': [],
        'tip': 0.0,
        'isActive': true,
      };

      final visit = Visit.fromJson(oldVisitData);
      
      expect(visit.selectedHostessIds, isEmpty);
      expect(visit.currentHostessId, isNull);
    });
  });
}
