import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/models.dart';
import '../services/data_service.dart';

/// Main app provider for state management
class AppProvider extends ChangeNotifier {
  final DataService _dataService = DataService();

  List<Pub> _pubs = [];
  List<Waitress> _waitresses = [];
  List<Visit> _visits = [];
  Visit? _activeVisit;
  Timer? _visitTimer;

  // Getters
  List<Pub> get pubs => _pubs;
  List<Waitress> get waitresses => _waitresses;
  List<Visit> get visits => _visits;
  Visit? get activeVisit => _activeVisit;
  bool get hasActiveVisit => _activeVisit != null;

  /// Initialize the app provider
  Future<void> initialize() async {
    await _dataService.initialize();
    _loadData();
    _loadActiveVisit();
    _startVisitTimer();
  }

  /// Load all data from storage
  void _loadData() {
    _pubs = _dataService.getPubs();
    _waitresses = _dataService.getWaitresses();
    _visits = _dataService.getVisits();
    debugPrint(
        'Loaded ${_pubs.length} pubs, ${_waitresses.length} waitresses, ${_visits.length} visits');
    notifyListeners();
  }

  /// Load active visit from storage
  void _loadActiveVisit() {
    _activeVisit = _dataService.getActiveVisit();
    if (_activeVisit != null && _activeVisit!.isActive) {
      _startVisitTimer();
    }
    notifyListeners();
  }

  /// Start timer for active visit updates
  void _startVisitTimer() {
    _visitTimer?.cancel();
    if (_activeVisit != null && _activeVisit!.isActive) {
      _visitTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (_activeVisit != null && _activeVisit!.isActive) {
          notifyListeners();
        } else {
          timer.cancel();
        }
      });
    }
  }

  /// Get waitresses for a specific pub
  List<Waitress> getWaitressesForPub(String pubId) {
    return _waitresses.where((w) => w.pubIds.contains(pubId)).toList();
  }

  /// Get visits for a specific pub
  List<Visit> getVisitsForPub(String pubId) {
    return _visits.where((v) => v.pubId == pubId).toList();
  }

  /// Get total spent at a pub
  double getTotalSpentAtPub(String pubId) {
    return _dataService.getTotalSpentAtPub(pubId);
  }

  /// Start a new visit at a pub
  Future<void> startVisit(String pubId, List<String> waitressIds) async {
    if (_activeVisit != null && _activeVisit!.isActive) {
      throw Exception('Cannot start a new visit while one is active');
    }

    if (waitressIds.isEmpty) {
      throw Exception('At least one waitress must be selected');
    }

    final visit = Visit.create(
      pubId: pubId,
      selectedWaitressIds: waitressIds,
    );

    _activeVisit = visit;
    await _dataService.saveActiveVisit(_activeVisit);
    _startVisitTimer();
    notifyListeners();
  }

  /// Add an order to the active visit
  Future<void> addOrder(List<OrderItem> items, String waitressId) async {
    if (_activeVisit == null || !_activeVisit!.isActive) {
      throw Exception('No active visit');
    }

    final order = Order.create(waitressId: waitressId);
    final orderWithItems =
        items.fold(order, (order, item) => order.addItem(item));

    _activeVisit = _activeVisit!.addOrder(orderWithItems);
    await _dataService.saveActiveVisit(_activeVisit);
    notifyListeners();
  }

  /// Change waitress during active visit
  Future<void> changeWaitress(String waitressId) async {
    if (_activeVisit == null || !_activeVisit!.isActive) {
      throw Exception('No active visit');
    }

    final order = Order.create(waitressId: waitressId);
    _activeVisit = _activeVisit!.addOrder(order);
    await _dataService.saveActiveVisit(_activeVisit);
    notifyListeners();
  }

  /// Add tip to active visit
  Future<void> addTip(double tipAmount) async {
    if (_activeVisit == null || !_activeVisit!.isActive) {
      throw Exception('No active visit');
    }

    _activeVisit = _activeVisit!.addTip(tipAmount);
    await _dataService.saveActiveVisit(_activeVisit);
    notifyListeners();
  }

  /// End the active visit
  Future<void> endVisit() async {
    if (_activeVisit == null || !_activeVisit!.isActive) {
      throw Exception('No active visit');
    }

    final endedVisit = _activeVisit!.end();

    // Add to visits list
    _visits.add(endedVisit);
    await _dataService.addVisit(endedVisit);

    // Update pub total spent
    final pub = _pubs.firstWhere((p) => p.id == endedVisit.pubId);
    final updatedPub = pub.copyWith(
      totalSpent: pub.totalSpent + endedVisit.totalBill,
    );
    await _dataService.updatePub(updatedPub);

    // Clear active visit
    _activeVisit = null;
    await _dataService.saveActiveVisit(null);
    _visitTimer?.cancel();

    // Reload data to reflect changes
    _loadData();
    notifyListeners();
  }

  /// Toggle favorite status of a menu item
  Future<void> toggleFavorite(String pubId, String menuItemId) async {
    final pubIndex = _pubs.indexWhere((p) => p.id == pubId);
    if (pubIndex == -1) return;

    final pub = _pubs[pubIndex];
    final menuItemIndex =
        pub.menuItems.indexWhere((item) => item.id == menuItemId);
    if (menuItemIndex == -1) return;

    final menuItem = pub.menuItems[menuItemIndex];
    final updatedMenuItem = menuItem.copyWith(isFavorite: !menuItem.isFavorite);

    final updatedMenuItems = List<MenuItem>.from(pub.menuItems);
    updatedMenuItems[menuItemIndex] = updatedMenuItem;

    final updatedPub = pub.copyWith(menuItems: updatedMenuItems);
    _pubs[pubIndex] = updatedPub;

    await _dataService.updatePub(updatedPub);
    notifyListeners();
  }

  /// Get favorite items for a pub
  List<MenuItem> getFavoriteItems(String pubId) {
    final pub = _pubs.firstWhere((p) => p.id == pubId);
    return pub.menuItems.where((item) => item.isFavorite).toList();
  }

  /// Get menu items by category for a pub
  List<MenuItem> getMenuItemsByCategory(String pubId, ItemCategory category) {
    final pub = _pubs.firstWhere((p) => p.id == pubId);
    return pub.menuItems.where((item) => item.category == category).toList();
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
    _pubs.removeWhere((p) => p.id == pubId);
    await _dataService.savePubs(_pubs);
    notifyListeners();
  }

  /// Add a new waitress
  Future<void> addWaitress(Waitress waitress) async {
    _waitresses.add(waitress);
    await _dataService.saveWaitresses(_waitresses);
    notifyListeners();
  }

  /// Update an existing waitress
  Future<void> updateWaitress(Waitress waitress) async {
    final index = _waitresses.indexWhere((w) => w.id == waitress.id);
    if (index != -1) {
      _waitresses[index] = waitress;
      await _dataService.saveWaitresses(_waitresses);
      notifyListeners();
    }
  }

  /// Remove a waitress from a pub
  Future<void> removeWaitressFromPub(String waitressId, String pubId) async {
    final waitressIndex = _waitresses.indexWhere((w) => w.id == waitressId);
    if (waitressIndex != -1) {
      final waitress = _waitresses[waitressIndex];
      final updatedPubIds = waitress.pubIds.where((id) => id != pubId).toList();
      final updatedWaitress = waitress.copyWith(pubIds: updatedPubIds);

      _waitresses[waitressIndex] = updatedWaitress;
      await _dataService.saveWaitresses(_waitresses);
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _visitTimer?.cancel();
    super.dispose();
  }
}
