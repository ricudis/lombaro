import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';

/// Service for handling data persistence using SharedPreferences
class DataService {
  static const String _pubsKey = 'pubs';
  static const String _waitressesKey = 'waitresses';
  static const String _visitsKey = 'visits';
  static const String _activeVisitKey = 'active_visit';

  late SharedPreferences _prefs;

  /// Initialize the data service
  Future<void> initialize() async {
    _prefs = await SharedPreferences.getInstance();
    await _loadSampleDataIfNeeded();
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
    // Create sample waitresses
    final waitress1 = Waitress.create(
      name: 'Sarah',
      hourlyRate: 15.0,
      drinkPrice: 8.0,
    );
    final waitress2 = Waitress.create(
      name: 'Emma',
      hourlyRate: 18.0,
      drinkPrice: 10.0,
    );
    final waitress3 = Waitress.create(
      name: 'Lisa',
      hourlyRate: 16.0,
      drinkPrice: 9.0,
    );

    // Create sample pubs
    final pub1 = Pub.create(
      name: 'The Red Lion',
      address: '123 Main Street, Downtown',
      waitressIds: [waitress1.id, waitress2.id],
      menuItems: [
        MenuItem.create(name: 'Beer', price: 6.0, category: ItemCategory.drink),
        MenuItem.create(name: 'Wine', price: 8.0, category: ItemCategory.drink),
        MenuItem.create(
            name: 'Burger', price: 12.0, category: ItemCategory.food),
        MenuItem.create(name: 'Fries', price: 4.0, category: ItemCategory.food),
        MenuItem.create(
            name: 'Cocktail',
            price: 10.0,
            category: ItemCategory.drink,
            isFavorite: true),
      ],
    );

    final pub2 = Pub.create(
      name: 'The Blue Anchor',
      address: '456 Oak Avenue, Westside',
      waitressIds: [waitress2.id, waitress3.id],
      menuItems: [
        MenuItem.create(
            name: 'Craft Beer', price: 7.0, category: ItemCategory.drink),
        MenuItem.create(
            name: 'Pizza', price: 14.0, category: ItemCategory.food),
        MenuItem.create(name: 'Salad', price: 9.0, category: ItemCategory.food),
        MenuItem.create(
            name: 'Whiskey',
            price: 12.0,
            category: ItemCategory.drink,
            isFavorite: true),
      ],
    );

    // Update waitress pub assignments
    final updatedWaitress1 = waitress1.copyWith(pubIds: [pub1.id]);
    final updatedWaitress2 = waitress2.copyWith(pubIds: [pub1.id, pub2.id]);
    final updatedWaitress3 = waitress3.copyWith(pubIds: [pub2.id]);

    // Save all data
    await saveWaitresses(
        [updatedWaitress1, updatedWaitress2, updatedWaitress3]);
    await savePubs([pub1, pub2]);
  }

  // Pub operations
  List<Pub> getPubs() {
    final pubsJson = _prefs.getStringList(_pubsKey) ?? [];
    return pubsJson.map((json) => Pub.fromJson(jsonDecode(json))).toList();
  }

  Future<void> savePubs(List<Pub> pubs) async {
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

  // Waitress operations
  List<Waitress> getWaitresses() {
    final waitressesJson = _prefs.getStringList(_waitressesKey) ?? [];
    return waitressesJson
        .map((json) => Waitress.fromJson(jsonDecode(json)))
        .toList();
  }

  Future<void> saveWaitresses(List<Waitress> waitresses) async {
    final waitressesJson =
        waitresses.map((waitress) => jsonEncode(waitress.toJson())).toList();
    await _prefs.setStringList(_waitressesKey, waitressesJson);
  }

  // Visit operations
  List<Visit> getVisits() {
    final visitsJson = _prefs.getStringList(_visitsKey) ?? [];
    return visitsJson.map((json) => Visit.fromJson(jsonDecode(json))).toList();
  }

  Future<void> saveVisits(List<Visit> visits) async {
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
    if (visit != null) {
      await _prefs.setString(_activeVisitKey, jsonEncode(visit.toJson()));
    } else {
      await _prefs.remove(_activeVisitKey);
    }
  }

  // Helper methods
  List<Waitress> getWaitressesForPub(String pubId) {
    final waitresses = getWaitresses();
    return waitresses.where((w) => w.pubIds.contains(pubId)).toList();
  }

  List<Visit> getVisitsForPub(String pubId) {
    final visits = getVisits();
    return visits.where((v) => v.pubId == pubId).toList();
  }

  double getTotalSpentAtPub(String pubId) {
    final visits = getVisitsForPub(pubId);
    return visits.fold(0.0, (sum, visit) => sum + visit.totalBill);
  }
}
