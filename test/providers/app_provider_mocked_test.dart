import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mocktail/mocktail.dart';
import 'package:lombaro/providers/app_provider.dart';
import 'package:lombaro/models/models.dart';
import 'package:lombaro/services/data_service.dart';

class MockDataService extends Mock implements DataService {}

void main() {
  group('AppProvider Mocked Tests', () {
    late MockDataService mockDataService;
    late ProviderContainer container;
    late AppProvider provider;

    setUp(() {
      mockDataService = MockDataService();

      // Mock all DataService methods
      when(() => mockDataService.initialize()).thenAnswer((_) async {});
      when(() => mockDataService.loadData()).thenAnswer((_) async {});
      when(() => mockDataService.savePubs(any())).thenAnswer((_) async {});
      when(() => mockDataService.saveHostesses(any())).thenAnswer((_) async {});
      when(() => mockDataService.saveVisits(any())).thenAnswer((_) async {});
      when(() => mockDataService.saveActiveVisit(any()))
          .thenAnswer((_) async {});
      when(() => mockDataService.addPersonalTip(any()))
          .thenAnswer((_) async {});
      when(() => mockDataService.clearAllData()).thenAnswer((_) async {});

      // Mock getters
      when(() => mockDataService.pubs).thenReturn([]);
      when(() => mockDataService.hostesses).thenReturn([]);
      when(() => mockDataService.visits).thenReturn([]);
      when(() => mockDataService.activeVisit).thenReturn(null);
      when(() => mockDataService.personalTips).thenReturn([]);

      container = ProviderContainer();
      provider = container.read(appProvider);
    });

    tearDown(() {
      container.dispose();
    });

    group('Initial State', () {
      test('should start with empty data', () {
        expect(provider.pubs, isEmpty);
        expect(provider.hostesses, isEmpty);
        expect(provider.visits, isEmpty);
        expect(provider.activeVisit, isNull);
        expect(provider.personalTips, isEmpty);
        expect(provider.hasActiveVisit, isFalse);
      });
    });

    group('Pub Management', () {
      test('should add a new pub', () async {
        final newPub = Pub.create(name: 'New Pub', address: 'New Address');

        await provider.addPub(newPub);

        expect(provider.pubs, contains(newPub));
        expect(provider.pubs.length, equals(1));
        verify(() => mockDataService.savePubs(any())).called(1);
      });

      test('should update an existing pub', () async {
        final originalPub =
            Pub.create(name: 'Original Pub', address: 'Original Address');
        final updatedPub = originalPub.copyWith(name: 'Updated Pub');

        await provider.addPub(originalPub);
        await provider.updatePub(updatedPub);

        expect(provider.pubs.first.name, equals('Updated Pub'));
        verify(() => mockDataService.savePubs(any())).called(2);
      });

      test('should delete a pub', () async {
        final pub = Pub.create(name: 'Test Pub', address: 'Test Address');

        await provider.addPub(pub);
        await provider.deletePub(pub.id);

        expect(provider.pubs, isEmpty);
        verify(() => mockDataService.savePubs(any())).called(2);
      });

      test('should get hostesses for a pub', () async {
        final pub = Pub.create(name: 'Test Pub', address: 'Test Address');
        final hostess = Hostess.create(
          name: 'Test Hostess',
          pubIds: [pub.id],
        );

        await provider.addPub(pub);
        await provider.addHostess(hostess);

        final pubHostesses = provider.getHostessesForPub(pub.id);
        expect(pubHostesses, contains(hostess));
      });
    });

    group('Hostess Management', () {
      test('should add a new hostess', () async {
        final newHostess = Hostess.create(name: 'New Hostess');

        await provider.addHostess(newHostess);

        expect(provider.hostesses, contains(newHostess));
        expect(provider.hostesses.length, equals(1));
        verify(() => mockDataService.saveHostesses(any())).called(1);
      });

      test('should update an existing hostess', () async {
        final originalHostess = Hostess.create(name: 'Original Hostess');
        final updatedHostess =
            originalHostess.copyWith(name: 'Updated Hostess');

        await provider.addHostess(originalHostess);
        await provider.updateHostess(updatedHostess);

        expect(provider.hostesses.first.name, equals('Updated Hostess'));
        verify(() => mockDataService.saveHostesses(any())).called(2);
      });

      test('should remove hostess from pub', () async {
        final pub = Pub.create(name: 'Test Pub', address: 'Test Address');
        final hostess = Hostess.create(
          name: 'Test Hostess',
          pubIds: [pub.id],
        );

        await provider.addPub(pub);
        await provider.addHostess(hostess);
        await provider.removeHostessFromPub(hostess.id, pub.id);

        expect(provider.hostesses.first.pubIds, isEmpty);
        verify(() => mockDataService.saveHostesses(any())).called(2);
      });
    });

    group('Visit Management', () {
      test('should start a new visit', () async {
        final pub = Pub.create(name: 'Test Pub', address: 'Test Address');

        await provider.addPub(pub);
        await provider.startVisit(pub.id);

        expect(provider.activeVisit, isNotNull);
        expect(provider.activeVisit!.pubId, equals(pub.id));
        expect(provider.activeVisit!.isActive, isTrue);
        expect(provider.hasActiveVisit, isTrue);
        verify(() => mockDataService.saveActiveVisit(any())).called(1);
      });

      test('should not start visit when one is already active', () async {
        final pub = Pub.create(name: 'Test Pub', address: 'Test Address');

        await provider.addPub(pub);
        await provider.startVisit(pub.id);

        expect(() => provider.startVisit(pub.id), throwsException);
      });

      test('should end an active visit', () async {
        final pub = Pub.create(name: 'Test Pub', address: 'Test Address');

        await provider.addPub(pub);
        await provider.startVisit(pub.id);
        await provider.endVisit();

        expect(provider.activeVisit, isNull);
        expect(provider.visits, hasLength(1));
        expect(provider.visits.first.isActive, isFalse);
        expect(provider.hasActiveVisit, isFalse);
        verify(() => mockDataService.saveVisits(any())).called(1);
        verify(() => mockDataService.saveActiveVisit(null)).called(1);
      });

      test('should add order to active visit', () async {
        final pub = Pub.create(name: 'Test Pub', address: 'Test Address');
        final order = Order.create(hostessId: 'hostess1');

        await provider.addPub(pub);
        await provider.startVisit(pub.id);
        await provider.addOrder(order);

        expect(provider.activeVisit!.orders, contains(order));
        verify(() => mockDataService.saveActiveVisit(any())).called(2);
      });

      test('should add tip to active visit', () async {
        final pub = Pub.create(name: 'Test Pub', address: 'Test Address');

        await provider.addPub(pub);
        await provider.startVisit(pub.id);
        await provider.addTip(10.0);

        expect(provider.activeVisit!.tip, equals(10.0));
        verify(() => mockDataService.saveActiveVisit(any())).called(2);
      });
    });

    group('Hostess Assignment', () {
      test('should add hostess to active visit', () async {
        final pub = Pub.create(name: 'Test Pub', address: 'Test Address');
        final hostess = Hostess.create(name: 'Test Hostess');

        await provider.addPub(pub);
        await provider.addHostess(hostess);
        await provider.startVisit(pub.id);
        await provider.addHostessToVisit(hostess.id);

        expect(provider.activeVisit!.activeHostessIds, contains(hostess.id));
        verify(() => mockDataService.saveActiveVisit(any())).called(2);
      });

      test('should not add hostess twice to same visit', () async {
        final pub = Pub.create(name: 'Test Pub', address: 'Test Address');
        final hostess = Hostess.create(name: 'Test Hostess');

        await provider.addPub(pub);
        await provider.addHostess(hostess);
        await provider.startVisit(pub.id);
        await provider.addHostessToVisit(hostess.id);

        expect(() => provider.addHostessToVisit(hostess.id), throwsException);
      });

      test('should remove hostess from active visit', () async {
        final pub = Pub.create(name: 'Test Pub', address: 'Test Address');
        final hostess = Hostess.create(name: 'Test Hostess');

        await provider.addPub(pub);
        await provider.addHostess(hostess);
        await provider.startVisit(pub.id);
        await provider.addHostessToVisit(hostess.id);
        await provider.removeHostessFromVisit(hostess.id);

        expect(provider.activeVisit!.activeHostessIds, isEmpty);
        verify(() => mockDataService.saveActiveVisit(any())).called(3);
      });
    });

    group('Personal Tips', () {
      test('should add personal tip to hostess', () async {
        final hostess = Hostess.create(name: 'Test Hostess');
        final tip = PersonalTip.create(
          hostessId: hostess.id,
          amount: 20.0,
          note: 'Great service!',
        );

        await provider.addHostess(hostess);
        await provider.addPersonalTip(tip);

        expect(provider.personalTips, contains(tip));
        verify(() => mockDataService.addPersonalTip(tip)).called(1);
      });

      test('should get personal tips for specific hostess', () async {
        final hostess1 = Hostess.create(name: 'Hostess 1');
        final hostess2 = Hostess.create(name: 'Hostess 2');
        final tip1 = PersonalTip.create(hostessId: hostess1.id, amount: 10.0);
        final tip2 = PersonalTip.create(hostessId: hostess2.id, amount: 20.0);

        await provider.addHostess(hostess1);
        await provider.addHostess(hostess2);
        await provider.addPersonalTip(tip1);
        await provider.addPersonalTip(tip2);

        final hostess1Tips = provider.getPersonalTipsForHostess(hostess1.id);
        expect(hostess1Tips, contains(tip1));
        expect(hostess1Tips, hasLength(1));
      });

      test('should calculate total personal tips for hostess', () async {
        final hostess = Hostess.create(name: 'Test Hostess');
        final tip1 = PersonalTip.create(hostessId: hostess.id, amount: 10.0);
        final tip2 = PersonalTip.create(hostessId: hostess.id, amount: 20.0);

        await provider.addHostess(hostess);
        await provider.addPersonalTip(tip1);
        await provider.addPersonalTip(tip2);

        final total = provider.getTotalPersonalTipsForHostess(hostess.id);
        expect(total, equals(30.0));
      });
    });

    group('Menu Items', () {
      test('should add menu item to pub', () async {
        final pub = Pub.create(name: 'Test Pub', address: 'Test Address');
        final menuItem = MenuItem.create(
          name: 'Test Item',
          price: 10.0,
          category: ItemCategory.drink,
        );

        await provider.addPub(pub);
        await provider.addMenuItem(pub.id, menuItem);

        expect(provider.getMenuItemsForPub(pub.id), contains(menuItem));
        verify(() => mockDataService.savePubs(any())).called(2);
      });

      test('should update menu item in pub', () async {
        final pub = Pub.create(name: 'Test Pub', address: 'Test Address');
        final menuItem = MenuItem.create(
          name: 'Test Item',
          price: 10.0,
          category: ItemCategory.drink,
        );
        final updatedMenuItem = menuItem.copyWith(price: 15.0);

        await provider.addPub(pub);
        await provider.addMenuItem(pub.id, menuItem);
        await provider.updateMenuItem(pub.id, updatedMenuItem);

        expect(provider.getMenuItemsForPub(pub.id).first.price, equals(15.0));
        verify(() => mockDataService.savePubs(any())).called(3);
      });

      test('should delete menu item from pub', () async {
        final pub = Pub.create(name: 'Test Pub', address: 'Test Address');
        final menuItem = MenuItem.create(
          name: 'Test Item',
          price: 10.0,
          category: ItemCategory.drink,
        );

        await provider.addPub(pub);
        await provider.addMenuItem(pub.id, menuItem);
        await provider.deleteMenuItem(pub.id, menuItem.id);

        expect(provider.getMenuItemsForPub(pub.id), isEmpty);
        verify(() => mockDataService.savePubs(any())).called(3);
      });
    });

    group('Data Analysis', () {
      test('should get visits for specific pub', () async {
        final provider = container.read(appProvider);
        final pub1 = Pub.create(name: 'Pub 1', address: 'Address 1');
        final pub2 = Pub.create(name: 'Pub 2', address: 'Address 2');

        await provider.addPub(pub1);
        await provider.addPub(pub2);
        await provider.startVisit(pub1.id);
        await provider.endVisit();
        await provider.startVisit(pub2.id);
        await provider.endVisit();

        final pub1Visits = provider.getVisitsForPub(pub1.id);
        expect(pub1Visits, hasLength(1));
        expect(pub1Visits.first.pubId, equals(pub1.id));
      });

      test('should calculate total spent at pub', () async {
        final provider = container.read(appProvider);
        final pub = Pub.create(name: 'Test Pub', address: 'Test Address');

        await provider.addPub(pub);
        await provider.startVisit(pub.id);
        await provider.addTip(10.0);
        await provider.endVisit();
        await provider.startVisit(pub.id);
        await provider.addTip(20.0);
        await provider.endVisit();

        final totalSpent = provider.getTotalSpentAtPub(pub.id);
        expect(totalSpent, equals(30.0));
      });
    });
  });
}
