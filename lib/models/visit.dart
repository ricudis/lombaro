import 'package:uuid/uuid.dart';
import 'order.dart';

/// Represents a customer's visit to a pub
class Visit {
  final String id;
  final String pubId;
  final DateTime startTime;
  final DateTime? endTime;
  final List<Order> orders;
  final double tip;
  final bool isActive;

  const Visit({
    required this.id,
    required this.pubId,
    required this.startTime,
    this.endTime,
    required this.orders,
    this.tip = 0.0,
    this.isActive = true,
  });

  Visit copyWith({
    String? id,
    String? pubId,
    DateTime? startTime,
    DateTime? endTime,
    List<Order>? orders,
    double? tip,
    bool? isActive,
  }) {
    return Visit(
      id: id ?? this.id,
      pubId: pubId ?? this.pubId,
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
  }) {
    return Visit(
      id: const Uuid().v4(),
      pubId: pubId,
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
    return copyWith(
      endTime: DateTime.now(),
      isActive: false,
    );
  }

  /// Add a tip to the visit
  Visit addTip(double tipAmount) {
    return copyWith(tip: tip + tipAmount);
  }
} 