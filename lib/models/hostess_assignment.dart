import 'package:uuid/uuid.dart';

/// Represents a hostess assignment to a visit with timing information
class HostessAssignment {
  final String id;
  final String hostessId;
  final String visitId;
  final DateTime assignedAt;
  final DateTime? unassignedAt;

  const HostessAssignment({
    required this.id,
    required this.hostessId,
    required this.visitId,
    required this.assignedAt,
    this.unassignedAt,
  });

  HostessAssignment copyWith({
    String? id,
    String? hostessId,
    String? visitId,
    DateTime? assignedAt,
    DateTime? unassignedAt,
  }) {
    return HostessAssignment(
      id: id ?? this.id,
      hostessId: hostessId ?? this.hostessId,
      visitId: visitId ?? this.visitId,
      assignedAt: assignedAt ?? this.assignedAt,
      unassignedAt: unassignedAt ?? this.unassignedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'hostessId': hostessId,
      'visitId': visitId,
      'assignedAt': assignedAt.toIso8601String(),
      'unassignedAt': unassignedAt?.toIso8601String(),
    };
  }

  factory HostessAssignment.fromJson(Map<String, dynamic> json) {
    return HostessAssignment(
      id: json['id'] as String,
      hostessId: json['hostessId'] as String,
      visitId: json['visitId'] as String,
      assignedAt: DateTime.parse(json['assignedAt'] as String),
      unassignedAt: json['unassignedAt'] != null
          ? DateTime.parse(json['unassignedAt'] as String)
          : null,
    );
  }

  factory HostessAssignment.create({
    required String hostessId,
    required String visitId,
    DateTime? assignedAt,
  }) {
    return HostessAssignment(
      id: const Uuid().v4(),
      hostessId: hostessId,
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
  HostessAssignment unassign([DateTime? unassignedAt]) {
    return copyWith(unassignedAt: unassignedAt ?? DateTime.now());
  }
}
