import 'package:uuid/uuid.dart';
import 'order.dart';
import 'order_item.dart';
import 'pub.dart';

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

  /// Calculate the total hostess cost for this visit
  double calculateHostessCost(Pub pub) {
    double totalHostessCost = 0.0;

    // Group hostess time orders by hostess ID to handle multiple assignments
    final hostessAssignments = <String, List<Order>>{};

    for (final order in hostessTimeOrders) {
      hostessAssignments.putIfAbsent(order.hostessId, () => []).add(order);
    }

    // Calculate cost for each hostess based on their total time
    for (final entry in hostessAssignments.entries) {
      final hostessId = entry.key;
      final hostessOrders = entry.value;

      // Calculate total duration for this hostess across all their assignments
      Duration totalDuration = Duration.zero;

      for (final order in hostessOrders) {
        // Find hostess time item (we don't need to store it since we're not using the quantity)
        order.items.firstWhere(
          (item) => item.category == ItemCategory.hostessTime,
          orElse: () => OrderItem.create(
            menuItem: MenuItem.create(
              name: 'Hostess Time',
              price: 0.0,
              category: ItemCategory.hostessTime,
            ),
            quantity: 0,
          ),
        );

        // For completed visits, calculate duration from assignment to visit end
        // For active visits, calculate duration from assignment to now
        final isHostessActive =
            isActive && activeHostessIds.contains(hostessId);
        final hostessEndTime =
            isHostessActive ? DateTime.now() : endTime ?? DateTime.now();
        final duration = hostessEndTime.difference(order.timestamp);

        // Only count positive durations (avoid negative durations from future timestamps)
        if (duration.isNegative == false) {
          totalDuration += duration;
        }
      }

      // Calculate cost for this hostess's total time
      totalHostessCost += pub.calculateServiceCost(totalDuration);
    }

    return totalHostessCost;
  }

  /// Calculate the total bill including tip and hostess costs
  double calculateTotalBill(Pub pub) {
    final orderCost = totalOrderCost;
    final hostessCost = calculateHostessCost(pub);
    return orderCost + hostessCost + tip;
  }

  /// Backward compatibility getter for total bill (requires pub for hostess cost calculation)
  double get totalBill {
    // This is a legacy getter that doesn't include hostess costs
    // Use calculateTotalBill(Pub pub) instead for proper billing
    return totalOrderCost + tip;
  }

  /// Add an order to this visit
  Visit addOrder(Order order) {
    return copyWith(orders: [...orders, order]);
  }

  /// End the visit
  Visit end() {
    // First, remove all active hostesses by setting their quantities to 0
    Visit visitWithHostessesRemoved = this;
    for (final hostessId in activeHostessIds) {
      // Find the hostess time order and set quantity to 0
      final updatedOrders = visitWithHostessesRemoved.orders.map((order) {
        if (order.hostessId == hostessId) {
          final updatedItems = order.items.map((item) {
            if (item.category == ItemCategory.hostessTime) {
              return item.copyWith(quantity: 0);
            }
            return item;
          }).toList();
          return order.copyWith(items: updatedItems);
        }
        return order;
      }).toList();

      visitWithHostessesRemoved =
          visitWithHostessesRemoved.copyWith(orders: updatedOrders);
    }

    // Then end the visit
    return visitWithHostessesRemoved.copyWith(
      endTime: DateTime.now(),
      isActive: false,
    );
  }

  /// Add a tip to the visit
  Visit addTip(double tipAmount) {
    return copyWith(tip: tip + tipAmount);
  }

  /// Get hostess time orders (orders with hostess time items)
  List<Order> get hostessTimeOrders {
    return orders
        .where((order) => order.items
            .any((item) => item.category == ItemCategory.hostessTime))
        .toList();
  }

  /// Get active hostess time orders (hostess time orders with quantity > 0)
  List<Order> get activeHostessTimeOrders {
    return hostessTimeOrders
        .where((order) => order.items.any((item) =>
            item.category == ItemCategory.hostessTime && item.quantity > 0))
        .toList();
  }

  /// Get hostess drink orders
  List<Order> get hostessDrinkOrders {
    return orders
        .where((order) => order.items
            .any((item) => item.category == ItemCategory.hostessDrink))
        .toList();
  }

  /// Get hostess tip orders
  List<Order> get hostessTipOrders {
    return orders
        .where((order) =>
            order.items.any((item) => item.category == ItemCategory.hostessTip))
        .toList();
  }

  /// Get all hostess IDs from hostess time orders
  List<String> get allHostessIds {
    final hostessIds = <String>{};
    for (final order in hostessTimeOrders) {
      for (final item in order.items) {
        if (item.category == ItemCategory.hostessTime && item.quantity > 0) {
          hostessIds.add(order.hostessId);
        }
      }
    }
    return hostessIds.toList();
  }

  /// Get active hostess IDs (hostesses currently assigned)
  List<String> get activeHostessIds {
    final hostessIds = <String>{};
    for (final order in activeHostessTimeOrders) {
      for (final item in order.items) {
        if (item.category == ItemCategory.hostessTime && item.quantity > 0) {
          hostessIds.add(order.hostessId);
        }
      }
    }
    return hostessIds.toList();
  }

  /// Get the current hostess (from most recent service order or first active hostess)
  String? get currentHostessId {
    // Find the most recent service order
    final serviceOrders = orders
        .where((order) =>
            order.items.any((item) => item.category == ItemCategory.service))
        .toList();

    if (serviceOrders.isNotEmpty) {
      return serviceOrders.last.hostessId;
    }

    // If no service orders, return the first active hostess
    final activeHostesses = activeHostessIds;
    return activeHostesses.isNotEmpty ? activeHostesses.first : null;
  }

  /// Add a hostess to the visit (creates a hostess order)
  Visit addHostess(String hostessId) {
    if (!isActive) {
      throw Exception('Cannot modify hostess assignments for a closed visit');
    }

    // Check if hostess is already active
    if (activeHostessIds.contains(hostessId)) {
      throw Exception('Hostess is already active in this visit');
    }

    // Create a hostess time order with quantity 1
    final hostessTimeMenuItem = MenuItem.create(
      name: 'Hostess Time',
      price: 0.0, // Price will be calculated based on duration
      category: ItemCategory.hostessTime,
    );

    final hostessTimeOrder = Order.create(
      hostessId: hostessId,
      items: [
        OrderItem.create(
          menuItem: hostessTimeMenuItem,
          quantity: 1,
        ),
      ],
    );

    return addOrder(hostessTimeOrder);
  }

  /// Get duration for a specific hostess
  Duration getHostessDuration(String hostessId) {
    // Get all hostess time orders for this hostess
    final hostessOrders = hostessTimeOrders
        .where((order) => order.hostessId == hostessId)
        .toList();

    if (hostessOrders.isEmpty) {
      return Duration.zero;
    }

    // Calculate total duration across all assignments for this hostess
    Duration totalDuration = Duration.zero;

    for (final order in hostessOrders) {
      // For completed visits, calculate duration from assignment to visit end
      // For active visits, calculate duration from assignment to now
      final isHostessActive = isActive && activeHostessIds.contains(hostessId);
      final hostessEndTime =
          isHostessActive ? DateTime.now() : endTime ?? DateTime.now();
      final duration = hostessEndTime.difference(order.timestamp);

      // Only count positive durations (avoid negative durations from future timestamps)
      if (duration.isNegative == false) {
        totalDuration += duration;
      }
    }

    return totalDuration;
  }

  /// Remove a hostess from the visit (sets quantity to 0)
  Visit removeHostess(String hostessId) {
    if (!isActive) {
      throw Exception('Cannot modify hostess assignments for a closed visit');
    }

    // Check if hostess is active
    if (!activeHostessIds.contains(hostessId)) {
      throw Exception('Hostess is not active in this visit');
    }

    // Find the hostess time order and set quantity to 0
    final updatedOrders = orders.map((order) {
      if (order.hostessId == hostessId) {
        final updatedItems = order.items.map((item) {
          if (item.category == ItemCategory.hostessTime) {
            return item.copyWith(quantity: 0);
          }
          return item;
        }).toList();
        return order.copyWith(items: updatedItems);
      }
      return order;
    }).toList();

    return copyWith(orders: updatedOrders);
  }
}
