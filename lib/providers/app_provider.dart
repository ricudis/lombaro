import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/models.dart';
import '../services/data_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Main app state provider using ChangeNotifier
class AppProvider extends ChangeNotifier {
  final DataService _dataService;

  // Constructor now accepts DataService as dependency
  AppProvider(this._dataService);

  // Factory constructor for production use
  factory AppProvider.create() {
    return AppProvider(DataService());
  }

  List<Pub> _pubs = [];
  List<Hostess> _hostesses = [];
  List<Visit> _visits = [];
  Visit? _activeVisit;
  List<PersonalTip> _personalTips = [];
  Timer? _visitTimer;
  bool _hasInitialNavigationToActiveVisit = false;

  // Getters
  List<Pub> get pubs => _pubs;
  List<Hostess> get hostesses => _hostesses;
  List<Visit> get visits => _visits;
  Visit? get activeVisit => _activeVisit;
  List<PersonalTip> get personalTips => _personalTips;
  bool get hasInitialNavigationToActiveVisit =>
      _hasInitialNavigationToActiveVisit;

  /// Initialize the app by loading data
  Future<void> initialize() async {
    await _dataService.initialize();
    await _dataService.loadData();
    _pubs = _dataService.pubs;
    _hostesses = _dataService.hostesses;
    _visits = _dataService.visits;
    _activeVisit = _dataService.activeVisit;
    _personalTips = _dataService.personalTips;

    if (_activeVisit != null && _activeVisit!.isActive) {
      _startVisitTimer();
    }

    notifyListeners();
  }

  /// Get hostesses assigned to a specific pub
  List<Hostess> getHostessesForPub(String pubId) {
    return _hostesses
        .where((hostess) => hostess.pubIds.contains(pubId))
        .toList();
  }

  /// Add a new pub
  Future<void> addPub(Pub pub) async {
    _pubs.add(pub);
    await _dataService.savePubs(_pubs);
    notifyListeners();
  }

  /// Update an existing pub
  Future<void> updatePub(Pub pub) async {
    final index = _pubs.indexWhere((p) => p.id == pub.id);
    if (index != -1) {
      _pubs[index] = pub;
      await _dataService.savePubs(_pubs);
      notifyListeners();
    }
  }

  /// Delete a pub
  Future<void> deletePub(String pubId) async {
    _pubs.removeWhere((pub) => pub.id == pubId);
    await _dataService.savePubs(_pubs);
    notifyListeners();
  }

  /// Start a new visit at a pub
  Future<void> startVisit(String pubId) async {
    if (_activeVisit != null && _activeVisit!.isActive) {
      throw Exception('Cannot start a new visit while one is active');
    }

    final visit = Visit.create(pubId: pubId);
    _activeVisit = visit;
    await _dataService.saveActiveVisit(_activeVisit);
    _startVisitTimer();
    notifyListeners();
  }

  /// Add an order to the active visit
  Future<void> addOrder(Order order) async {
    if (_activeVisit == null || !_activeVisit!.isActive) {
      throw Exception('No active visit to add order to');
    }

    _activeVisit = _activeVisit!.addOrder(order);
    await _dataService.saveActiveVisit(_activeVisit);
    notifyListeners();
  }

  /// End the active visit
  Future<void> endVisit() async {
    if (_activeVisit == null || !_activeVisit!.isActive) {
      throw Exception('No active visit to end');
    }

    final endedVisit = _activeVisit!.end();
    _visits.add(endedVisit);
    _activeVisit = null;
    _visitTimer?.cancel();

    await _dataService.saveVisits(_visits);
    await _dataService.saveActiveVisit(null);
    notifyListeners();
  }

  /// Add a tip to the active visit
  Future<void> addTip(double tipAmount) async {
    if (_activeVisit == null || !_activeVisit!.isActive) {
      throw Exception('No active visit to add tip to');
    }

    _activeVisit = _activeVisit!.addTip(tipAmount);
    await _dataService.saveActiveVisit(_activeVisit);
    notifyListeners();
  }

  /// Remove a hostess from a pub
  Future<void> removeHostessFromPub(String hostessId, String pubId) async {
    final hostessIndex = _hostesses.indexWhere((h) => h.id == hostessId);
    if (hostessIndex != -1) {
      final hostess = _hostesses[hostessIndex];
      final updatedPubIds = hostess.pubIds.where((id) => id != pubId).toList();
      final updatedHostess = hostess.copyWith(pubIds: updatedPubIds);

      _hostesses[hostessIndex] = updatedHostess;
      await _dataService.saveHostesses(_hostesses);
      notifyListeners();
    }
  }

  /// Get visits for a specific pub (sorted by start time, most recent first)
  List<Visit> getVisitsForPub(String pubId) {
    final pubVisits = _visits.where((v) => v.pubId == pubId).toList();
    pubVisits.sort((a, b) => b.startTime.compareTo(a.startTime));
    return pubVisits;
  }

  /// Get total spent at a pub
  double getTotalSpentAtPub(String pubId) {
    final visits = getVisitsForPub(pubId);
    final pub = _pubs.firstWhere((p) => p.id == pubId);
    return visits.fold(
        0.0, (sum, visit) => sum + visit.calculateTotalBill(pub));
  }

  /// Get menu items by category for a pub
  List<MenuItem> getMenuItemsByCategory(String pubId, ItemCategory category) {
    final pub = _pubs.firstWhere((p) => p.id == pubId);
    return pub.menuItems.where((item) => item.category == category).toList();
  }

  /// Check if there's an active visit
  bool get hasActiveVisit => _activeVisit != null && _activeVisit!.isActive;

  /// Add a hostess to the active visit
  Future<void> addHostessToVisit(String hostessId) async {
    if (_activeVisit == null || !_activeVisit!.isActive) {
      throw Exception('No active visit to add hostess to');
    }

    // Check if hostess is already active
    if (_activeVisit!.activeHostessIds.contains(hostessId)) {
      throw Exception('Hostess is already active in this visit');
    }

    _activeVisit = _activeVisit!.addHostess(hostessId);
    await _dataService.saveActiveVisit(_activeVisit);
    notifyListeners();
  }

  /// Remove a hostess from the active visit
  Future<void> removeHostessFromVisit(String hostessId) async {
    if (_activeVisit == null || !_activeVisit!.isActive) {
      throw Exception('No active visit to remove hostess from');
    }

    // Check if hostess is active
    if (!_activeVisit!.activeHostessIds.contains(hostessId)) {
      throw Exception('Hostess is not active in this visit');
    }

    _activeVisit = _activeVisit!.removeHostess(hostessId);
    await _dataService.saveActiveVisit(_activeVisit);
    notifyListeners();
  }

  /// Get menu items for a pub
  List<MenuItem> getMenuItemsForPub(String pubId) {
    final pub = _pubs.firstWhere((p) => p.id == pubId);
    return pub.menuItems;
  }

  /// Add a menu item to a pub
  Future<void> addMenuItem(String pubId, MenuItem menuItem) async {
    final pubIndex = _pubs.indexWhere((p) => p.id == pubId);
    if (pubIndex != -1) {
      final pub = _pubs[pubIndex];
      final updatedPub = pub.copyWith(
        menuItems: [...pub.menuItems, menuItem],
      );
      _pubs[pubIndex] = updatedPub;
      await _dataService.savePubs(_pubs);
      notifyListeners();
    }
  }

  /// Update a menu item in a pub
  Future<void> updateMenuItem(String pubId, MenuItem menuItem) async {
    final pubIndex = _pubs.indexWhere((p) => p.id == pubId);
    if (pubIndex != -1) {
      final pub = _pubs[pubIndex];
      final menuItemIndex =
          pub.menuItems.indexWhere((item) => item.id == menuItem.id);
      if (menuItemIndex != -1) {
        final updatedMenuItems = List<MenuItem>.from(pub.menuItems);
        updatedMenuItems[menuItemIndex] = menuItem;
        final updatedPub = pub.copyWith(menuItems: updatedMenuItems);
        _pubs[pubIndex] = updatedPub;
        await _dataService.savePubs(_pubs);
        notifyListeners();
      }
    }
  }

  /// Delete a menu item from a pub
  Future<void> deleteMenuItem(String pubId, String menuItemId) async {
    final pubIndex = _pubs.indexWhere((p) => p.id == pubId);
    if (pubIndex != -1) {
      final pub = _pubs[pubIndex];
      final updatedMenuItems =
          pub.menuItems.where((item) => item.id != menuItemId).toList();
      final updatedPub = pub.copyWith(menuItems: updatedMenuItems);
      _pubs[pubIndex] = updatedPub;
      await _dataService.savePubs(_pubs);
      notifyListeners();
    }
  }

  /// Add a new hostess
  Future<void> addHostess(Hostess hostess) async {
    _hostesses.add(hostess);

    // Update pubs to reflect new hostess assignments
    for (final pubId in hostess.pubIds) {
      final pubIndex = _pubs.indexWhere((p) => p.id == pubId);
      if (pubIndex != -1) {
        final pub = _pubs[pubIndex];
        final updatedHostessIds = [...pub.hostessIds, hostess.id];
        _pubs[pubIndex] = pub.copyWith(hostessIds: updatedHostessIds);
      }
    }

    await _dataService.saveHostesses(_hostesses);
    if (hostess.pubIds.isNotEmpty) {
      await _dataService.savePubs(_pubs);
    }
    notifyListeners();
  }

  /// Reset all data and reload sample data
  Future<void> resetToDefaultData() async {
    await _dataService.clearAllData();
    await _dataService.initialize();
    await _dataService.loadData();

    _pubs = _dataService.pubs;
    _hostesses = _dataService.hostesses;
    _visits = _dataService.visits;
    _activeVisit = _dataService.activeVisit;

    notifyListeners();
  }

  /// Update an existing hostess
  Future<void> updateHostess(Hostess hostess) async {
    final index = _hostesses.indexWhere((h) => h.id == hostess.id);
    if (index != -1) {
      final oldHostess = _hostesses[index];
      _hostesses[index] = hostess;

      // Update pubs to reflect hostess assignments
      await _updatePubHostessAssignments(oldHostess, hostess);

      await _dataService.saveHostesses(_hostesses);
      notifyListeners();
    }
  }

  /// Update pub hostess assignments when a hostess is updated
  Future<void> _updatePubHostessAssignments(
      Hostess oldHostess, Hostess newHostess) async {
    // Remove hostess from pubs that are no longer assigned
    final removedPubIds =
        oldHostess.pubIds.where((pubId) => !newHostess.pubIds.contains(pubId));
    for (final pubId in removedPubIds) {
      final pubIndex = _pubs.indexWhere((p) => p.id == pubId);
      if (pubIndex != -1) {
        final pub = _pubs[pubIndex];
        final updatedHostessIds =
            pub.hostessIds.where((id) => id != newHostess.id).toList();
        _pubs[pubIndex] = pub.copyWith(hostessIds: updatedHostessIds);
      }
    }

    // Add hostess to newly assigned pubs
    final addedPubIds =
        newHostess.pubIds.where((pubId) => !oldHostess.pubIds.contains(pubId));
    for (final pubId in addedPubIds) {
      final pubIndex = _pubs.indexWhere((p) => p.id == pubId);
      if (pubIndex != -1) {
        final pub = _pubs[pubIndex];
        final updatedHostessIds = [...pub.hostessIds, newHostess.id];
        _pubs[pubIndex] = pub.copyWith(hostessIds: updatedHostessIds);
      }
    }

    // Save updated pubs
    if (removedPubIds.isNotEmpty || addedPubIds.isNotEmpty) {
      await _dataService.savePubs(_pubs);
    }
  }

  /// Add a personal tip to a hostess
  Future<void> addPersonalTip(PersonalTip tip) async {
    _personalTips.add(tip);
    await _dataService.addPersonalTip(tip);
    notifyListeners();
  }

  /// Get personal tips for a specific hostess
  List<PersonalTip> getPersonalTipsForHostess(String hostessId) {
    return _personalTips.where((tip) => tip.hostessId == hostessId).toList();
  }

  /// Get total personal tips for a specific hostess
  double getTotalPersonalTipsForHostess(String hostessId) {
    final tips = getPersonalTipsForHostess(hostessId);
    return tips.fold(0.0, (sum, tip) => sum + tip.amount);
  }

  /// Mark that initial navigation to active visit has been done
  void markInitialNavigationToActiveVisitDone() {
    _hasInitialNavigationToActiveVisit = true;
    notifyListeners();
  }

  /// Start the visit timer to update duration
  void _startVisitTimer() {
    _visitTimer?.cancel();
    _visitTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_activeVisit != null && _activeVisit!.isActive) {
        notifyListeners();
      } else {
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _visitTimer?.cancel();
    super.dispose();
  }
}

final appProvider = ChangeNotifierProvider<AppProvider>((ref) {
  return AppProvider.create();
});
