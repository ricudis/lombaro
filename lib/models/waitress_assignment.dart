import 'package:uuid/uuid.dart';

/// Represents a waitress assignment to a visit with timing information
class WaitressAssignment {
  final String id;
  final String waitressId;
  final String visitId;
  final DateTime assignedAt;
  final DateTime? unassignedAt;

  const WaitressAssignment({
    required this.id,
    required this.waitressId,
    required this.visitId,
    required this.assignedAt,
    this.unassignedAt,
  });

  WaitressAssignment copyWith({
    String? id,
    String? waitressId,
    String? visitId,
    DateTime? assignedAt,
    DateTime? unassignedAt,
  }) {
    return WaitressAssignment(
      id: id ?? this.id,
      waitressId: waitressId ?? this.waitressId,
      visitId: visitId ?? this.visitId,
      assignedAt: assignedAt ?? this.assignedAt,
      unassignedAt: unassignedAt ?? this.unassignedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'waitressId': waitressId,
      'visitId': visitId,
      'assignedAt': assignedAt.toIso8601String(),
      'unassignedAt': unassignedAt?.toIso8601String(),
    };
  }

  factory WaitressAssignment.fromJson(Map<String, dynamic> json) {
    return WaitressAssignment(
      id: json['id'] as String,
      waitressId: json['waitressId'] as String,
      visitId: json['visitId'] as String,
      assignedAt: DateTime.parse(json['assignedAt'] as String),
      unassignedAt: json['unassignedAt'] != null
          ? DateTime.parse(json['unassignedAt'] as String)
          : null,
    );
  }

  factory WaitressAssignment.create({
    required String waitressId,
    required String visitId,
    DateTime? assignedAt,
  }) {
    return WaitressAssignment(
      id: const Uuid().v4(),
      waitressId: waitressId,
      visitId: visitId,
      assignedAt: assignedAt ?? DateTime.now(),
    );
  }

  /// Check if this assignment is currently active
  bool get isActive => unassignedAt == null;

  /// Get the duration of this assignment
  Duration get duration {
    final end = unassignedAt ?? DateTime.now();
    return end.difference(assignedAt);
  }

  /// Mark this assignment as unassigned
  WaitressAssignment unassign([DateTime? unassignedAt]) {
    return copyWith(unassignedAt: unassignedAt ?? DateTime.now());
  }
}
