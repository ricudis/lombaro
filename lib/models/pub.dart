import 'package:uuid/uuid.dart';

/// Represents a pub/bar establishment
class Pub {
  final String id;
  final String name;
  final String address;
  final double hourlyRate;
  final double drinkPrice;
  final List<String> waitressIds;
  final List<MenuItem> menuItems;
  final double totalSpent;

  const Pub({
    required this.id,
    required this.name,
    required this.address,
    required this.hourlyRate,
    required this.drinkPrice,
    required this.waitressIds,
    required this.menuItems,
    this.totalSpent = 0.0,
  });

  Pub copyWith({
    String? id,
    String? name,
    String? address,
    double? hourlyRate,
    double? drinkPrice,
    List<String>? waitressIds,
    List<MenuItem>? menuItems,
    double? totalSpent,
  }) {
    return Pub(
      id: id ?? this.id,
      name: name ?? this.name,
      address: address ?? this.address,
      hourlyRate: hourlyRate ?? this.hourlyRate,
      drinkPrice: drinkPrice ?? this.drinkPrice,
      waitressIds: waitressIds ?? this.waitressIds,
      menuItems: menuItems ?? this.menuItems,
      totalSpent: totalSpent ?? this.totalSpent,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'address': address,
      'hourlyRate': hourlyRate,
      'drinkPrice': drinkPrice,
      'waitressIds': waitressIds,
      'menuItems': menuItems.map((item) => item.toJson()).toList(),
      'totalSpent': totalSpent,
    };
  }

  factory Pub.fromJson(Map<String, dynamic> json) {
    return Pub(
      id: json['id'] as String,
      name: json['name'] as String,
      address: json['address'] as String,
      hourlyRate: json['hourlyRate'] as double? ?? 15.0,
      drinkPrice: json['drinkPrice'] as double? ?? 8.0,
      waitressIds: List<String>.from(json['waitressIds']),
      menuItems: (json['menuItems'] as List)
          .map((item) => MenuItem.fromJson(item))
          .toList(),
      totalSpent: json['totalSpent'] as double? ?? 0.0,
    );
  }

  factory Pub.create({
    required String name,
    required String address,
    double hourlyRate = 15.0,
    double drinkPrice = 8.0,
    List<String> waitressIds = const [],
    List<MenuItem> menuItems = const [],
  }) {
    return Pub(
      id: const Uuid().v4(),
      name: name,
      address: address,
      hourlyRate: hourlyRate,
      drinkPrice: drinkPrice,
      waitressIds: waitressIds,
      menuItems: menuItems,
    );
  }

  /// Calculate the total cost for waitress services at this pub
  double calculateServiceCost(Duration duration) {
    final hours = duration.inMinutes / 60.0;
    return hours * hourlyRate;
  }
}

/// Represents a menu item available at a pub
class MenuItem {
  final String id;
  final String name;
  final double price;
  final ItemCategory category;
  final bool isFavorite;

  const MenuItem({
    required this.id,
    required this.name,
    required this.price,
    required this.category,
    this.isFavorite = false,
  });

  MenuItem copyWith({
    String? id,
    String? name,
    double? price,
    ItemCategory? category,
    bool? isFavorite,
  }) {
    return MenuItem(
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
      category: category ?? this.category,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'category': category.name,
      'isFavorite': isFavorite,
    };
  }

  factory MenuItem.fromJson(Map<String, dynamic> json) {
    return MenuItem(
      id: json['id'] as String,
      name: json['name'] as String,
      price: json['price'] as double,
      category: ItemCategory.values.firstWhere(
        (e) => e.name == json['category'],
        orElse: () => ItemCategory.drink,
      ),
      isFavorite: json['isFavorite'] as bool? ?? false,
    );
  }

  factory MenuItem.create({
    required String name,
    required double price,
    required ItemCategory category,
    bool isFavorite = false,
  }) {
    return MenuItem(
      id: const Uuid().v4(),
      name: name,
      price: price,
      category: category,
      isFavorite: isFavorite,
    );
  }
}

/// Categories for menu items
enum ItemCategory {
  drink,
  food,
  service,
} 