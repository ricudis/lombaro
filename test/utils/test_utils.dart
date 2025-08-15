import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lombaro/models/models.dart';
import 'package:lombaro/providers/app_provider.dart';
import '../mocks/test_data_service.dart';

/// Test utilities for setting up providers with test data
class TestUtils {
  /// Create a ProviderContainer with TestDataService
  static ProviderContainer createTestContainer() {
    final testDataService = TestDataService();
    return ProviderContainer(
      overrides: [
        appProvider.overrideWith((ref) => AppProvider(testDataService)),
      ],
    );
  }

  /// Create a ProviderContainer with pre-loaded test data
  static ProviderContainer createTestContainerWithData({
    List<Pub>? pubs,
    List<Hostess>? hostesses,
    List<Visit>? visits,
    Visit? activeVisit,
    List<PersonalTip>? personalTips,
  }) {
    final testDataService = TestDataService();
    testDataService.setTestData(
      pubs: pubs,
      hostesses: hostesses,
      visits: visits,
      activeVisit: activeVisit,
      personalTips: personalTips,
    );

    return ProviderContainer(
      overrides: [
        appProvider.overrideWith((ref) => AppProvider(testDataService)),
      ],
    );
  }

  /// Create sample test data
  static Map<String, dynamic> createSampleData() {
    final hostess1 = Hostess.create(name: 'Sarah', contact: 'sarah@test.com');
    final hostess2 = Hostess.create(name: 'Emma', contact: 'emma@test.com');

    final pub1 = Pub.create(
      name: 'The Red Lion',
      address: '123 Main Street',
      hourlyRate: 15.0,
      drinkPrice: 8.0,
      hostessIds: [hostess1.id],
    );

    final pub2 = Pub.create(
      name: 'The Blue Anchor',
      address: '456 Oak Avenue',
      hourlyRate: 18.0,
      drinkPrice: 10.0,
      hostessIds: [hostess2.id],
    );

    return {
      'hostesses': [hostess1, hostess2],
      'pubs': [pub1, pub2],
    };
  }

  /// Create a sample visit
  static Visit createSampleVisit(String pubId) {
    return Visit.create(pubId: pubId);
  }

  /// Create a sample order
  static Order createSampleOrder(String hostessId) {
    return Order.create(hostessId: hostessId);
  }

  /// Create a sample personal tip
  static PersonalTip createSampleTip(String hostessId, double amount) {
    return PersonalTip.create(hostessId: hostessId, amount: amount);
  }
}
