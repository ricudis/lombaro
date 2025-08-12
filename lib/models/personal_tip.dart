import 'package:uuid/uuid.dart';

/// Represents a personal tip given to a hostess (not tied to a visit)
class PersonalTip {
  final String id;
  final String hostessId;
  final double amount;
  final String note;
  final DateTime timestamp;

  const PersonalTip({
    required this.id,
    required this.hostessId,
    required this.amount,
    required this.note,
    required this.timestamp,
  });

  PersonalTip copyWith({
    String? id,
    String? hostessId,
    double? amount,
    String? note,
    DateTime? timestamp,
  }) {
    return PersonalTip(
      id: id ?? this.id,
      hostessId: hostessId ?? this.hostessId,
      amount: amount ?? this.amount,
      note: note ?? this.note,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'hostessId': hostessId,
      'amount': amount,
      'note': note,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory PersonalTip.fromJson(Map<String, dynamic> json) {
    return PersonalTip(
      id: json['id'] as String,
      hostessId: json['hostessId'] as String,
      amount: (json['amount'] as num).toDouble(),
      note: json['note'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
    );
  }

  factory PersonalTip.create({
    required String hostessId,
    required double amount,
    String note = '',
  }) {
    return PersonalTip(
      id: const Uuid().v4(),
      hostessId: hostessId,
      amount: amount,
      note: note,
      timestamp: DateTime.now(),
    );
  }
}
