/// Search service for handling search and filtering operations
library;

import '../models/models.dart';
import '../utils/fuzzy_search.dart';

/// Service for handling search and filtering operations
class SearchService {
  /// Search across all entities with the given query
  Future<List<SearchResult>> search(String query, SearchType type) async {
    if (query.isEmpty) return [];

    final results = <SearchResult>[];

    switch (type) {
      case SearchType.pub:
        results.addAll(await _searchPubs(query));
        break;
      case SearchType.hostess:
        results.addAll(await _searchHostesses(query));
        break;
      case SearchType.visit:
        results.addAll(await _searchVisits(query));
        break;
      case SearchType.order:
        results.addAll(await _searchOrders(query));
        break;
      case SearchType.all:
        results.addAll(await _searchPubs(query));
        results.addAll(await _searchHostesses(query));
        results.addAll(await _searchVisits(query));
        results.addAll(await _searchOrders(query));
        break;
    }

    // Sort by relevance
    results.sort((a, b) => b.relevance.compareTo(a.relevance));

    return results;
  }

  /// Filter results based on criteria
  Future<List<SearchResult>> filter(FilterCriteria criteria) async {
    if (!criteria.hasFilters) return [];

    final allResults = <SearchResult>[];

    // Get all results first
    allResults.addAll(await _getAllPubsAsResults());
    allResults.addAll(await _getAllHostessesAsResults());
    allResults.addAll(await _getAllVisitsAsResults());
    allResults.addAll(await _getAllOrdersAsResults());

    // Apply filters
    return allResults
        .where((result) => _matchesFilter(result, criteria))
        .toList();
  }

  /// Get search suggestions based on partial query
  Future<List<String>> getSuggestions(String partialQuery) async {
    if (partialQuery.isEmpty) return [];

    final suggestions = <String>[];

    // Get pub names
    final pubNames = await _getPubNames();
    suggestions.addAll(FuzzySearch.getSuggestions(partialQuery, pubNames));

    // Get hostess names
    final hostessNames = await _getHostessNames();
    suggestions.addAll(FuzzySearch.getSuggestions(partialQuery, hostessNames));

    // Get unique suggestions and limit
    final uniqueSuggestions = suggestions.toSet().toList();
    return uniqueSuggestions.take(5).toList();
  }

  /// Get search history
  Future<List<SearchHistoryItem>> getSearchHistory() async {
    // TODO: Implement search history storage
    return [];
  }

  /// Save search query to history
  Future<void> saveSearchHistory(String query) async {
    // TODO: Implement search history storage
  }

  /// Calculate relevance score for search results
  double calculateRelevance(String query, String target) {
    return FuzzySearch.calculateRelevance(query, target);
  }

  // Private methods for searching specific entity types

  Future<List<SearchResult>> _searchPubs(String query) async {
    // TODO: Get pubs from AppProvider
    final pubs = <Pub>[]; // Placeholder

    return FuzzySearch.searchItems(
            pubs, query, (pub) => '${pub.name} ${pub.address}')
        .map((pub) => SearchResult(
              id: pub.id,
              title: pub.name,
              subtitle: pub.address,
              description: 'Pub with ${pub.hostessIds.length} hostesses',
              type: SearchType.pub,
              relevance: FuzzySearch.calculateRelevance(
                  query, '${pub.name} ${pub.address}'),
              metadata: {
                'hourlyRate': pub.hourlyRate,
                'drinkPrice': pub.drinkPrice,
                'hostessCount': pub.hostessIds.length,
              },
            ))
        .toList();
  }

  Future<List<SearchResult>> _searchHostesses(String query) async {
    // TODO: Get hostesses from AppProvider
    final hostesses = <Hostess>[]; // Placeholder

    return FuzzySearch.searchItems(
            hostesses, query, (hostess) => '${hostess.name} ${hostess.contact}')
        .map((hostess) => SearchResult(
              id: hostess.id,
              title: hostess.name,
              subtitle: hostess.contact,
              description: 'Hostess working at ${hostess.pubIds.length} pubs',
              type: SearchType.hostess,
              relevance: FuzzySearch.calculateRelevance(
                  query, '${hostess.name} ${hostess.contact}'),
              metadata: {
                'pubCount': hostess.pubIds.length,
                'contact': hostess.contact,
              },
            ))
        .toList();
  }

  Future<List<SearchResult>> _searchVisits(String query) async {
    // TODO: Get visits from AppProvider
    final visits = <Visit>[]; // Placeholder

    return FuzzySearch.searchItems(
            visits, query, (visit) => '${visit.id} ${visit.startTime}')
        .map((visit) => SearchResult(
              id: visit.id,
              title: 'Visit ${visit.id.substring(0, 8)}',
              subtitle:
                  'Started ${visit.startTime.toString().substring(0, 16)}',
              description: visit.isActive ? 'Active visit' : 'Completed visit',
              type: SearchType.visit,
              relevance: FuzzySearch.calculateRelevance(query, visit.id),
              metadata: {
                'isActive': visit.isActive,
                'startTime': visit.startTime.toIso8601String(),
                'orderCount': visit.orders.length,
              },
            ))
        .toList();
  }

  Future<List<SearchResult>> _searchOrders(String query) async {
    // TODO: Get orders from AppProvider
    final orders = <Order>[]; // Placeholder

    return FuzzySearch.searchItems(
            orders, query, (order) => '${order.id} ${order.timestamp}')
        .map((order) => SearchResult(
              id: order.id,
              title: 'Order ${order.id.substring(0, 8)}',
              subtitle: '${order.items.length} items',
              description:
                  'Order placed at ${order.timestamp.toString().substring(0, 16)}',
              type: SearchType.order,
              relevance: FuzzySearch.calculateRelevance(query, order.id),
              metadata: {
                'itemCount': order.items.length,
                'timestamp': order.timestamp.toIso8601String(),
                'hostessId': order.hostessId,
              },
            ))
        .toList();
  }

  // Helper methods for getting all entities as search results

  Future<List<SearchResult>> _getAllPubsAsResults() async {
    // TODO: Get pubs from AppProvider
    final pubs = <Pub>[]; // Placeholder

    return pubs
        .map((pub) => SearchResult(
              id: pub.id,
              title: pub.name,
              subtitle: pub.address,
              description: 'Pub with ${pub.hostessIds.length} hostesses',
              type: SearchType.pub,
              relevance: 1.0,
              metadata: {
                'hourlyRate': pub.hourlyRate,
                'drinkPrice': pub.drinkPrice,
                'hostessCount': pub.hostessIds.length,
              },
            ))
        .toList();
  }

  Future<List<SearchResult>> _getAllHostessesAsResults() async {
    // TODO: Get hostesses from AppProvider
    final hostesses = <Hostess>[]; // Placeholder

    return hostesses
        .map((hostess) => SearchResult(
              id: hostess.id,
              title: hostess.name,
              subtitle: hostess.contact,
              description: 'Hostess working at ${hostess.pubIds.length} pubs',
              type: SearchType.hostess,
              relevance: 1.0,
              metadata: {
                'pubCount': hostess.pubIds.length,
                'contact': hostess.contact,
              },
            ))
        .toList();
  }

  Future<List<SearchResult>> _getAllVisitsAsResults() async {
    // TODO: Get visits from AppProvider
    final visits = <Visit>[]; // Placeholder

    return visits
        .map((visit) => SearchResult(
              id: visit.id,
              title: 'Visit ${visit.id.substring(0, 8)}',
              subtitle:
                  'Started ${visit.startTime.toString().substring(0, 16)}',
              description: visit.isActive ? 'Active visit' : 'Completed visit',
              type: SearchType.visit,
              relevance: 1.0,
              metadata: {
                'isActive': visit.isActive,
                'startTime': visit.startTime.toIso8601String(),
                'orderCount': visit.orders.length,
              },
            ))
        .toList();
  }

  Future<List<SearchResult>> _getAllOrdersAsResults() async {
    // TODO: Get orders from AppProvider
    final orders = <Order>[]; // Placeholder

    return orders
        .map((order) => SearchResult(
              id: order.id,
              title: 'Order ${order.id.substring(0, 8)}',
              subtitle: '${order.items.length} items',
              description:
                  'Order placed at ${order.timestamp.toString().substring(0, 16)}',
              type: SearchType.order,
              relevance: 1.0,
              metadata: {
                'itemCount': order.items.length,
                'timestamp': order.timestamp.toIso8601String(),
                'hostessId': order.hostessId,
              },
            ))
        .toList();
  }

  // Helper methods for getting entity names

  Future<List<String>> _getPubNames() async {
    // TODO: Get pub names from AppProvider
    return <String>[]; // Placeholder
  }

  Future<List<String>> _getHostessNames() async {
    // TODO: Get hostess names from AppProvider
    return <String>[]; // Placeholder
  }

  // Filter matching logic

  bool _matchesFilter(SearchResult result, FilterCriteria criteria) {
    // Date range filter
    if (criteria.dateRange != null) {
      final resultDate = _getResultDate(result);
      if (resultDate != null && !criteria.dateRange!.contains(resultDate)) {
        return false;
      }
    }

    // Price range filter
    if (criteria.priceRange != null) {
      final resultPrice = _getResultPrice(result);
      if (resultPrice != null && !criteria.priceRange!.contains(resultPrice)) {
        return false;
      }
    }

    // Location filter
    if (criteria.location != null && criteria.location!.isNotEmpty) {
      final resultLocation = _getResultLocation(result);
      if (resultLocation == null ||
          !resultLocation
              .toLowerCase()
              .contains(criteria.location!.toLowerCase())) {
        return false;
      }
    }

    // Active status filter
    if (criteria.isActive != null) {
      final resultActive = _getResultActiveStatus(result);
      if (resultActive != null && resultActive != criteria.isActive) {
        return false;
      }
    }

    return true;
  }

  DateTime? _getResultDate(SearchResult result) {
    switch (result.type) {
      case SearchType.visit:
        return DateTime.tryParse(result.metadata['startTime'] ?? '');
      case SearchType.order:
        return DateTime.tryParse(result.metadata['timestamp'] ?? '');
      default:
        return null;
    }
  }

  double? _getResultPrice(SearchResult result) {
    switch (result.type) {
      case SearchType.pub:
        return result.metadata['hourlyRate'] as double?;
      default:
        return null;
    }
  }

  String? _getResultLocation(SearchResult result) {
    switch (result.type) {
      case SearchType.pub:
        return result.subtitle; // Address
      default:
        return null;
    }
  }

  bool? _getResultActiveStatus(SearchResult result) {
    switch (result.type) {
      case SearchType.visit:
        return result.metadata['isActive'] as bool?;
      default:
        return null;
    }
  }
}
