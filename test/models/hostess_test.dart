import 'package:flutter_test/flutter_test.dart';
import 'package:lombaro/models/hostess.dart';

void main() {
  group('Hostess Model Tests', () {
    test('should create hostess with required fields', () {
      const hostess = Hostess(
        id: 'test-id',
        name: 'Test Hostess',
        contact: 'test@example.com',
        pubIds: ['pub1', 'pub2'],
      );

      expect(hostess.id, equals('test-id'));
      expect(hostess.name, equals('Test Hostess'));
      expect(hostess.contact, equals('test@example.com'));
      expect(hostess.pubIds, equals(['pub1', 'pub2']));
      expect(hostess.imagePath, isNull);
    });

    test('should create hostess with factory method', () {
      final hostess = Hostess.create(
        name: 'Test Hostess',
        contact: 'test@example.com',
        pubIds: ['pub1', 'pub2'],
        imagePath: '/path/to/image.jpg',
      );

      expect(hostess.name, equals('Test Hostess'));
      expect(hostess.contact, equals('test@example.com'));
      expect(hostess.pubIds, equals(['pub1', 'pub2']));
      expect(hostess.imagePath, equals('/path/to/image.jpg'));
      expect(hostess.id, isNotEmpty);
      expect(hostess.id.length, greaterThan(10)); // UUID should be long
    });

    test('should create hostess with default values', () {
      final hostess = Hostess.create(name: 'Test Hostess');

      expect(hostess.name, equals('Test Hostess'));
      expect(hostess.contact, equals(''));
      expect(hostess.pubIds, isEmpty);
      expect(hostess.imagePath, isNull);
    });

    test('should copy hostess with new values', () {
      const originalHostess = Hostess(
        id: 'test-id',
        name: 'Original Name',
        contact: 'original@example.com',
        pubIds: ['pub1'],
        imagePath: '/original/path.jpg',
      );

      final copiedHostess = originalHostess.copyWith(
        name: 'New Name',
        contact: 'new@example.com',
        pubIds: ['pub1', 'pub2'],
        imagePath: '/new/path.jpg',
      );

      expect(copiedHostess.id, equals('test-id')); // ID should remain the same
      expect(copiedHostess.name, equals('New Name'));
      expect(copiedHostess.contact, equals('new@example.com'));
      expect(copiedHostess.pubIds, equals(['pub1', 'pub2']));
      expect(copiedHostess.imagePath, equals('/new/path.jpg'));
    });

    test('should copy hostess with partial values', () {
      const originalHostess = Hostess(
        id: 'test-id',
        name: 'Original Name',
        contact: 'original@example.com',
        pubIds: ['pub1'],
        imagePath: '/original/path.jpg',
      );

      final copiedHostess = originalHostess.copyWith(name: 'New Name');

      expect(copiedHostess.id, equals('test-id'));
      expect(copiedHostess.name, equals('New Name'));
      expect(copiedHostess.contact,
          equals('original@example.com')); // Should remain unchanged
      expect(copiedHostess.pubIds, equals(['pub1'])); // Should remain unchanged
      expect(copiedHostess.imagePath,
          equals('/original/path.jpg')); // Should remain unchanged
    });

    test('should convert to JSON', () {
      const hostess = Hostess(
        id: 'test-id',
        name: 'Test Hostess',
        contact: 'test@example.com',
        pubIds: ['pub1', 'pub2'],
        imagePath: '/path/to/image.jpg',
      );

      final json = hostess.toJson();

      expect(json['id'], equals('test-id'));
      expect(json['name'], equals('Test Hostess'));
      expect(json['contact'], equals('test@example.com'));
      expect(json['pubIds'], equals(['pub1', 'pub2']));
      expect(json['imagePath'], equals('/path/to/image.jpg'));
    });

    test('should create from JSON', () {
      final json = {
        'id': 'test-id',
        'name': 'Test Hostess',
        'contact': 'test@example.com',
        'pubIds': ['pub1', 'pub2'],
        'imagePath': '/path/to/image.jpg',
      };

      final hostess = Hostess.fromJson(json);

      expect(hostess.id, equals('test-id'));
      expect(hostess.name, equals('Test Hostess'));
      expect(hostess.contact, equals('test@example.com'));
      expect(hostess.pubIds, equals(['pub1', 'pub2']));
      expect(hostess.imagePath, equals('/path/to/image.jpg'));
    });

    test('should create from JSON with missing optional fields', () {
      final json = {
        'id': 'test-id',
        'name': 'Test Hostess',
        'pubIds': ['pub1'],
      };

      final hostess = Hostess.fromJson(json);

      expect(hostess.id, equals('test-id'));
      expect(hostess.name, equals('Test Hostess'));
      expect(hostess.contact, equals('')); // Default value
      expect(hostess.pubIds, equals(['pub1']));
      expect(hostess.imagePath, isNull);
    });

    test('should handle empty contact in JSON', () {
      final json = {
        'id': 'test-id',
        'name': 'Test Hostess',
        'contact': null,
        'pubIds': ['pub1'],
      };

      final hostess = Hostess.fromJson(json);

      expect(hostess.contact, equals('')); // Should default to empty string
    });

    test('should be equal when all fields are the same', () {
      const hostess1 = Hostess(
        id: 'test-id',
        name: 'Test Hostess',
        contact: 'test@example.com',
        pubIds: ['pub1'],
      );

      const hostess2 = Hostess(
        id: 'test-id',
        name: 'Test Hostess',
        contact: 'test@example.com',
        pubIds: ['pub1'],
      );

      expect(hostess1, equals(hostess2));
    });

    test('should not be equal when fields differ', () {
      const hostess1 = Hostess(
        id: 'test-id',
        name: 'Test Hostess',
        contact: 'test@example.com',
        pubIds: ['pub1'],
      );

      const hostess2 = Hostess(
        id: 'test-id',
        name: 'Different Name',
        contact: 'test@example.com',
        pubIds: ['pub1'],
      );

      expect(hostess1, isNot(equals(hostess2)));
    });

    test('should have consistent hashCode', () {
      const hostess1 = Hostess(
        id: 'test-id',
        name: 'Test Hostess',
        contact: 'test@example.com',
        pubIds: ['pub1'],
      );

      const hostess2 = Hostess(
        id: 'test-id',
        name: 'Test Hostess',
        contact: 'test@example.com',
        pubIds: ['pub1'],
      );

      expect(hostess1.hashCode, equals(hostess2.hashCode));
    });
  });
}
