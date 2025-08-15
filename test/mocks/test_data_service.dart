import 'package:lombaro/models/models.dart';
import 'package:lombaro/services/data_service.dart';

/// Test implementation of DataService that doesn't require SharedPreferences
class TestDataService implements DataService {
  List<Pub> _pubs = [];
  List<Hostess> _hostesses = [];
  List<Visit> _visits = [];
  Visit? _activeVisit;
  List<PersonalTip> _personalTips = [];

  // Getters for cached data
  @override
  List<Pub> get pubs => _pubs;

  @override
  List<Hostess> get hostesses => _hostesses;

  @override
  List<Visit> get visits => _visits;

  @override
  Visit? get activeVisit => _activeVisit;

  @override
  List<PersonalTip> get personalTips => _personalTips;

  /// Initialize the test data service (no-op for tests)
  @override
  Future<void> initialize() async {
    // No initialization needed for tests
  }

  /// Load all data from storage (no-op for tests)
  @override
  Future<void> loadData() async {
    // Data is already in memory for tests
  }

  /// Save pubs (in-memory only)
  @override
  Future<void> savePubs(List<Pub> pubs) async {
    _pubs = List.from(pubs);
  }

  /// Update a pub (in-memory only)
  @override
  Future<void> updatePub(Pub pub) async {
    final index = _pubs.indexWhere((p) => p.id == pub.id);
    if (index != -1) {
      _pubs[index] = pub;
    }
  }

  /// Save hostesses (in-memory only)
  @override
  Future<void> saveHostesses(List<Hostess> hostesses) async {
    _hostesses = List.from(hostesses);
  }

  /// Save visits (in-memory only)
  @override
  Future<void> saveVisits(List<Visit> visits) async {
    _visits = List.from(visits);
  }

  /// Save active visit (in-memory only)
  @override
  Future<void> saveActiveVisit(Visit? visit) async {
    _activeVisit = visit;
  }

  /// Save personal tips (in-memory only)
  @override
  Future<void> savePersonalTips(List<PersonalTip> tips) async {
    _personalTips = List.from(tips);
  }

  /// Get pubs from storage (returns in-memory data)
  @override
  List<Pub> getPubs() {
    return _pubs;
  }

  /// Get hostesses from storage (returns in-memory data)
  @override
  List<Hostess> getHostesses() {
    return _hostesses;
  }

  /// Get visits from storage (returns in-memory data)
  @override
  List<Visit> getVisits() {
    return _visits;
  }

  /// Get active visit from storage (returns in-memory data)
  @override
  Visit? getActiveVisit() {
    return _activeVisit;
  }

  /// Get personal tips from storage (returns in-memory data)
  @override
  List<PersonalTip> getPersonalTips() {
    return _personalTips;
  }

  /// Clear all data (useful for test cleanup)
  void clear() {
    _pubs.clear();
    _hostesses.clear();
    _visits.clear();
    _activeVisit = null;
    _personalTips.clear();
  }

  /// Set test data directly (useful for test setup)
  void setTestData({
    List<Pub>? pubs,
    List<Hostess>? hostesses,
    List<Visit>? visits,
    Visit? activeVisit,
    List<PersonalTip>? personalTips,
  }) {
    if (pubs != null) _pubs = List.from(pubs);
    if (hostesses != null) _hostesses = List.from(hostesses);
    if (visits != null) _visits = List.from(visits);
    if (activeVisit != null) _activeVisit = activeVisit;
    if (personalTips != null) _personalTips = List.from(personalTips);
  }

  /// Add a visit (in-memory only)
  @override
  Future<void> addVisit(Visit visit) async {
    _visits.add(visit);
  }

  /// Update a visit (in-memory only)
  @override
  Future<void> updateVisit(Visit visit) async {
    final index = _visits.indexWhere((v) => v.id == visit.id);
    if (index != -1) {
      _visits[index] = visit;
    }
  }

  /// Add a personal tip (in-memory only)
  @override
  Future<void> addPersonalTip(PersonalTip tip) async {
    _personalTips.add(tip);
  }

  /// Get personal tips for a specific hostess
  @override
  List<PersonalTip> getPersonalTipsForHostess(String hostessId) {
    return _personalTips.where((tip) => tip.hostessId == hostessId).toList();
  }

  /// Get total personal tips for a specific hostess
  @override
  double getTotalPersonalTipsForHostess(String hostessId) {
    final tips = getPersonalTipsForHostess(hostessId);
    return tips.fold(0.0, (sum, tip) => sum + tip.amount);
  }

  /// Get hostesses for a specific pub
  @override
  List<Hostess> getHostessesForPub(String pubId) {
    return _hostesses.where((h) => h.pubIds.contains(pubId)).toList();
  }

  /// Get visits for a specific pub
  @override
  List<Visit> getVisitsForPub(String pubId) {
    return _visits.where((v) => v.pubId == pubId).toList();
  }

  /// Clear all data (in-memory only)
  @override
  Future<void> clearAllData() async {
    clear();
  }
}
