import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lombaro/models/models.dart';
import 'package:lombaro/providers/app_provider.dart';
import '../mocks/test_data_service.dart';

void main() {
  group('AppProvider Tests', () {
    late ProviderContainer container;
    late TestDataService testDataService;

    setUp(() {
      testDataService = TestDataService();
      container = ProviderContainer(
        overrides: [
          appProvider.overrideWith((ref) => AppProvider(testDataService)),
        ],
      );
    });

    tearDown(() {
      container.dispose();
      testDataService.clear();
    });

    group('Initialization', () {
      test('should start with empty data', () {
        final provider = container.read(appProvider);
        expect(provider.pubs, isEmpty);
        expect(provider.hostesses, isEmpty);
        expect(provider.visits, isEmpty);
        expect(provider.activeVisit, isNull);
        expect(provider.personalTips, isEmpty);
      });

      test('should initialize with test data', () async {
        // Set up test data
        final testPub = Pub.create(name: 'Test Pub', address: 'Test Address');
        final testHostess = Hostess.create(name: 'Test Hostess');

        testDataService.setTestData(
          pubs: [testPub],
          hostesses: [testHostess],
        );

        final provider = container.read(appProvider);
        await provider.initialize();

        expect(provider.pubs, contains(testPub));
        expect(provider.hostesses, contains(testHostess));
      });
    });

    group('Pub Management', () {
      test('should add pub correctly', () async {
        final provider = container.read(appProvider);
        final pub = Pub.create(name: 'Test Pub', address: 'Test Address');

        await provider.addPub(pub);

        expect(provider.pubs, contains(pub));
        expect(provider.pubs.length, equals(1));
      });

      test('should update pub correctly', () async {
        final provider = container.read(appProvider);
        final pub = Pub.create(name: 'Test Pub', address: 'Test Address');
        await provider.addPub(pub);

        final updatedPub = pub.copyWith(name: 'Updated Pub');
        await provider.updatePub(updatedPub);

        expect(provider.pubs.first.name, equals('Updated Pub'));
        expect(provider.pubs.length, equals(1));
      });

      test('should delete pub correctly', () async {
        final provider = container.read(appProvider);
        final pub = Pub.create(name: 'Test Pub', address: 'Test Address');
        await provider.addPub(pub);

        await provider.deletePub(pub.id);

        expect(provider.pubs, isEmpty);
      });

      test('should get hostesses for pub', () async {
        final provider = container.read(appProvider);
        final pub = Pub.create(name: 'Test Pub', address: 'Test Address');
        final hostess = Hostess.create(name: 'Test Hostess', pubIds: [pub.id]);

        await provider.addPub(pub);
        await provider.addHostess(hostess);

        final pubHostesses = provider.getHostessesForPub(pub.id);
        expect(pubHostesses, contains(hostess));
      });
    });

    group('Hostess Management', () {
      test('should add hostess correctly', () async {
        final provider = container.read(appProvider);
        final hostess = Hostess.create(name: 'Test Hostess');

        await provider.addHostess(hostess);

        expect(provider.hostesses, contains(hostess));
        expect(provider.hostesses.length, equals(1));
      });

      test('should update hostess correctly', () async {
        final provider = container.read(appProvider);
        final hostess = Hostess.create(name: 'Test Hostess');
        await provider.addHostess(hostess);

        final updatedHostess = hostess.copyWith(name: 'Updated Hostess');
        await provider.updateHostess(updatedHostess);

        expect(provider.hostesses.first.name, equals('Updated Hostess'));
        expect(provider.hostesses.length, equals(1));
      });

      test('should remove hostess from pub correctly', () async {
        final provider = container.read(appProvider);
        final pub = Pub.create(name: 'Test Pub', address: 'Test Address');
        final hostess = Hostess.create(name: 'Test Hostess', pubIds: [pub.id]);

        await provider.addPub(pub);
        await provider.addHostess(hostess);

        await provider.removeHostessFromPub(hostess.id, pub.id);

        final updatedHostess =
            provider.hostesses.firstWhere((h) => h.id == hostess.id);
        expect(updatedHostess.pubIds, isEmpty);
      });
    });

    group('Visit Management', () {
      test('should start visit correctly', () async {
        final provider = container.read(appProvider);
        final pub = Pub.create(name: 'Test Pub', address: 'Test Address');
        await provider.addPub(pub);

        await provider.startVisit(pub.id);

        expect(provider.activeVisit, isNotNull);
        expect(provider.activeVisit!.pubId, equals(pub.id));
        expect(provider.activeVisit!.isActive, isTrue);
      });

      test('should not start visit when one is active', () async {
        final provider = container.read(appProvider);
        final pub = Pub.create(name: 'Test Pub', address: 'Test Address');
        await provider.addPub(pub);

        await provider.startVisit(pub.id);

        expect(() => provider.startVisit(pub.id), throwsException);
      });

      test('should end visit correctly', () async {
        final provider = container.read(appProvider);
        final pub = Pub.create(name: 'Test Pub', address: 'Test Address');
        await provider.addPub(pub);
        await provider.startVisit(pub.id);

        await provider.endVisit();

        expect(provider.activeVisit, isNull);
        expect(provider.visits, hasLength(1));
        expect(provider.visits.first.isActive, isFalse);
      });

      test('should add order to active visit', () async {
        final provider = container.read(appProvider);
        final pub = Pub.create(name: 'Test Pub', address: 'Test Address');
        final hostess = Hostess.create(name: 'Test Hostess');
        await provider.addPub(pub);
        await provider.addHostess(hostess);
        await provider.startVisit(pub.id);

        final order = Order.create(hostessId: hostess.id);
        await provider.addOrder(order);

        expect(provider.activeVisit!.orders, contains(order));
      });

      test('should not add order when no active visit', () async {
        final provider = container.read(appProvider);
        final hostess = Hostess.create(name: 'Test Hostess');
        await provider.addHostess(hostess);
        final order = Order.create(hostessId: hostess.id);

        expect(() => provider.addOrder(order), throwsException);
      });
    });

    group('Hostess Assignment', () {
      test('should add hostess to visit', () async {
        final provider = container.read(appProvider);
        final pub = Pub.create(name: 'Test Pub', address: 'Test Address');
        final hostess = Hostess.create(name: 'Test Hostess');

        await provider.addPub(pub);
        await provider.addHostess(hostess);
        await provider.startVisit(pub.id);

        await provider.addHostessToVisit(hostess.id);

        expect(provider.activeVisit!.activeHostessIds, contains(hostess.id));
      });

      test('should remove hostess from visit', () async {
        final provider = container.read(appProvider);
        final pub = Pub.create(name: 'Test Pub', address: 'Test Address');
        final hostess = Hostess.create(name: 'Test Hostess');

        await provider.addPub(pub);
        await provider.addHostess(hostess);
        await provider.startVisit(pub.id);
        await provider.addHostessToVisit(hostess.id);

        await provider.removeHostessFromVisit(hostess.id);

        expect(provider.activeVisit!.activeHostessIds, isEmpty);
      });
    });

    group('Personal Tips', () {
      test('should add personal tip correctly', () async {
        final provider = container.read(appProvider);
        final hostess = Hostess.create(name: 'Test Hostess');
        await provider.addHostess(hostess);

        final tip = PersonalTip.create(hostessId: hostess.id, amount: 10.0);
        await provider.addPersonalTip(tip);

        expect(provider.personalTips, contains(tip));
      });

      test('should get personal tips for hostess', () async {
        final provider = container.read(appProvider);
        final hostess = Hostess.create(name: 'Test Hostess');
        await provider.addHostess(hostess);

        final tip1 = PersonalTip.create(hostessId: hostess.id, amount: 10.0);
        final tip2 = PersonalTip.create(hostessId: hostess.id, amount: 15.0);

        await provider.addPersonalTip(tip1);
        await provider.addPersonalTip(tip2);

        final hostessTips = provider.getPersonalTipsForHostess(hostess.id);
        expect(hostessTips, hasLength(2));
        expect(hostessTips, containsAll([tip1, tip2]));
      });

      test('should calculate total personal tips for hostess', () async {
        final provider = container.read(appProvider);
        final hostess = Hostess.create(name: 'Test Hostess');
        await provider.addHostess(hostess);

        final tip1 = PersonalTip.create(hostessId: hostess.id, amount: 10.0);
        final tip2 = PersonalTip.create(hostessId: hostess.id, amount: 15.0);

        await provider.addPersonalTip(tip1);
        await provider.addPersonalTip(tip2);

        final total = provider.getTotalPersonalTipsForHostess(hostess.id);
        expect(total, equals(25.0));
      });
    });

    group('Data Analysis', () {
      test('should track visits correctly', () async {
        final provider = container.read(appProvider);
        final pub = Pub.create(name: 'Test Pub', address: 'Test Address');
        await provider.addPub(pub);

        await provider.startVisit(pub.id);
        await provider.endVisit();

        expect(provider.visits, hasLength(1));
        expect(provider.visits.first.pubId, equals(pub.id));
        expect(provider.visits.first.isActive, isFalse);
      });

      test('should track orders correctly', () async {
        final provider = container.read(appProvider);
        final pub = Pub.create(name: 'Test Pub', address: 'Test Address');
        final hostess = Hostess.create(name: 'Test Hostess');
        await provider.addPub(pub);
        await provider.addHostess(hostess);

        await provider.startVisit(pub.id);
        final order = Order.create(hostessId: hostess.id);
        await provider.addOrder(order);
        await provider.endVisit();

        expect(provider.visits, hasLength(1));
        expect(provider.visits.first.orders, hasLength(1));
        expect(provider.visits.first.orders.first, equals(order));
      });
    });
  });
}
