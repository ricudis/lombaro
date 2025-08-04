import 'package:uuid/uuid.dart';
import 'pub.dart';

/// Represents an individual item within an order
class OrderItem {
  final String id;
  final String menuItemId;
  final String name;
  final double price;
  final int quantity;
  final ItemCategory category;
  final DateTime timestamp;

  const OrderItem({
    required this.id,
    required this.menuItemId,
    required this.name,
    required this.price,
    required this.quantity,
    required this.category,
    required this.timestamp,
  });

  OrderItem copyWith({
    String? id,
    String? menuItemId,
    String? name,
    double? price,
    int? quantity,
    ItemCategory? category,
    DateTime? timestamp,
  }) {
    return OrderItem(
      id: id ?? this.id,
      menuItemId: menuItemId ?? this.menuItemId,
      name: name ?? this.name,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
      category: category ?? this.category,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'menuItemId': menuItemId,
      'name': name,
      'price': price,
      'quantity': quantity,
      'category': category.name,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      id: json['id'] as String,
      menuItemId: json['menuItemId'] as String,
      name: json['name'] as String,
      price: json['price'] as double,
      quantity: json['quantity'] as int,
      category: ItemCategory.values.firstWhere(
        (e) => e.name == json['category'],
        orElse: () => ItemCategory.drink,
      ),
      timestamp: DateTime.parse(json['timestamp'] as String),
    );
  }

  factory OrderItem.create({
    required MenuItem menuItem,
    required int quantity,
  }) {
    return OrderItem(
      id: const Uuid().v4(),
      menuItemId: menuItem.id,
      name: menuItem.name,
      price: menuItem.price,
      quantity: quantity,
      category: menuItem.category,
      timestamp: DateTime.now(),
    );
  }

  /// Calculate the total cost for this order item
  double get totalCost => price * quantity;
} 