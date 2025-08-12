import 'package:uuid/uuid.dart';
import 'order_item.dart';

/// Represents a customer order containing multiple items
class Order {
  final String id;
  final String hostessId;
  final List<OrderItem> items;
  final DateTime timestamp;

  const Order({
    required this.id,
    required this.hostessId,
    required this.items,
    required this.timestamp,
  });

  Order copyWith({
    String? id,
    String? hostessId,
    List<OrderItem>? items,
    DateTime? timestamp,
  }) {
    return Order(
      id: id ?? this.id,
      hostessId: hostessId ?? this.hostessId,
      items: items ?? this.items,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'hostessId': hostessId,
      'items': items.map((item) => item.toJson()).toList(),
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'] as String,
      hostessId: json['hostessId'] as String? ?? json['waitressId'] as String,
      items: (json['items'] as List)
          .map((item) => OrderItem.fromJson(item))
          .toList(),
      timestamp: DateTime.parse(json['timestamp'] as String),
    );
  }

  factory Order.create({
    required String hostessId,
    List<OrderItem> items = const [],
  }) {
    return Order(
      id: const Uuid().v4(),
      hostessId: hostessId,
      items: items,
      timestamp: DateTime.now(),
    );
  }

  /// Calculate the total cost for this order
  double get totalCost {
    return items.fold(0.0, (sum, item) => sum + item.totalCost);
  }

  /// Add an item to this order
  Order addItem(OrderItem item) {
    return copyWith(items: [...items, item]);
  }

  /// Remove an item from this order
  Order removeItem(String itemId) {
    return copyWith(
      items: items.where((item) => item.id != itemId).toList(),
    );
  }
} 