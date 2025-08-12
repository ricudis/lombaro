import 'package:uuid/uuid.dart';
import 'order.dart';
import 'hostess_assignment.dart';
import 'order_item.dart';
import 'pub.dart';

/// Represents a customer's visit to a pub
class Visit {
  final String id;
  final String pubId;
  final List<HostessAssignment> hostessAssignments;
  final DateTime startTime;
  final DateTime? endTime;
  final List<Order> orders;
  final double tip;
  final bool isActive;

  const Visit({
    required this.id,
    required this.pubId,
    required this.hostessAssignments,
    required this.startTime,
    this.endTime,
    required this.orders,
    this.tip = 0.0,
    this.isActive = true,
  });

  Visit copyWith({
    String? id,
    String? pubId,
    List<HostessAssignment>? hostessAssignments,
    DateTime? startTime,
    DateTime? endTime,
    List<Order>? orders,
    double? tip,
    bool? isActive,
  }) {
    return Visit(
      id: id ?? this.id,
      pubId: pubId ?? this.pubId,
      hostessAssignments: hostessAssignments ?? this.hostessAssignments,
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
      'hostessAssignments': hostessAssignments.map((ha) => ha.toJson()).toList(),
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
      hostessAssignments: (json['hostessAssignments'] as List?)
          ?.map((ha) => HostessAssignment.fromJson(ha))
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
    List<String> selectedHostessIds = const [], // For initial selection
  }) {
    final visitId = const Uuid().v4();
    final assignments = selectedHostessIds.map((hostessId) =>
      HostessAssignment.create(
        hostessId: hostessId,
        visitId: visitId,
      )
    ).toList();

    return Visit(
      id: visitId,
      pubId: pubId,
      hostessAssignments: assignments,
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
    // Mark all active hostess assignments as unassigned
    final updatedAssignments = hostessAssignments.map((assignment) {
      if (assignment.isActive) {
        return assignment.unassign();
      }
      return assignment;
    }).toList();

    return copyWith(
      endTime: DateTime.now(),
      isActive: false,
      hostessAssignments: updatedAssignments,
    );
  }

  /// Add a tip to the visit
  Visit addTip(double tipAmount) {
    return copyWith(tip: tip + tipAmount);
  }

  /// Get the current hostess (the one from the most recent service order)
  String? get currentHostessId {
    // Find the most recent service order
    final serviceOrders = orders.where((order) => 
      order.items.any((item) => item.category == ItemCategory.service)
    ).toList();
    
    if (serviceOrders.isNotEmpty) {
      return serviceOrders.last.hostessId;
    }
    
    // If no service orders, return the first active hostess
    final activeAssignments = hostessAssignments.where((ha) => ha.isActive).toList();
    return activeAssignments.isNotEmpty ? activeAssignments.first.hostessId : null;
  }

  /// Get all selected hostess IDs (for backward compatibility)
  List<String> get selectedHostessIds {
    return hostessAssignments.map((ha) => ha.hostessId).toList();
  }

  /// Get active hostess assignments
  List<HostessAssignment> get activeHostessAssignments {
    return hostessAssignments.where((ha) => ha.isActive).toList();
  }

  /// Get all hostess IDs (including unassigned ones)
  List<String> get allHostessIds {
    return hostessAssignments.map((ha) => ha.hostessId).toList();
  }

  /// Add a new hostess assignment
  Visit addHostessAssignment(String hostessId) {
    if (!isActive) {
      throw Exception('Cannot modify hostess assignments for a closed visit');
    }

    final newAssignment = HostessAssignment.create(
      hostessId: hostessId,
      visitId: id,
    );

    return copyWith(
      hostessAssignments: [...hostessAssignments, newAssignment],
    );
  }

  /// Remove a hostess assignment (mark as unassigned)
  Visit removeHostessAssignment(String hostessId) {
    if (!isActive) {
      throw Exception('Cannot modify hostess assignments for a closed visit');
    }

    final updatedAssignments = hostessAssignments.map((assignment) {
      if (assignment.hostessId == hostessId && assignment.isActive) {
        return assignment.unassign();
      }
      return assignment;
    }).toList();

    return copyWith(hostessAssignments: updatedAssignments);
  }
} 