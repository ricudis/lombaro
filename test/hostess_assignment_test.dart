import 'package:flutter_test/flutter_test.dart';
import 'package:curflut_app/models/models.dart';

void main() {
  group('HostessAssignment Tests', () {
    test('should create a hostess assignment with correct properties', () {
      final assignment = HostessAssignment.create(
        hostessId: 'hostess1',
        visitId: 'visit1',
      );

      expect(assignment.hostessId, equals('hostess1'));
      expect(assignment.visitId, equals('visit1'));
      expect(assignment.isActive, isTrue);
      expect(assignment.unassignedAt, isNull);
      expect(assignment.id, isNotEmpty);
    });

    test('should calculate duration correctly', () {
      final assignedAt = DateTime.now().subtract(const Duration(hours: 2, minutes: 30));
      final assignment = HostessAssignment.create(
        hostessId: 'hostess1',
        visitId: 'visit1',
        assignedAt: assignedAt,
      );

      final duration = assignment.duration;
      expect(duration.inHours, equals(2));
      expect(duration.inMinutes % 60, equals(30));
    });

    test('should mark assignment as unassigned', () {
      final assignment = HostessAssignment.create(
        hostessId: 'hostess1',
        visitId: 'visit1',
      );

      expect(assignment.isActive, isTrue);

      final unassignedAssignment = assignment.unassign();
      expect(unassignedAssignment.isActive, isFalse);
      expect(unassignedAssignment.unassignedAt, isNotNull);
    });

    test('should serialize and deserialize correctly', () {
      final originalAssignment = HostessAssignment.create(
        hostessId: 'hostess1',
        visitId: 'visit1',
      );

      final json = originalAssignment.toJson();
      final deserializedAssignment = HostessAssignment.fromJson(json);

      expect(deserializedAssignment.hostessId, equals(originalAssignment.hostessId));
      expect(deserializedAssignment.visitId, equals(originalAssignment.visitId));
      expect(deserializedAssignment.isActive, equals(originalAssignment.isActive));
      expect(deserializedAssignment.id, equals(originalAssignment.id));
    });

    test('should handle unassigned assignment serialization', () {
      final assignment = HostessAssignment.create(
        hostessId: 'hostess1',
        visitId: 'visit1',
      ).unassign();

      final json = assignment.toJson();
      final deserializedAssignment = HostessAssignment.fromJson(json);

      expect(deserializedAssignment.isActive, isFalse);
      expect(deserializedAssignment.unassignedAt, isNotNull);
    });
  });

  group('Visit with HostessAssignments Tests', () {
    test('should create visit with hostess assignments', () {
      final visit = Visit.create(
        pubId: 'pub1',
        selectedHostessIds: ['hostess1', 'hostess2'],
      );

      expect(visit.hostessAssignments.length, equals(2));
      expect(visit.selectedHostessIds, containsAll(['hostess1', 'hostess2']));
      expect(visit.activeHostessAssignments.length, equals(2));
    });

    test('should get current hostess from most recent service order', () {
      final visit = Visit.create(
        pubId: 'pub1',
        selectedHostessIds: ['hostess1', 'hostess2'],
      );

      // Initially, current hostess should be the first active assignment
      expect(visit.currentHostessId, equals('hostess1'));

      // Add a service order with the second hostess
      final serviceItem = OrderItem.create(
        menuItem: MenuItem.create(
          name: 'Hostess Service',
          price: 10.0,
          category: ItemCategory.service,
        ),
        quantity: 1,
      );
      final order = Order.create(hostessId: 'hostess2', items: [serviceItem]);
      final visitWithOrder = visit.addOrder(order);

      // Now current hostess should be the second hostess
      expect(visitWithOrder.currentHostessId, equals('hostess2'));
    });

    test('should end visit and unassign all hostesses', () {
      final visit = Visit.create(
        pubId: 'pub1',
        selectedHostessIds: ['hostess1', 'hostess2'],
      );

      expect(visit.activeHostessAssignments.length, equals(2));

      final endedVisit = visit.end();
      expect(endedVisit.isActive, isFalse);
      expect(endedVisit.activeHostessAssignments.length, equals(0));
      expect(endedVisit.hostessAssignments.length, equals(2));
    });

    test('should add new hostess assignment to active visit', () {
      final visit = Visit.create(
        pubId: 'pub1',
        selectedHostessIds: ['hostess1'],
      );

      final updatedVisit = visit.addHostessAssignment('hostess2');
      expect(updatedVisit.hostessAssignments.length, equals(2));
      expect(updatedVisit.selectedHostessIds, containsAll(['hostess1', 'hostess2']));
    });

    test('should not allow modifying assignments for closed visit', () {
      final visit = Visit.create(
        pubId: 'pub1',
        selectedHostessIds: ['hostess1'],
      );

      final endedVisit = visit.end();

      expect(() => endedVisit.addHostessAssignment('hostess2'), 
          throwsA(isA<Exception>()));
      expect(() => endedVisit.removeHostessAssignment('hostess1'), 
          throwsA(isA<Exception>()));
    });

    test('should remove hostess assignment (mark as unassigned)', () {
      final visit = Visit.create(
        pubId: 'pub1',
        selectedHostessIds: ['hostess1', 'hostess2'],
      );

      expect(visit.activeHostessAssignments.length, equals(2));

      final updatedVisit = visit.removeHostessAssignment('hostess1');
      expect(updatedVisit.activeHostessAssignments.length, equals(1));
      expect(updatedVisit.selectedHostessIds, containsAll(['hostess1', 'hostess2']));
    });

    test('should handle backward compatibility with old visit data', () {
      // Simulate old visit data without hostessAssignments
      final oldVisitData = {
        'id': 'visit1',
        'pubId': 'pub1',
        'startTime': DateTime.now().toIso8601String(),
        'orders': [],
        'tip': 0.0,
        'isActive': true,
      };

      final visit = Visit.fromJson(oldVisitData);
      
      expect(visit.hostessAssignments, isEmpty);
      expect(visit.selectedHostessIds, isEmpty);
      expect(visit.currentHostessId, isNull);
    });
  });
}
