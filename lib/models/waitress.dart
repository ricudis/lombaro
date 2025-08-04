import 'package:uuid/uuid.dart';

/// Represents a waitress who can work at multiple pubs
class Waitress {
  final String id;
  final String name;
  final double hourlyRate;
  final double drinkPrice;
  final List<String> pubIds;

  const Waitress({
    required this.id,
    required this.name,
    required this.hourlyRate,
    required this.drinkPrice,
    required this.pubIds,
  });

  Waitress copyWith({
    String? id,
    String? name,
    double? hourlyRate,
    double? drinkPrice,
    List<String>? pubIds,
  }) {
    return Waitress(
      id: id ?? this.id,
      name: name ?? this.name,
      hourlyRate: hourlyRate ?? this.hourlyRate,
      drinkPrice: drinkPrice ?? this.drinkPrice,
      pubIds: pubIds ?? this.pubIds,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'hourlyRate': hourlyRate,
      'drinkPrice': drinkPrice,
      'pubIds': pubIds,
    };
  }

  factory Waitress.fromJson(Map<String, dynamic> json) {
    return Waitress(
      id: json['id'] as String,
      name: json['name'] as String,
      hourlyRate: json['hourlyRate'] as double,
      drinkPrice: json['drinkPrice'] as double,
      pubIds: List<String>.from(json['pubIds']),
    );
  }

  factory Waitress.create({
    required String name,
    required double hourlyRate,
    required double drinkPrice,
    List<String> pubIds = const [],
  }) {
    return Waitress(
      id: const Uuid().v4(),
      name: name,
      hourlyRate: hourlyRate,
      drinkPrice: drinkPrice,
      pubIds: pubIds,
    );
  }

  /// Calculate the total cost for this waitress's services
  double calculateServiceCost(Duration duration) {
    final hours = duration.inMinutes / 60.0;
    return hours * hourlyRate;
  }
} 