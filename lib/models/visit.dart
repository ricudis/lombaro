import 'package:uuid/uuid.dart';
import 'order.dart';
import 'waitress_assignment.dart';

/// Represents a customer's visit to a pub
class Visit {
  final String id;
  final String pubId;
  final List<WaitressAssignment> waitressAssignments;
  final DateTime startTime;
  final DateTime? endTime;
  final List<Order> orders;
  final double tip;
  final bool isActive;

  const Visit({
    required this.id,
    required this.pubId,
    required this.waitressAssignments,
    required this.startTime,
    this.endTime,
    required this.orders,
    this.tip = 0.0,
    this.isActive = true,
  });

  Visit copyWith({
    String? id,
    String? pubId,
    List<WaitressAssignment>? waitressAssignments,
    DateTime? startTime,
    DateTime? endTime,
    List<Order>? orders,
    double? tip,
    bool? isActive,
  }) {
    return Visit(
      id: id ?? this.id,
      pubId: pubId ?? this.pubId,
      waitressAssignments: waitressAssignments ?? this.waitressAssignments,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      orders: orders ?? this.orders,
      tip: tip ?? this.tip,
      isActive: isActive ?? this.isActive,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'pubId': pubId,
      'waitressAssignments': waitressAssignments.map((wa) => wa.toJson()).toList(),
      'startTime': startTime.toIso8601String(),
      'endTime': endTime?.toIso8601String(),
      'orders': orders.map((order) => order.toJson()).toList(),
      'tip': tip,
      'isActive': isActive,
    };
  }

  factory Visit.fromJson(Map<String, dynamic> json) {
    return Visit(
      id: json['id'] as String,
      pubId: json['pubId'] as String,
      waitressAssignments: (json['waitressAssignments'] as List?)
          ?.map((wa) => WaitressAssignment.fromJson(wa))
          .toList() ?? [],
      startTime: DateTime.parse(json['startTime'] as String),
      endTime: json['endTime'] != null
          ? DateTime.parse(json['endTime'] as String)
          : null,
      orders: (json['orders'] as List)
          .map((order) => Order.fromJson(order))
          .toList(),
      tip: json['tip'] as double? ?? 0.0,
      isActive: json['isActive'] as bool? ?? true,
    );
  }

  factory Visit.create({
    required String pubId,
    List<String> selectedWaitressIds = const [],
  }) {
    final visitId = const Uuid().v4();
    final assignments = selectedWaitressIds.map((waitressId) => 
      WaitressAssignment.create(
        waitressId: waitressId,
        visitId: visitId,
      )
    ).toList();

    return Visit(
      id: visitId,
      pubId: pubId,
      waitressAssignments: assignments,
      startTime: DateTime.now(),
      orders: [],
    );
  }

  /// Calculate the duration of the visit
  Duration get duration {
    final end = endTime ?? DateTime.now();
    return end.difference(startTime);
  }

  /// Calculate the total cost of all orders
  double get totalOrderCost {
    return orders.fold(0.0, (sum, order) => sum + order.totalCost);
  }

  /// Calculate the total bill including tip
  double get totalBill {
    return totalOrderCost + tip;
  }

  /// Add an order to this visit
  Visit addOrder(Order order) {
    return copyWith(orders: [...orders, order]);
  }

  /// End the visit
  Visit end() {
    // Mark all active waitress assignments as unassigned
    final updatedAssignments = waitressAssignments.map((assignment) {
      if (assignment.isActive) {
        return assignment.unassign();
      }
      return assignment;
    }).toList();

    return copyWith(
      endTime: DateTime.now(),
      isActive: false,
      waitressAssignments: updatedAssignments,
    );
  }

  /// Add a tip to the visit
  Visit addTip(double tipAmount) {
    return copyWith(tip: tip + tipAmount);
  }

  /// Get the current waitress (the one from the most recent order)
  String? get currentWaitressId {
    if (orders.isEmpty) {
      final activeAssignments = waitressAssignments.where((wa) => wa.isActive).toList();
      return activeAssignments.isNotEmpty ? activeAssignments.first.waitressId : null;
    }
    return orders.last.waitressId;
  }

  /// Get all selected waitress IDs (for backward compatibility)
  List<String> get selectedWaitressIds {
    return waitressAssignments.map((wa) => wa.waitressId).toList();
  }

  /// Get active waitress assignments
  List<WaitressAssignment> get activeWaitressAssignments {
    return waitressAssignments.where((wa) => wa.isActive).toList();
  }

  /// Get all waitress IDs (including unassigned ones)
  List<String> get allWaitressIds {
    return waitressAssignments.map((wa) => wa.waitressId).toList();
  }

  /// Add a new waitress assignment
  Visit addWaitressAssignment(String waitressId) {
    if (!isActive) {
      throw Exception('Cannot modify waitress assignments for a closed visit');
    }
    
    final newAssignment = WaitressAssignment.create(
      waitressId: waitressId,
      visitId: id,
    );
    
    return copyWith(
      waitressAssignments: [...waitressAssignments, newAssignment],
    );
  }

  /// Remove a waitress assignment (mark as unassigned)
  Visit removeWaitressAssignment(String waitressId) {
    if (!isActive) {
      throw Exception('Cannot modify waitress assignments for a closed visit');
    }
    
    final updatedAssignments = waitressAssignments.map((assignment) {
      if (assignment.waitressId == waitressId && assignment.isActive) {
        return assignment.unassign();
      }
      return assignment;
    }).toList();
    
    return copyWith(waitressAssignments: updatedAssignments);
  }
} 