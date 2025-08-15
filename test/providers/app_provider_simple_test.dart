import 'package:flutter_test/flutter_test.dart';
import 'package:lombaro/models/models.dart';
import 'package:lombaro/providers/app_provider.dart';
import '../utils/test_utils.dart';

void main() {
  group('AppProvider Simple Tests', () {
    test('should work with test utilities', () async {
      // Create test container with sample data
      final sampleData = TestUtils.createSampleData();
      final container = TestUtils.createTestContainerWithData(
        pubs: sampleData['pubs'] as List<Pub>,
        hostesses: sampleData['hostesses'] as List<Hostess>,
      );

      final provider = container.read(appProvider);
      await provider.initialize();

      // Verify data was loaded
      expect(provider.pubs, hasLength(2));
      expect(provider.hostesses, hasLength(2));
      expect(provider.pubs.first.name, equals('The Red Lion'));
      expect(provider.hostesses.first.name, equals('Sarah'));

      container.dispose();
    });

    test('should add and manage data easily', () async {
      final container = TestUtils.createTestContainer();
      final provider = container.read(appProvider);

      // Add a pub
      final pub = Pub.create(name: 'Test Pub', address: 'Test Address');
      await provider.addPub(pub);
      expect(provider.pubs, contains(pub));

      // Add a hostess
      final hostess = Hostess.create(name: 'Test Hostess');
      await provider.addHostess(hostess);
      expect(provider.hostesses, contains(hostess));

      // Start a visit
      await provider.startVisit(pub.id);
      expect(provider.activeVisit, isNotNull);
      expect(provider.activeVisit!.pubId, equals(pub.id));

      container.dispose();
    });
  });
}
