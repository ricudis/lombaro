import 'package:uuid/uuid.dart';

/// Represents a waitress who can work at multiple pubs
class Waitress {
  final String id;
  final String name;
  final List<String> pubIds;

  const Waitress({
    required this.id,
    required this.name,
    required this.pubIds,
  });

  Waitress copyWith({
    String? id,
    String? name,
    List<String>? pubIds,
  }) {
    return Waitress(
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

  factory Waitress.fromJson(Map<String, dynamic> json) {
    return Waitress(
      id: json['id'] as String,
      name: json['name'] as String,
      pubIds: List<String>.from(json['pubIds']),
    );
  }

  factory Waitress.create({
    required String name,
    List<String> pubIds = const [],
  }) {
    return Waitress(
      id: const Uuid().v4(),
      name: name,
      pubIds: pubIds,
    );
  }
} 