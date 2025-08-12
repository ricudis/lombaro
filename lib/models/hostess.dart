import 'package:uuid/uuid.dart';

/// Represents a hostess who can work at multiple pubs
class Hostess {
  final String id;
  final String name;
  final List<String> pubIds;

  const Hostess({
    required this.id,
    required this.name,
    required this.pubIds,
  });

  Hostess copyWith({
    String? id,
    String? name,
    List<String>? pubIds,
  }) {
    return Hostess(
      id: id ?? this.id,
      name: name ?? this.name,
      pubIds: pubIds ?? this.pubIds,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'pubIds': pubIds,
    };
  }

  factory Hostess.fromJson(Map<String, dynamic> json) {
    return Hostess(
      id: json['id'] as String,
      name: json['name'] as String,
      pubIds: List<String>.from(json['pubIds']),
    );
  }

  factory Hostess.create({
    required String name,
    List<String> pubIds = const [],
  }) {
    return Hostess(
      id: const Uuid().v4(),
      name: name,
      pubIds: pubIds,
    );
  }
} 