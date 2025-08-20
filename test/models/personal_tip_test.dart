import 'package:flutter_test/flutter_test.dart';
import 'package:lombaro/models/personal_tip.dart';

void main() {
  group('PersonalTip Model Tests', () {
    test('should create personal tip with required fields', () {
      final timestamp = DateTime(2024, 1, 1, 10, 0);
      final personalTip = PersonalTip(
        id: 'test-id',
        hostessId: 'hostess-1',
        amount: 25.0,
        note: 'Great service!',
        timestamp: timestamp,
      );

      expect(personalTip.id, equals('test-id'));
      expect(personalTip.hostessId, equals('hostess-1'));
      expect(personalTip.amount, equals(25.0));
      expect(personalTip.note, equals('Great service!'));
      expect(personalTip.timestamp, equals(timestamp));
    });

    test('should create personal tip using factory method', () {
      final personalTip = PersonalTip.create(
        hostessId: 'hostess-1',
        amount: 30.0,
        note: 'Excellent service',
      );

      expect(personalTip.hostessId, equals('hostess-1'));
      expect(personalTip.amount, equals(30.0));
      expect(personalTip.note, equals('Excellent service'));
      expect(personalTip.id, isNotEmpty);
      expect(personalTip.timestamp, isA<DateTime>());
    });

    test('should create personal tip with default empty note', () {
      final personalTip = PersonalTip.create(
        hostessId: 'hostess-1',
        amount: 20.0,
      );

      expect(personalTip.hostessId, equals('hostess-1'));
      expect(personalTip.amount, equals(20.0));
      expect(personalTip.note, equals('')); // Default empty string
    });

    test('should copy personal tip with new values', () {
      final timestamp = DateTime(2024, 1, 1, 10, 0);
      final original = PersonalTip(
        id: '1',
        hostessId: 'hostess-1',
        amount: 25.0,
        note: 'Original note',
        timestamp: timestamp,
      );

      final copied = original.copyWith(
        hostessId: 'hostess-2',
        amount: 35.0,
        note: 'Updated note',
      );

      expect(copied.hostessId, equals('hostess-2'));
      expect(copied.amount, equals(35.0));
      expect(copied.note, equals('Updated note'));
      expect(copied.id, equals('1')); // Should remain unchanged
      expect(copied.timestamp, equals(timestamp)); // Should remain unchanged
    });

    test('should serialize and deserialize correctly', () {
      final timestamp = DateTime(2024, 1, 1, 10, 0);
      final personalTip = PersonalTip(
        id: 'test-id',
        hostessId: 'hostess-1',
        amount: 25.0,
        note: 'Great service!',
        timestamp: timestamp,
      );

      final json = personalTip.toJson();
      final deserialized = PersonalTip.fromJson(json);

      expect(deserialized.id, equals(personalTip.id));
      expect(deserialized.hostessId, equals(personalTip.hostessId));
      expect(deserialized.amount, equals(personalTip.amount));
      expect(deserialized.note, equals(personalTip.note));
      expect(deserialized.timestamp, equals(personalTip.timestamp));
    });

    test('should handle integer amount in JSON', () {
      final timestamp = DateTime(2024, 1, 1, 10, 0);
      final json = {
        'id': 'test-id',
        'hostessId': 'hostess-1',
        'amount': 25, // Integer instead of double
        'note': 'Great service!',
        'timestamp': timestamp.toIso8601String(),
      };

      final personalTip = PersonalTip.fromJson(json);

      expect(personalTip.amount, equals(25.0)); // Should be converted to double
    });

    test('should handle edge cases for amount', () {
      // Zero amount
      final zeroTip = PersonalTip.create(
        hostessId: 'hostess-1',
        amount: 0.0,
        note: 'No tip',
      );
      expect(zeroTip.amount, equals(0.0));

      // Negative amount (edge case)
      final negativeTip = PersonalTip.create(
        hostessId: 'hostess-1',
        amount: -5.0,
        note: 'Refund',
      );
      expect(negativeTip.amount, equals(-5.0));

      // Large amount
      final largeTip = PersonalTip.create(
        hostessId: 'hostess-1',
        amount: 1000.0,
        note: 'Very generous tip',
      );
      expect(largeTip.amount, equals(1000.0));
    });

    test('should handle different note lengths', () {
      // Empty note
      final emptyNoteTip = PersonalTip.create(
        hostessId: 'hostess-1',
        amount: 10.0,
        note: '',
      );
      expect(emptyNoteTip.note, equals(''));

      // Short note
      final shortNoteTip = PersonalTip.create(
        hostessId: 'hostess-1',
        amount: 15.0,
        note: 'Thanks',
      );
      expect(shortNoteTip.note, equals('Thanks'));

      // Long note
      final longNote =
          'This is a very long note that describes the excellent service provided by the hostess. She was very attentive and made the evening enjoyable.';
      final longNoteTip = PersonalTip.create(
        hostessId: 'hostess-1',
        amount: 50.0,
        note: longNote,
      );
      expect(longNoteTip.note, equals(longNote));
    });

    test('should handle special characters in note', () {
      final specialNote = 'Special chars: !@#\$%^&*()_+-=[]{}|;:,.<>?';
      final specialTip = PersonalTip.create(
        hostessId: 'hostess-1',
        amount: 20.0,
        note: specialNote,
      );

      expect(specialTip.note, equals(specialNote));
    });

    test('should handle unicode characters in note', () {
      final unicodeNote = 'Unicode: beer party thanks merci';
      final unicodeTip = PersonalTip.create(
        hostessId: 'hostess-1',
        amount: 25.0,
        note: unicodeNote,
      );

      expect(unicodeTip.note, equals(unicodeNote));
    });
  });
}
