import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mocktail/mocktail.dart';
import 'package:lombaro/providers/app_provider.dart';
import 'package:lombaro/models/models.dart';
import 'package:lombaro/services/data_service.dart';

class MockDataService extends Mock implements DataService {}

void main() {
  group('AppProvider Tests', () {
    late MockDataService mockDataService;
    late ProviderContainer container;

    setUp(() {
      mockDataService = MockDataService();
      container = ProviderContainer();
    });

    tearDown(() {
      container.dispose();
    });

    group('Initialization', () {
      test('should initialize with empty data', () {
        final provider = container.read(appProvider);

        expect(provider.pubs, isEmpty);
        expect(provider.hostesses, isEmpty);
        expect(provider.visits, isEmpty);
        expect(provider.activeVisit, isNull);
        expect(provider.personalTips, isEmpty);
        expect(provider.hasActiveVisit, isFalse);
      });

      test('should load data on initialize', () async {
        final samplePubs = [
          Pub.create(name: 'Test Pub', address: 'Test Address'),
        ];
        final sampleHostesses = [
          Hostess.create(name: 'Test Hostess'),
        ];
        final sampleVisits = [
          Visit.create(pubId: 'pub1'),
        ];

        when(() => mockDataService.initialize()).thenAnswer((_) async {});
        when(() => mockDataService.loadData()).thenAnswer((_) async {});
        when(() => mockDataService.pubs).thenReturn(samplePubs);
        when(() => mockDataService.hostesses).thenReturn(sampleHostesses);
        when(() => mockDataService.visits).thenReturn(sampleVisits);
        when(() => mockDataService.activeVisit).thenReturn(null);
        when(() => mockDataService.personalTips).thenReturn([]);

        final provider = container.read(appProvider);
        await provider.initialize();

        expect(provider.pubs, equals(samplePubs));
        expect(provider.hostesses, equals(sampleHostesses));
        expect(provider.visits, equals(sampleVisits));
      });
    });

    group('Pub Management', () {
      test('should add a new pub', () async {
        final provider = container.read(appProvider);
        final newPub = Pub.create(name: 'New Pub', address: 'New Address');

        when(() => mockDataService.savePubs(any())).thenAnswer((_) async {});

        await provider.addPub(newPub);

        expect(provider.pubs, contains(newPub));
        expect(provider.pubs.length, equals(1));
      });

      test('should update an existing pub', () async {
        final provider = container.read(appProvider);
        final originalPub =
            Pub.create(name: 'Original Pub', address: 'Original Address');
        final updatedPub = originalPub.copyWith(name: 'Updated Pub');

        provider.addPub(originalPub);
        when(() => mockDataService.savePubs(any())).thenAnswer((_) async {});

        await provider.updatePub(updatedPub);

        expect(provider.pubs.first.name, equals('Updated Pub'));
      });

      test('should delete a pub', () async {
        final provider = container.read(appProvider);
        final pub = Pub.create(name: 'Test Pub', address: 'Test Address');

        provider.addPub(pub);
        when(() => mockDataService.savePubs(any())).thenAnswer((_) async {});

        await provider.deletePub(pub.id);

        expect(provider.pubs, isEmpty);
      });

      test('should get hostesses for a pub', () {
        final provider = container.read(appProvider);
        final pub = Pub.create(name: 'Test Pub', address: 'Test Address');
        final hostess = Hostess.create(
          name: 'Test Hostess',
          pubIds: [pub.id],
        );

        provider.addPub(pub);
        provider.addHostess(hostess);

        final pubHostesses = provider.getHostessesForPub(pub.id);
        expect(pubHostesses, contains(hostess));
      });
    });

    group('Hostess Management', () {
      test('should add a new hostess', () async {
        final provider = container.read(appProvider);
        final newHostess = Hostess.create(name: 'New Hostess');

        when(() => mockDataService.saveHostesses(any()))
            .thenAnswer((_) async {});

        await provider.addHostess(newHostess);

        expect(provider.hostesses, contains(newHostess));
        expect(provider.hostesses.length, equals(1));
      });

      test('should update an existing hostess', () async {
        final provider = container.read(appProvider);
        final originalHostess = Hostess.create(name: 'Original Hostess');
        final updatedHostess =
            originalHostess.copyWith(name: 'Updated Hostess');

        provider.addHostess(originalHostess);
        when(() => mockDataService.saveHostesses(any()))
            .thenAnswer((_) async {});

        await provider.updateHostess(updatedHostess);

        expect(provider.hostesses.first.name, equals('Updated Hostess'));
      });

      test('should remove hostess from pub', () async {
        final provider = container.read(appProvider);
        final pub = Pub.create(name: 'Test Pub', address: 'Test Address');
        final hostess = Hostess.create(
          name: 'Test Hostess',
          pubIds: [pub.id],
        );

        provider.addPub(pub);
        provider.addHostess(hostess);
        when(() => mockDataService.saveHostesses(any()))
            .thenAnswer((_) async {});

        await provider.removeHostessFromPub(hostess.id, pub.id);

        expect(provider.hostesses.first.pubIds, isEmpty);
      });
    });

    group('Visit Management', () {
      test('should start a new visit', () async {
        final provider = container.read(appProvider);
        final pub = Pub.create(name: 'Test Pub', address: 'Test Address');

        provider.addPub(pub);
        when(() => mockDataService.saveActiveVisit(any()))
            .thenAnswer((_) async {});

        await provider.startVisit(pub.id);

        expect(provider.activeVisit, isNotNull);
        expect(provider.activeVisit!.pubId, equals(pub.id));
        expect(provider.activeVisit!.isActive, isTrue);
        expect(provider.hasActiveVisit, isTrue);
      });

      test('should not start visit when one is already active', () async {
        final provider = container.read(appProvider);
        final pub = Pub.create(name: 'Test Pub', address: 'Test Address');

        provider.addPub(pub);
        when(() => mockDataService.saveActiveVisit(any()))
            .thenAnswer((_) async {});

        await provider.startVisit(pub.id);

        expect(() => provider.startVisit(pub.id), throwsException);
      });

      test('should end an active visit', () async {
        final provider = container.read(appProvider);
        final pub = Pub.create(name: 'Test Pub', address: 'Test Address');

        provider.addPub(pub);
        when(() => mockDataService.saveActiveVisit(any()))
            .thenAnswer((_) async {});
        when(() => mockDataService.saveVisits(any())).thenAnswer((_) async {});

        await provider.startVisit(pub.id);
        await provider.endVisit();

        expect(provider.activeVisit, isNull);
        expect(provider.visits, hasLength(1));
        expect(provider.visits.first.isActive, isFalse);
        expect(provider.hasActiveVisit, isFalse);
      });

      test('should add order to active visit', () async {
        final provider = container.read(appProvider);
        final pub = Pub.create(name: 'Test Pub', address: 'Test Address');
        final order = Order.create(hostessId: 'hostess1');

        provider.addPub(pub);
        when(() => mockDataService.saveActiveVisit(any()))
            .thenAnswer((_) async {});

        await provider.startVisit(pub.id);
        await provider.addOrder(order);

        expect(provider.activeVisit!.orders, contains(order));
      });

      test('should add tip to active visit', () async {
        final provider = container.read(appProvider);
        final pub = Pub.create(name: 'Test Pub', address: 'Test Address');

        provider.addPub(pub);
        when(() => mockDataService.saveActiveVisit(any()))
            .thenAnswer((_) async {});

        await provider.startVisit(pub.id);
        await provider.addTip(10.0);

        expect(provider.activeVisit!.tip, equals(10.0));
      });
    });

    group('Hostess Assignment', () {
      test('should add hostess to active visit', () async {
        final provider = container.read(appProvider);
        final pub = Pub.create(name: 'Test Pub', address: 'Test Address');
        final hostess = Hostess.create(name: 'Test Hostess');

        provider.addPub(pub);
        provider.addHostess(hostess);
        when(() => mockDataService.saveActiveVisit(any()))
            .thenAnswer((_) async {});

        await provider.startVisit(pub.id);
        await provider.addHostessToVisit(hostess.id);

        expect(provider.activeVisit!.activeHostessIds, contains(hostess.id));
      });

      test('should not add hostess twice to same visit', () async {
        final provider = container.read(appProvider);
        final pub = Pub.create(name: 'Test Pub', address: 'Test Address');
        final hostess = Hostess.create(name: 'Test Hostess');

        provider.addPub(pub);
        provider.addHostess(hostess);
        when(() => mockDataService.saveActiveVisit(any()))
            .thenAnswer((_) async {});

        await provider.startVisit(pub.id);
        await provider.addHostessToVisit(hostess.id);

        expect(() => provider.addHostessToVisit(hostess.id), throwsException);
      });

      test('should remove hostess from active visit', () async {
        final provider = container.read(appProvider);
        final pub = Pub.create(name: 'Test Pub', address: 'Test Address');
        final hostess = Hostess.create(name: 'Test Hostess');

        provider.addPub(pub);
        provider.addHostess(hostess);
        when(() => mockDataService.saveActiveVisit(any()))
            .thenAnswer((_) async {});

        await provider.startVisit(pub.id);
        await provider.addHostessToVisit(hostess.id);
        await provider.removeHostessFromVisit(hostess.id);

        expect(provider.activeVisit!.activeHostessIds, isEmpty);
      });
    });

    group('Personal Tips', () {
      test('should add personal tip to hostess', () async {
        final provider = container.read(appProvider);
        final hostess = Hostess.create(name: 'Test Hostess');
        final tip = PersonalTip.create(
          hostessId: hostess.id,
          amount: 20.0,
          note: 'Great service!',
        );

        provider.addHostess(hostess);
        when(() => mockDataService.addPersonalTip(any()))
            .thenAnswer((_) async {});

        await provider.addPersonalTip(tip);

        expect(provider.personalTips, contains(tip));
      });

      test('should get personal tips for specific hostess', () {
        final provider = container.read(appProvider);
        final hostess1 = Hostess.create(name: 'Hostess 1');
        final hostess2 = Hostess.create(name: 'Hostess 2');
        final tip1 = PersonalTip.create(hostessId: hostess1.id, amount: 10.0);
        final tip2 = PersonalTip.create(hostessId: hostess2.id, amount: 20.0);

        provider.addHostess(hostess1);
        provider.addHostess(hostess2);
        provider.addPersonalTip(tip1);
        provider.addPersonalTip(tip2);

        final hostess1Tips = provider.getPersonalTipsForHostess(hostess1.id);
        expect(hostess1Tips, contains(tip1));
        expect(hostess1Tips, hasLength(1));
      });

      test('should calculate total personal tips for hostess', () {
        final provider = container.read(appProvider);
        final hostess = Hostess.create(name: 'Test Hostess');
        final tip1 = PersonalTip.create(hostessId: hostess.id, amount: 10.0);
        final tip2 = PersonalTip.create(hostessId: hostess.id, amount: 20.0);

        provider.addHostess(hostess);
        provider.addPersonalTip(tip1);
        provider.addPersonalTip(tip2);

        final total = provider.getTotalPersonalTipsForHostess(hostess.id);
        expect(total, equals(30.0));
      });
    });

    group('Menu Items', () {
      test('should add menu item to pub', () async {
        final provider = container.read(appProvider);
        final pub = Pub.create(name: 'Test Pub', address: 'Test Address');
        final menuItem = MenuItem.create(
          name: 'Test Item',
          price: 10.0,
          category: ItemCategory.drink,
        );

        provider.addPub(pub);
        when(() => mockDataService.savePubs(any())).thenAnswer((_) async {});

        await provider.addMenuItem(pub.id, menuItem);

        expect(provider.getMenuItemsForPub(pub.id), contains(menuItem));
      });

      test('should update menu item in pub', () async {
        final provider = container.read(appProvider);
        final pub = Pub.create(name: 'Test Pub', address: 'Test Address');
        final menuItem = MenuItem.create(
          name: 'Test Item',
          price: 10.0,
          category: ItemCategory.drink,
        );
        final updatedMenuItem = menuItem.copyWith(price: 15.0);

        provider.addPub(pub);
        provider.addMenuItem(pub.id, menuItem);
        when(() => mockDataService.savePubs(any())).thenAnswer((_) async {});

        await provider.updateMenuItem(pub.id, updatedMenuItem);

        expect(provider.getMenuItemsForPub(pub.id).first.price, equals(15.0));
      });

      test('should delete menu item from pub', () async {
        final provider = container.read(appProvider);
        final pub = Pub.create(name: 'Test Pub', address: 'Test Address');
        final menuItem = MenuItem.create(
          name: 'Test Item',
          price: 10.0,
          category: ItemCategory.drink,
        );

        provider.addPub(pub);
        provider.addMenuItem(pub.id, menuItem);
        when(() => mockDataService.savePubs(any())).thenAnswer((_) async {});

        await provider.deleteMenuItem(pub.id, menuItem.id);

        expect(provider.getMenuItemsForPub(pub.id), isEmpty);
      });
    });

    group('Data Analysis', () {
      test('should get visits for specific pub', () {
        final provider = container.read(appProvider);
        final pub1 = Pub.create(name: 'Pub 1', address: 'Address 1');
        final pub2 = Pub.create(name: 'Pub 2', address: 'Address 2');
        final visit1 = Visit.create(pubId: pub1.id);
        final visit2 = Visit.create(pubId: pub2.id);

        provider.addPub(pub1);
        provider.addPub(pub2);
        provider.visits.add(visit1);
        provider.visits.add(visit2);

        final pub1Visits = provider.getVisitsForPub(pub1.id);
        expect(pub1Visits, contains(visit1));
        expect(pub1Visits, hasLength(1));
      });

      test('should calculate total spent at pub', () {
        final provider = container.read(appProvider);
        final pub = Pub.create(name: 'Test Pub', address: 'Test Address');
        final visit1 = Visit.create(pubId: pub.id).addTip(10.0);
        final visit2 = Visit.create(pubId: pub.id).addTip(20.0);

        provider.addPub(pub);
        provider.visits.add(visit1);
        provider.visits.add(visit2);

        final totalSpent = provider.getTotalSpentAtPub(pub.id);
        expect(totalSpent, equals(30.0));
      });
    });
  });
}
