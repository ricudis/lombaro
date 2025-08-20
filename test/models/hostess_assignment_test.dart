import 'package:flutter_test/flutter_test.dart';
import 'package:lombaro/models/hostess_assignment.dart';

void main() {
  group('HostessAssignment Model Tests', () {
    test('should create hostess assignment with required fields', () {
      final assignedAt = DateTime(2024, 1, 1, 10, 0);
      final hostessAssignment = HostessAssignment(
        id: 'test-id',
        hostessId: 'hostess-1',
        visitId: 'visit-1',
        assignedAt: assignedAt,
      );

      expect(hostessAssignment.id, equals('test-id'));
      expect(hostessAssignment.hostessId, equals('hostess-1'));
      expect(hostessAssignment.visitId, equals('visit-1'));
      expect(hostessAssignment.assignedAt, equals(assignedAt));
      expect(hostessAssignment.unassignedAt, isNull);
    });

    test('should create hostess assignment with unassigned time', () {
      final assignedAt = DateTime(2024, 1, 1, 10, 0);
      final unassignedAt = DateTime(2024, 1, 1, 12, 0);
      final hostessAssignment = HostessAssignment(
        id: 'test-id',
        hostessId: 'hostess-1',
        visitId: 'visit-1',
        assignedAt: assignedAt,
        unassignedAt: unassignedAt,
      );

      expect(hostessAssignment.id, equals('test-id'));
      expect(hostessAssignment.hostessId, equals('hostess-1'));
      expect(hostessAssignment.visitId, equals('visit-1'));
      expect(hostessAssignment.assignedAt, equals(assignedAt));
      expect(hostessAssignment.unassignedAt, equals(unassignedAt));
    });

    test('should create hostess assignment using factory method', () {
      final hostessAssignment = HostessAssignment.create(
        hostessId: 'hostess-1',
        visitId: 'visit-1',
      );

      expect(hostessAssignment.hostessId, equals('hostess-1'));
      expect(hostessAssignment.visitId, equals('visit-1'));
      expect(hostessAssignment.id, isNotEmpty);
      expect(hostessAssignment.assignedAt, isA<DateTime>());
      expect(hostessAssignment.unassignedAt, isNull);
    });

    test('should create hostess assignment with custom assigned time', () {
      final customAssignedAt = DateTime(2024, 1, 1, 10, 0);
      final hostessAssignment = HostessAssignment.create(
        hostessId: 'hostess-1',
        visitId: 'visit-1',
        assignedAt: customAssignedAt,
      );

      expect(hostessAssignment.hostessId, equals('hostess-1'));
      expect(hostessAssignment.visitId, equals('visit-1'));
      expect(hostessAssignment.assignedAt, equals(customAssignedAt));
      expect(hostessAssignment.unassignedAt, isNull);
    });

    test('should copy hostess assignment with new values', () {
      final assignedAt = DateTime(2024, 1, 1, 10, 0);
      final original = HostessAssignment(
        id: '1',
        hostessId: 'hostess-1',
        visitId: 'visit-1',
        assignedAt: assignedAt,
      );

      final copied = original.copyWith(
        hostessId: 'hostess-2',
        visitId: 'visit-2',
        unassignedAt: DateTime(2024, 1, 1, 12, 0),
      );

      expect(copied.hostessId, equals('hostess-2'));
      expect(copied.visitId, equals('visit-2'));
      expect(copied.unassignedAt, equals(DateTime(2024, 1, 1, 12, 0)));
      expect(copied.id, equals('1')); // Should remain unchanged
      expect(copied.assignedAt, equals(assignedAt)); // Should remain unchanged
    });

    test('should serialize and deserialize correctly', () {
      final assignedAt = DateTime(2024, 1, 1, 10, 0);
      final unassignedAt = DateTime(2024, 1, 1, 12, 0);
      final hostessAssignment = HostessAssignment(
        id: 'test-id',
        hostessId: 'hostess-1',
        visitId: 'visit-1',
        assignedAt: assignedAt,
        unassignedAt: unassignedAt,
      );

      final json = hostessAssignment.toJson();
      final deserialized = HostessAssignment.fromJson(json);

      expect(deserialized.id, equals(hostessAssignment.id));
      expect(deserialized.hostessId, equals(hostessAssignment.hostessId));
      expect(deserialized.visitId, equals(hostessAssignment.visitId));
      expect(deserialized.assignedAt, equals(hostessAssignment.assignedAt));
      expect(deserialized.unassignedAt, equals(hostessAssignment.unassignedAt));
    });

    test('should handle missing unassigned time in JSON', () {
      final assignedAt = DateTime(2024, 1, 1, 10, 0);
      final json = {
        'id': 'test-id',
        'hostessId': 'hostess-1',
        'visitId': 'visit-1',
        'assignedAt': assignedAt.toIso8601String(),
      };

      final hostessAssignment = HostessAssignment.fromJson(json);

      expect(hostessAssignment.unassignedAt, isNull); // Default value
    });

    test('should check if assignment is active correctly', () {
      // Active assignment (no unassigned time)
      final activeAssignment = HostessAssignment.create(
        hostessId: 'hostess-1',
        visitId: 'visit-1',
      );
      expect(activeAssignment.isActive, isTrue);

      // Inactive assignment (has unassigned time)
      final inactiveAssignment = activeAssignment.copyWith(
        unassignedAt: DateTime(2024, 1, 1, 12, 0),
      );
      expect(inactiveAssignment.isActive, isFalse);
    });

    test('should calculate duration correctly for active assignment', () {
      final assignedAt = DateTime(2024, 1, 1, 10, 0);
      final hostessAssignment = HostessAssignment(
        id: 'test-id',
        hostessId: 'hostess-1',
        visitId: 'visit-1',
        assignedAt: assignedAt,
      );

      final duration = hostessAssignment.duration;

      // Note: This test is time-dependent, so we'll just verify it's a Duration
      expect(duration, isA<Duration>());
      expect(duration.inMilliseconds, greaterThan(0));
    });

    test('should calculate duration correctly for ended assignment', () {
      final assignedAt = DateTime(2024, 1, 1, 10, 0);
      final unassignedAt = DateTime(2024, 1, 1, 12, 0);
      final hostessAssignment = HostessAssignment(
        id: 'test-id',
        hostessId: 'hostess-1',
        visitId: 'visit-1',
        assignedAt: assignedAt,
        unassignedAt: unassignedAt,
      );

      final duration = hostessAssignment.duration;
      expect(duration, equals(Duration(hours: 2)));
    });

    test('should unassign assignment correctly', () {
      final assignedAt = DateTime(2024, 1, 1, 10, 0);
      final hostessAssignment = HostessAssignment(
        id: 'test-id',
        hostessId: 'hostess-1',
        visitId: 'visit-1',
        assignedAt: assignedAt,
      );

      final unassignedAssignment = hostessAssignment.unassign();

      expect(unassignedAssignment.isActive, isFalse);
      expect(unassignedAssignment.unassignedAt, isNotNull);
      expect(unassignedAssignment.id,
          equals('test-id')); // Should remain unchanged
      expect(unassignedAssignment.hostessId,
          equals('hostess-1')); // Should remain unchanged
      expect(unassignedAssignment.visitId,
          equals('visit-1')); // Should remain unchanged
      expect(unassignedAssignment.assignedAt,
          equals(assignedAt)); // Should remain unchanged
    });

    test('should unassign assignment with custom time', () {
      final assignedAt = DateTime(2024, 1, 1, 10, 0);
      final customUnassignedAt = DateTime(2024, 1, 1, 11, 30);
      final hostessAssignment = HostessAssignment(
        id: 'test-id',
        hostessId: 'hostess-1',
        visitId: 'visit-1',
        assignedAt: assignedAt,
      );

      final unassignedAssignment =
          hostessAssignment.unassign(customUnassignedAt);

      expect(unassignedAssignment.isActive, isFalse);
      expect(unassignedAssignment.unassignedAt, equals(customUnassignedAt));
    });

    test('should handle edge cases for duration calculation', () {
      // Very short duration
      final shortAssignment = HostessAssignment(
        id: 'test-id',
        hostessId: 'hostess-1',
        visitId: 'visit-1',
        assignedAt: DateTime(2024, 1, 1, 10, 0),
        unassignedAt: DateTime(2024, 1, 1, 10, 0, 30), // 30 seconds
      );
      expect(shortAssignment.duration, equals(Duration(seconds: 30)));

      // Very long duration
      final longAssignment = HostessAssignment(
        id: 'test-id',
        hostessId: 'hostess-1',
        visitId: 'visit-1',
        assignedAt: DateTime(2024, 1, 1, 10, 0),
        unassignedAt: DateTime(2024, 1, 2, 10, 0), // 24 hours
      );
      expect(longAssignment.duration, equals(Duration(hours: 24)));

      // Zero duration (edge case)
      final zeroAssignment = HostessAssignment(
        id: 'test-id',
        hostessId: 'hostess-1',
        visitId: 'visit-1',
        assignedAt: DateTime(2024, 1, 1, 10, 0),
        unassignedAt: DateTime(2024, 1, 1, 10, 0), // Same time
      );
      expect(zeroAssignment.duration, equals(Duration.zero));
    });

    test('should handle negative duration (edge case)', () {
      // This shouldn't happen in practice, but let's test the behavior
      final negativeAssignment = HostessAssignment(
        id: 'test-id',
        hostessId: 'hostess-1',
        visitId: 'visit-1',
        assignedAt: DateTime(2024, 1, 1, 12, 0), // Later time
        unassignedAt: DateTime(2024, 1, 1, 10, 0), // Earlier time
      );

      final duration = negativeAssignment.duration;
      expect(duration.inMilliseconds, lessThan(0));
    });
  });
}
