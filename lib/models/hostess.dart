import 'package:uuid/uuid.dart';

/// Represents a hostess who can work at multiple pubs
class Hostess {
  final String id;
  final String name;
  final String contact;
  final List<String> pubIds;
  final String? imagePath;

  const Hostess({
    required this.id,
    required this.name,
    required this.contact,
    required this.pubIds,
    this.imagePath,
  });

  Hostess copyWith({
    String? id,
    String? name,
    String? contact,
    List<String>? pubIds,
    String? imagePath,
  }) {
    return Hostess(
      id: id ?? this.id,
      name: name ?? this.name,
      contact: contact ?? this.contact,
      pubIds: pubIds ?? this.pubIds,
      imagePath: imagePath ?? this.imagePath,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'contact': contact,
      'pubIds': pubIds,
      'imagePath': imagePath,
    };
  }

  factory Hostess.fromJson(Map<String, dynamic> json) {
    return Hostess(
      id: json['id'] as String,
      name: json['name'] as String,
      contact: json['contact'] as String? ?? '',
      pubIds: List<String>.from(json['pubIds']),
      imagePath: json['imagePath'] as String?,
    );
  }

  factory Hostess.create({
    required String name,
    String contact = '',
    List<String> pubIds = const [],
    String? imagePath,
  }) {
    return Hostess(
      id: const Uuid().v4(),
      name: name,
      contact: contact,
      pubIds: pubIds,
      imagePath: imagePath,
    );
  }
}
