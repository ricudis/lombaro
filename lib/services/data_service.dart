import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';

/// Service for handling data persistence using SharedPreferences
class DataService {
  static const String _pubsKey = 'pubs';
  static const String _hostessesKey = 'hostesses';
  static const String _visitsKey = 'visits';
  static const String _activeVisitKey = 'active_visit';
  static const String _personalTipsKey = 'personal_tips';

  late SharedPreferences _prefs;

  // Cached data
  List<Pub> _pubs = [];
  List<Hostess> _hostesses = [];
  List<Visit> _visits = [];
  Visit? _activeVisit;
  List<PersonalTip> _personalTips = [];

  // Getters for cached data
  List<Pub> get pubs => _pubs;
  List<Hostess> get hostesses => _hostesses;
  List<Visit> get visits => _visits;
  Visit? get activeVisit => _activeVisit;
  List<PersonalTip> get personalTips => _personalTips;

  /// Initialize the data service
  Future<void> initialize() async {
    _prefs = await SharedPreferences.getInstance();
    await _loadSampleDataIfNeeded();
  }

  /// Load all data from storage
  Future<void> loadData() async {
    _pubs = getPubs();
    _hostesses = getHostesses();
    _visits = getVisits();
    _activeVisit = getActiveVisit();
    _personalTips = getPersonalTips();
    debugPrint(
        'Loaded ${_pubs.length} pubs, ${_hostesses.length} hostesses, ${_visits.length} visits, ${_personalTips.length} personal tips');
  }

  /// Load sample data if no data exists
  Future<void> _loadSampleDataIfNeeded() async {
    final pubs = getPubs();
    debugPrint('Checking for sample data: ${pubs.length} pubs found');
    if (pubs.isEmpty) {
      debugPrint('Loading sample data...');
      await _loadSampleData();
      debugPrint('Sample data loaded successfully');
    }
  }

  /// Load sample data for testing
  Future<void> _loadSampleData() async {
    // Create sample hostesses
    final hostess1 = Hostess.create(name: 'Sarah');
    final hostess2 = Hostess.create(name: 'Emma');
    final hostess3 = Hostess.create(name: 'Lisa');

    // Create sample pubs
    final pub1 = Pub.create(
      name: 'The Red Lion',
      address: '123 Main Street, Downtown',
      hourlyRate: 15.0,
      drinkPrice: 8.0,
      hostessIds: [hostess1.id, hostess2.id],
      menuItems: [
        MenuItem.create(name: 'Beer', price: 6.0, category: ItemCategory.drink),
        MenuItem.create(name: 'Wine', price: 8.0, category: ItemCategory.drink),
        MenuItem.create(
            name: 'Burger', price: 12.0, category: ItemCategory.food),
        MenuItem.create(name: 'Fries', price: 4.0, category: ItemCategory.food),
        MenuItem.create(
            name: 'Cocktail', price: 10.0, category: ItemCategory.drink),
      ],
    );

    final pub2 = Pub.create(
      name: 'The Blue Anchor',
      address: '456 Oak Avenue, Westside',
      hourlyRate: 18.0,
      drinkPrice: 10.0,
      hostessIds: [hostess2.id, hostess3.id],
      menuItems: [
        MenuItem.create(
            name: 'Craft Beer', price: 7.0, category: ItemCategory.drink),
        MenuItem.create(
            name: 'Pizza', price: 14.0, category: ItemCategory.food),
        MenuItem.create(name: 'Salad', price: 9.0, category: ItemCategory.food),
        MenuItem.create(
            name: 'Whiskey', price: 12.0, category: ItemCategory.drink),
      ],
    );

    // Update hostess pub assignments
    final updatedHostess1 = hostess1.copyWith(pubIds: [pub1.id]);
    final updatedHostess2 = hostess2.copyWith(pubIds: [pub1.id, pub2.id]);
    final updatedHostess3 = hostess3.copyWith(pubIds: [pub2.id]);

    // Save all data
    await saveHostesses([updatedHostess1, updatedHostess2, updatedHostess3]);
    await savePubs([pub1, pub2]);
  }

  // Pub operations
  List<Pub> getPubs() {
    final pubsJson = _prefs.getStringList(_pubsKey) ?? [];
    return pubsJson.map((json) => Pub.fromJson(jsonDecode(json))).toList();
  }

  Future<void> savePubs(List<Pub> pubs) async {
    _pubs = pubs;
    final pubsJson = pubs.map((pub) => jsonEncode(pub.toJson())).toList();
    await _prefs.setStringList(_pubsKey, pubsJson);
  }

  Future<void> updatePub(Pub pub) async {
    final pubs = getPubs();
    final index = pubs.indexWhere((p) => p.id == pub.id);
    if (index != -1) {
      pubs[index] = pub;
      await savePubs(pubs);
    }
  }

  // Hostess operations
  List<Hostess> getHostesses() {
    final hostessesJson = _prefs.getStringList(_hostessesKey) ?? [];
    return hostessesJson
        .map((json) => Hostess.fromJson(jsonDecode(json)))
        .toList();
  }

  Future<void> saveHostesses(List<Hostess> hostesses) async {
    _hostesses = hostesses;
    final hostessesJson =
        hostesses.map((hostess) => jsonEncode(hostess.toJson())).toList();
    await _prefs.setStringList(_hostessesKey, hostessesJson);
  }

  // Visit operations
  List<Visit> getVisits() {
    final visitsJson = _prefs.getStringList(_visitsKey) ?? [];
    return visitsJson.map((json) => Visit.fromJson(jsonDecode(json))).toList();
  }

  Future<void> saveVisits(List<Visit> visits) async {
    _visits = visits;
    final visitsJson =
        visits.map((visit) => jsonEncode(visit.toJson())).toList();
    await _prefs.setStringList(_visitsKey, visitsJson);
  }

  Future<void> addVisit(Visit visit) async {
    final visits = getVisits();
    visits.add(visit);
    await saveVisits(visits);
  }

  Future<void> updateVisit(Visit visit) async {
    final visits = getVisits();
    final index = visits.indexWhere((v) => v.id == visit.id);
    if (index != -1) {
      visits[index] = visit;
      await saveVisits(visits);
    }
  }

  // Active visit operations
  Visit? getActiveVisit() {
    final activeVisitJson = _prefs.getString(_activeVisitKey);
    if (activeVisitJson != null) {
      return Visit.fromJson(jsonDecode(activeVisitJson));
    }
    return null;
  }

  Future<void> saveActiveVisit(Visit? visit) async {
    _activeVisit = visit;
    if (visit != null) {
      await _prefs.setString(_activeVisitKey, jsonEncode(visit.toJson()));
    } else {
      await _prefs.remove(_activeVisitKey);
    }
  }

  // Personal tip operations
  List<PersonalTip> getPersonalTips() {
    final tipsJson = _prefs.getStringList(_personalTipsKey) ?? [];
    return tipsJson
        .map((json) => PersonalTip.fromJson(jsonDecode(json)))
        .toList();
  }

  Future<void> savePersonalTips(List<PersonalTip> tips) async {
    _personalTips = tips;
    final tipsJson = tips.map((tip) => jsonEncode(tip.toJson())).toList();
    await _prefs.setStringList(_personalTipsKey, tipsJson);
  }

  Future<void> addPersonalTip(PersonalTip tip) async {
    final tips = getPersonalTips();
    tips.add(tip);
    await savePersonalTips(tips);
  }

  List<PersonalTip> getPersonalTipsForHostess(String hostessId) {
    final tips = getPersonalTips();
    return tips.where((tip) => tip.hostessId == hostessId).toList();
  }

  double getTotalPersonalTipsForHostess(String hostessId) {
    final tips = getPersonalTipsForHostess(hostessId);
    return tips.fold(0.0, (sum, tip) => sum + tip.amount);
  }

  // Helper methods
  List<Hostess> getHostessesForPub(String pubId) {
    final hostesses = getHostesses();
    return hostesses.where((h) => h.pubIds.contains(pubId)).toList();
  }

  List<Visit> getVisitsForPub(String pubId) {
    final visits = getVisits();
    return visits.where((v) => v.pubId == pubId).toList();
  }

  double getTotalSpentAtPub(String pubId) {
    final visits = getVisitsForPub(pubId);
    // Note: This method doesn't include hostess costs since it doesn't have access to pub pricing
    // Use AppProvider.getTotalSpentAtPub() instead for accurate billing including hostess costs
    return visits.fold(0.0, (sum, visit) => sum + visit.totalBill);
  }

  /// Clear all stored data and reset to initial state
  Future<void> clearAllData() async {
    await _prefs.remove(_pubsKey);
    await _prefs.remove(_hostessesKey);
    await _prefs.remove(_visitsKey);
    await _prefs.remove(_activeVisitKey);
    await _prefs.remove(_personalTipsKey);

    // Clear cached data
    _pubs = [];
    _hostesses = [];
    _visits = [];
    _activeVisit = null;
    _personalTips = [];

    debugPrint('All data cleared successfully');
  }
}
