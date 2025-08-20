import 'package:uuid/uuid.dart';
import '../services/hostess_price_service.dart';

/// Represents a pub with menu items and hostess assignments
class Pub {
  final String id;
  final String name;
  final String address;
  final double hourlyRate;
  final double minuteRate;
  final double drinkPrice;
  final List<String> hostessIds;
  final List<MenuItem> menuItems;
  final double totalSpent;
  final String? imagePath;

  // Tiered pricing structure
  final int initialMinutes;
  final double initialCost;
  final double subsequentRatePerMinute;

  const Pub({
    required this.id,
    required this.name,
    required this.address,
    required this.hourlyRate,
    required this.minuteRate,
    required this.drinkPrice,
    required this.hostessIds,
    required this.menuItems,
    this.totalSpent = 0.0,
    this.imagePath,
    this.initialMinutes = 0,
    this.initialCost = 0.0,
    this.subsequentRatePerMinute = 0.0,
  });

  Pub copyWith({
    String? id,
    String? name,
    String? address,
    double? hourlyRate,
    double? minuteRate,
    double? drinkPrice,
    List<String>? hostessIds,
    List<MenuItem>? menuItems,
    double? totalSpent,
    String? imagePath,
    int? initialMinutes,
    double? initialCost,
    double? subsequentRatePerMinute,
  }) {
    return Pub(
      id: id ?? this.id,
      name: name ?? this.name,
      address: address ?? this.address,
      hourlyRate: hourlyRate ?? this.hourlyRate,
      minuteRate: minuteRate ?? this.minuteRate,
      drinkPrice: drinkPrice ?? this.drinkPrice,
      hostessIds: hostessIds ?? this.hostessIds,
      menuItems: menuItems ?? this.menuItems,
      totalSpent: totalSpent ?? this.totalSpent,
      imagePath: imagePath ?? this.imagePath,
      initialMinutes: initialMinutes ?? this.initialMinutes,
      initialCost: initialCost ?? this.initialCost,
      subsequentRatePerMinute:
          subsequentRatePerMinute ?? this.subsequentRatePerMinute,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'address': address,
      'hourlyRate': hourlyRate,
      'minuteRate': minuteRate,
      'drinkPrice': drinkPrice,
      'hostessIds': hostessIds,
      'menuItems': menuItems.map((item) => item.toJson()).toList(),
      'totalSpent': totalSpent,
      'imagePath': imagePath,
      'initialMinutes': initialMinutes,
      'initialCost': initialCost,
      'subsequentRatePerMinute': subsequentRatePerMinute,
    };
  }

  factory Pub.fromJson(Map<String, dynamic> json) {
    final hourlyRate = json['hourlyRate'] as double? ?? 15.0;
    final minuteRate = json['minuteRate'] as double? ?? (hourlyRate / 60.0);

    return Pub(
      id: json['id'] as String,
      name: json['name'] as String,
      address: json['address'] as String,
      hourlyRate: hourlyRate,
      minuteRate: minuteRate,
      drinkPrice: json['drinkPrice'] as double? ?? 8.0,
      hostessIds: List<String>.from(json['hostessIds'] ?? []),
      menuItems: (json['menuItems'] as List)
          .map((item) => MenuItem.fromJson(item))
          .toList(),
      totalSpent: json['totalSpent'] as double? ?? 0.0,
      imagePath: json['imagePath'] as String?,
      initialMinutes: json['initialMinutes'] as int? ?? 0,
      initialCost: json['initialCost'] as double? ?? 0.0,
      subsequentRatePerMinute:
          json['subsequentRatePerMinute'] as double? ?? 0.0,
    );
  }

  factory Pub.create({
    required String name,
    required String address,
    double hourlyRate = 15.0,
    double? minuteRate,
    double drinkPrice = 8.0,
    List<String> hostessIds = const [],
    List<MenuItem> menuItems = const [],
    String? imagePath,
    int initialMinutes = 0,
    double initialCost = 0.0,
    double subsequentRatePerMinute = 0.0,
  }) {
    final calculatedMinuteRate = minuteRate ?? (hourlyRate / 60.0);

    return Pub(
      id: const Uuid().v4(),
      name: name,
      address: address,
      hourlyRate: hourlyRate,
      minuteRate: calculatedMinuteRate,
      drinkPrice: drinkPrice,
      hostessIds: hostessIds,
      menuItems: menuItems,
      imagePath: imagePath,
      initialMinutes: initialMinutes,
      initialCost: initialCost,
      subsequentRatePerMinute: subsequentRatePerMinute,
    );
  }

  /// Calculate the total cost for hostess services at this pub using per-minute rate
  double calculateServiceCost(Duration duration) {
    return HostessPriceService.calculateServiceCost(duration, minuteRate);
  }

  /// Calculate the total cost for hostess services using tiered pricing
  double calculateTieredServiceCost(Duration duration) {
    return HostessPriceService.calculateTieredServiceCost(
      duration,
      initialMinutes,
      initialCost,
      subsequentRatePerMinute,
    );
  }

  /// Check if this pub uses tiered pricing
  bool get usesTieredPricing {
    return initialMinutes > 0 &&
        initialCost > 0.0 &&
        subsequentRatePerMinute > 0.0;
  }
}

/// Represents a menu item available at a pub
class MenuItem {
  final String id;
  final String name;
  final double price;
  final ItemCategory category;

  const MenuItem({
    required this.id,
    required this.name,
    required this.price,
    required this.category,
  });

  MenuItem copyWith({
    String? id,
    String? name,
    double? price,
    ItemCategory? category,
  }) {
    return MenuItem(
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
      category: category ?? this.category,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'category': category.name,
    };
  }

  factory MenuItem.fromJson(Map<String, dynamic> json) {
    return MenuItem(
      id: json['id'] as String,
      name: json['name'] as String,
      price: json['price'] as double,
      category: ItemCategory.values.firstWhere(
        (e) => e.name == json['category'],
      ),
    );
  }

  factory MenuItem.create({
    required String name,
    required double price,
    required ItemCategory category,
  }) {
    return MenuItem(
      id: const Uuid().v4(),
      name: name,
      price: price,
      category: category,
    );
  }
}

/// Categories for menu items
enum ItemCategory {
  drink,
  food,
  service,
  hostessTime,
  hostessDrink,
  hostessTip,
}
