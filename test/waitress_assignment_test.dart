import 'package:flutter_test/flutter_test.dart';
import 'package:curflut_app/models/models.dart';

void main() {
  group('WaitressAssignment Tests', () {
    test('should create a waitress assignment with correct properties', () {
      final assignment = WaitressAssignment.create(
        waitressId: 'waitress1',
        visitId: 'visit1',
      );

      expect(assignment.waitressId, equals('waitress1'));
      expect(assignment.visitId, equals('visit1'));
      expect(assignment.isActive, isTrue);
      expect(assignment.unassignedAt, isNull);
      expect(assignment.id, isNotEmpty);
    });

    test('should calculate duration correctly', () {
      final assignedAt = DateTime.now().subtract(const Duration(hours: 2, minutes: 30));
      final assignment = WaitressAssignment.create(
        waitressId: 'waitress1',
        visitId: 'visit1',
        assignedAt: assignedAt,
      );

      final duration = assignment.duration;
      expect(duration.inHours, equals(2));
      expect(duration.inMinutes % 60, equals(30));
    });

    test('should mark assignment as unassigned', () {
      final assignment = WaitressAssignment.create(
        waitressId: 'waitress1',
        visitId: 'visit1',
      );

      expect(assignment.isActive, isTrue);

      final unassignedAssignment = assignment.unassign();
      expect(unassignedAssignment.isActive, isFalse);
      expect(unassignedAssignment.unassignedAt, isNotNull);
    });

    test('should serialize and deserialize correctly', () {
      final originalAssignment = WaitressAssignment.create(
        waitressId: 'waitress1',
        visitId: 'visit1',
      );

      final json = originalAssignment.toJson();
      final deserializedAssignment = WaitressAssignment.fromJson(json);

      expect(deserializedAssignment.waitressId, equals(originalAssignment.waitressId));
      expect(deserializedAssignment.visitId, equals(originalAssignment.visitId));
      expect(deserializedAssignment.isActive, equals(originalAssignment.isActive));
      expect(deserializedAssignment.id, equals(originalAssignment.id));
    });

    test('should handle unassigned assignment serialization', () {
      final assignment = WaitressAssignment.create(
        waitressId: 'waitress1',
        visitId: 'visit1',
      ).unassign();

      final json = assignment.toJson();
      final deserializedAssignment = WaitressAssignment.fromJson(json);

      expect(deserializedAssignment.isActive, isFalse);
      expect(deserializedAssignment.unassignedAt, isNotNull);
    });
  });

  group('Visit with WaitressAssignments Tests', () {
    test('should create visit with waitress assignments', () {
      final visit = Visit.create(
        pubId: 'pub1',
        selectedWaitressIds: ['waitress1', 'waitress2'],
      );

      expect(visit.waitressAssignments.length, equals(2));
      expect(visit.selectedWaitressIds, containsAll(['waitress1', 'waitress2']));
      expect(visit.activeWaitressAssignments.length, equals(2));
    });

    test('should get current waitress from most recent order', () {
      final visit = Visit.create(
        pubId: 'pub1',
        selectedWaitressIds: ['waitress1', 'waitress2'],
      );

      // Initially, current waitress should be the first active assignment
      expect(visit.currentWaitressId, equals('waitress1'));

      // Add an order with the second waitress
      final order = Order.create(waitressId: 'waitress2');
      final visitWithOrder = visit.addOrder(order);

      // Now current waitress should be the second waitress
      expect(visitWithOrder.currentWaitressId, equals('waitress2'));
    });

    test('should end visit and unassign all waitresses', () {
      final visit = Visit.create(
        pubId: 'pub1',
        selectedWaitressIds: ['waitress1', 'waitress2'],
      );

      expect(visit.activeWaitressAssignments.length, equals(2));

      final endedVisit = visit.end();
      expect(endedVisit.isActive, isFalse);
      expect(endedVisit.activeWaitressAssignments.length, equals(0));
      expect(endedVisit.waitressAssignments.length, equals(2));
    });

    test('should add new waitress assignment to active visit', () {
      final visit = Visit.create(
        pubId: 'pub1',
        selectedWaitressIds: ['waitress1'],
      );

      final updatedVisit = visit.addWaitressAssignment('waitress2');
      expect(updatedVisit.waitressAssignments.length, equals(2));
      expect(updatedVisit.selectedWaitressIds, containsAll(['waitress1', 'waitress2']));
    });

    test('should not allow modifying assignments for closed visit', () {
      final visit = Visit.create(
        pubId: 'pub1',
        selectedWaitressIds: ['waitress1'],
      );

      final endedVisit = visit.end();

      expect(() => endedVisit.addWaitressAssignment('waitress2'), 
          throwsA(isA<Exception>()));
      expect(() => endedVisit.removeWaitressAssignment('waitress1'), 
          throwsA(isA<Exception>()));
    });

    test('should remove waitress assignment (mark as unassigned)', () {
      final visit = Visit.create(
        pubId: 'pub1',
        selectedWaitressIds: ['waitress1', 'waitress2'],
      );

      expect(visit.activeWaitressAssignments.length, equals(2));

      final updatedVisit = visit.removeWaitressAssignment('waitress1');
      expect(updatedVisit.activeWaitressAssignments.length, equals(1));
      expect(updatedVisit.selectedWaitressIds, containsAll(['waitress1', 'waitress2']));
    });

    test('should handle backward compatibility with old visit data', () {
      // Simulate old visit data without waitressAssignments
      final oldVisitData = {
        'id': 'visit1',
        'pubId': 'pub1',
        'startTime': DateTime.now().toIso8601String(),
        'orders': [],
        'tip': 0.0,
        'isActive': true,
      };

      final visit = Visit.fromJson(oldVisitData);
      
      expect(visit.waitressAssignments, isEmpty);
      expect(visit.selectedWaitressIds, isEmpty);
      expect(visit.currentWaitressId, isNull);
    });
  });
}
