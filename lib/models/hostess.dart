import 'package:uuid/uuid.dart';

/// Represents a hostess who can work at multiple pubs
class Hostess {
  final String id;
  final String name;
  final String contact;
  final List<String> pubIds;

  const Hostess({
    required this.id,
    required this.name,
    required this.contact,
    required this.pubIds,
  });

  Hostess copyWith({
    String? id,
    String? name,
    String? contact,
    List<String>? pubIds,
  }) {
    return Hostess(
      id: id ?? this.id,
      name: name ?? this.name,
      contact: contact ?? this.contact,
      pubIds: pubIds ?? this.pubIds,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'contact': contact,
      'pubIds': pubIds,
    };
  }

  factory Hostess.fromJson(Map<String, dynamic> json) {
    return Hostess(
      id: json['id'] as String,
      name: json['name'] as String,
      contact: json['contact'] as String? ?? '',
      pubIds: List<String>.from(json['pubIds']),
    );
  }

  factory Hostess.create({
    required String name,
    String contact = '',
    List<String> pubIds = const [],
  }) {
    return Hostess(
      id: const Uuid().v4(),
      name: name,
      contact: contact,
      pubIds: pubIds,
    );
  }
}
