import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lombaro/providers/app_provider.dart';
import 'package:lombaro/models/models.dart';

void main() {
  group('AppProvider Basic Tests', () {
    late ProviderContainer container;

    setUp(() {
      container = ProviderContainer();
    });

    tearDown(() {
      container.dispose();
    });

    group('Initial State', () {
      test('should start with empty data', () {
        final provider = container.read(appProvider);

        expect(provider.pubs, isEmpty);
        expect(provider.hostesses, isEmpty);
        expect(provider.visits, isEmpty);
        expect(provider.activeVisit, isNull);
        expect(provider.personalTips, isEmpty);
        expect(provider.hasActiveVisit, isFalse);
      });
    });

    group('Data Management', () {
      test('should manage pubs correctly', () {
        final provider = container.read(appProvider);
        final pub = Pub.create(name: 'Test Pub', address: 'Test Address');

        // Test adding pub
        provider.addPub(pub);
        expect(provider.pubs, contains(pub));
        expect(provider.pubs.length, equals(1));

        // Test updating pub
        final updatedPub = pub.copyWith(name: 'Updated Pub');
        provider.updatePub(updatedPub);
        expect(provider.pubs.first.name, equals('Updated Pub'));

        // Test deleting pub
        provider.deletePub(pub.id);
        expect(provider.pubs, isEmpty);
      });

      test('should manage hostesses correctly', () {
        final provider = container.read(appProvider);
        final hostess = Hostess.create(name: 'Test Hostess');

        // Test adding hostess
        provider.addHostess(hostess);
        expect(provider.hostesses, contains(hostess));
        expect(provider.hostesses.length, equals(1));

        // Test updating hostess
        final updatedHostess = hostess.copyWith(name: 'Updated Hostess');
        provider.updateHostess(updatedHostess);
        expect(provider.hostesses.first.name, equals('Updated Hostess'));
      });

      test('should get hostesses for pub', () {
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

      test('should remove hostess from pub', () {
        final provider = container.read(appProvider);
        final pub = Pub.create(name: 'Test Pub', address: 'Test Address');
        final hostess = Hostess.create(
          name: 'Test Hostess',
          pubIds: [pub.id],
        );

        provider.addPub(pub);
        provider.addHostess(hostess);
        provider.removeHostessFromPub(hostess.id, pub.id);

        expect(provider.hostesses.first.pubIds, isEmpty);
      });
    });

    group('Visit Management', () {
      test('should manage visits correctly', () {
        final provider = container.read(appProvider);
        final pub = Pub.create(name: 'Test Pub', address: 'Test Address');

        provider.addPub(pub);

        // Test starting visit
        provider.startVisit(pub.id);
        expect(provider.activeVisit, isNotNull);
        expect(provider.activeVisit!.pubId, equals(pub.id));
        expect(provider.activeVisit!.isActive, isTrue);
        expect(provider.hasActiveVisit, isTrue);

        // Test adding order
        final order = Order.create(hostessId: 'hostess1');
        provider.addOrder(order);
        expect(provider.activeVisit!.orders, contains(order));

        // Test adding tip
        provider.addTip(10.0);
        expect(provider.activeVisit!.tip, equals(10.0));

        // Test ending visit
        provider.endVisit();
        expect(provider.activeVisit, isNull);
        expect(provider.visits, hasLength(1));
        expect(provider.visits.first.isActive, isFalse);
        expect(provider.hasActiveVisit, isFalse);
      });

      test('should not start visit when one is already active', () {
        final provider = container.read(appProvider);
        final pub = Pub.create(name: 'Test Pub', address: 'Test Address');

        provider.addPub(pub);
        provider.startVisit(pub.id);

        expect(() => provider.startVisit(pub.id), throwsException);
      });
    });

    group('Hostess Assignment', () {
      test('should manage hostess assignments correctly', () {
        final provider = container.read(appProvider);
        final pub = Pub.create(name: 'Test Pub', address: 'Test Address');
        final hostess = Hostess.create(name: 'Test Hostess');

        provider.addPub(pub);
        provider.addHostess(hostess);
        provider.startVisit(pub.id);

        // Test adding hostess to visit
        provider.addHostessToVisit(hostess.id);
        expect(provider.activeVisit!.activeHostessIds, contains(hostess.id));

        // Test removing hostess from visit
        provider.removeHostessFromVisit(hostess.id);
        expect(provider.activeVisit!.activeHostessIds, isEmpty);
      });

      test('should not add hostess twice to same visit', () {
        final provider = container.read(appProvider);
        final pub = Pub.create(name: 'Test Pub', address: 'Test Address');
        final hostess = Hostess.create(name: 'Test Hostess');

        provider.addPub(pub);
        provider.addHostess(hostess);
        provider.startVisit(pub.id);
        provider.addHostessToVisit(hostess.id);

        expect(() => provider.addHostessToVisit(hostess.id), throwsException);
      });
    });

    group('Personal Tips', () {
      test('should manage personal tips correctly', () {
        final provider = container.read(appProvider);
        final hostess = Hostess.create(name: 'Test Hostess');
        final tip = PersonalTip.create(
          hostessId: hostess.id,
          amount: 20.0,
          note: 'Great service!',
        );

        provider.addHostess(hostess);

        // Test adding personal tip
        provider.addPersonalTip(tip);
        expect(provider.personalTips, contains(tip));

        // Test getting tips for specific hostess
        final hostessTips = provider.getPersonalTipsForHostess(hostess.id);
        expect(hostessTips, contains(tip));
        expect(hostessTips.length, equals(1));

        // Test calculating total tips
        final total = provider.getTotalPersonalTipsForHostess(hostess.id);
        expect(total, equals(20.0));
      });

      test('should calculate total tips correctly', () {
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
      test('should manage menu items correctly', () {
        final provider = container.read(appProvider);
        final pub = Pub.create(name: 'Test Pub', address: 'Test Address');
        final menuItem = MenuItem.create(
          name: 'Test Item',
          price: 10.0,
          category: ItemCategory.drink,
        );

        provider.addPub(pub);

        // Test adding menu item
        provider.addMenuItem(pub.id, menuItem);
        expect(provider.getMenuItemsForPub(pub.id), contains(menuItem));

        // Test updating menu item
        final updatedMenuItem = menuItem.copyWith(price: 15.0);
        provider.updateMenuItem(pub.id, updatedMenuItem);
        expect(provider.getMenuItemsForPub(pub.id).first.price, equals(15.0));

        // Test deleting menu item
        provider.deleteMenuItem(pub.id, menuItem.id);
        expect(provider.getMenuItemsForPub(pub.id), isEmpty);
      });
    });

    group('Data Analysis', () {
      test('should get visits for specific pub', () {
        final provider = container.read(appProvider);
        final pub1 = Pub.create(name: 'Pub 1', address: 'Address 1');
        final pub2 = Pub.create(name: 'Pub 2', address: 'Address 2');

        provider.addPub(pub1);
        provider.addPub(pub2);
        provider.startVisit(pub1.id);
        provider.endVisit();
        provider.startVisit(pub2.id);
        provider.endVisit();

        final pub1Visits = provider.getVisitsForPub(pub1.id);
        expect(pub1Visits, hasLength(1));
        expect(pub1Visits.first.pubId, equals(pub1.id));
      });

      test('should calculate total spent at pub', () {
        final provider = container.read(appProvider);
        final pub = Pub.create(name: 'Test Pub', address: 'Test Address');

        provider.addPub(pub);
        provider.startVisit(pub.id);
        provider.addTip(10.0);
        provider.endVisit();
        provider.startVisit(pub.id);
        provider.addTip(20.0);
        provider.endVisit();

        final totalSpent = provider.getTotalSpentAtPub(pub.id);
        expect(totalSpent, equals(30.0));
      });
    });

    group('Business Logic', () {
      test('should enforce single active visit rule', () {
        final provider = container.read(appProvider);
        final pub1 = Pub.create(name: 'Pub 1', address: 'Address 1');
        final pub2 = Pub.create(name: 'Pub 2', address: 'Address 2');

        provider.addPub(pub1);
        provider.addPub(pub2);

        // Start first visit
        provider.startVisit(pub1.id);
        expect(provider.hasActiveVisit, isTrue);
        expect(provider.activeVisit!.pubId, equals(pub1.id));

        // Try to start second visit
        expect(() => provider.startVisit(pub2.id), throwsException);

        // End first visit
        provider.endVisit();
        expect(provider.hasActiveVisit, isFalse);

        // Now can start second visit
        provider.startVisit(pub2.id);
        expect(provider.hasActiveVisit, isTrue);
        expect(provider.activeVisit!.pubId, equals(pub2.id));
      });

      test('should enforce hostess assignment rules', () {
        final provider = container.read(appProvider);
        final pub = Pub.create(name: 'Test Pub', address: 'Test Address');
        final hostess = Hostess.create(name: 'Test Hostess');

        provider.addPub(pub);
        provider.addHostess(hostess);
        provider.startVisit(pub.id);

        // Add hostess to visit
        provider.addHostessToVisit(hostess.id);
        expect(provider.activeVisit!.activeHostessIds, contains(hostess.id));

        // Try to add same hostess again
        expect(() => provider.addHostessToVisit(hostess.id), throwsException);

        // Remove hostess
        provider.removeHostessFromVisit(hostess.id);
        expect(provider.activeVisit!.activeHostessIds, isEmpty);

        // Try to remove hostess that's not assigned
        expect(
            () => provider.removeHostessFromVisit(hostess.id), throwsException);
      });

      test('should handle multiple hostesses in same visit', () {
        final provider = container.read(appProvider);
        final pub = Pub.create(name: 'Test Pub', address: 'Test Address');
        final hostess1 = Hostess.create(name: 'Hostess 1');
        final hostess2 = Hostess.create(name: 'Hostess 2');

        provider.addPub(pub);
        provider.addHostess(hostess1);
        provider.addHostess(hostess2);
        provider.startVisit(pub.id);

        // Add both hostesses
        provider.addHostessToVisit(hostess1.id);
        provider.addHostessToVisit(hostess2.id);

        expect(provider.activeVisit!.activeHostessIds,
            containsAll([hostess1.id, hostess2.id]));

        // End visit
        provider.endVisit();

        // Verify both hostesses have visit history
        final hostess1Visits =
            provider.visits.where((v) => v.allHostessIds.contains(hostess1.id));
        final hostess2Visits =
            provider.visits.where((v) => v.allHostessIds.contains(hostess2.id));

        expect(hostess1Visits, hasLength(1));
        expect(hostess2Visits, hasLength(1));
      });
    });
  });
}
