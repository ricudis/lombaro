/// Search provider for managing search state and operations

import 'package:flutter/foundation.dart';
import '../models/models.dart';
import '../services/search_service.dart';

/// Provider for managing search state and operations
class SearchProvider extends ChangeNotifier {
  final SearchService _searchService;
  
  SearchProvider(this._searchService);
  
  // Search state
  List<SearchResult> _searchResults = [];
  List<SearchHistoryItem> _searchHistory = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _currentQuery = '';
  SearchType _currentSearchType = SearchType.all;
  FilterCriteria _currentFilters = const FilterCriteria();
  
  // Getters
  List<SearchResult> get searchResults => _searchResults;
  List<SearchHistoryItem> get searchHistory => _searchHistory;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get currentQuery => _currentQuery;
  SearchType get currentSearchType => _currentSearchType;
  FilterCriteria get currentFilters => _currentFilters;
  
  /// Check if there are active search results
  bool get hasSearchResults => _searchResults.isNotEmpty;
  
  /// Check if there are active filters
  bool get hasActiveFilters => _currentFilters.hasFilters;
  
  /// Perform a search with the given query
  Future<void> search(String query, {SearchType type = SearchType.all}) async {
    if (query.isEmpty) {
      _clearSearch();
      return;
    }
    
    _isLoading = true;
    _errorMessage = null;
    _currentQuery = query;
    _currentSearchType = type;
    notifyListeners();
    
    try {
      _searchResults = await _searchService.search(query, type);
      
      // Save to search history
      if (_searchResults.isNotEmpty) {
        await _saveSearchHistory(query, type);
      }
      
      await _loadSearchHistory();
    } catch (e) {
      _errorMessage = 'Search failed: $e';
      _searchResults = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  /// Apply filters to current search results
  Future<void> applyFilters(FilterCriteria filters) async {
    if (!filters.hasFilters) {
      _currentFilters = const FilterCriteria();
      notifyListeners();
      return;
    }
    
    _isLoading = true;
    _errorMessage = null;
    _currentFilters = filters;
    notifyListeners();
    
    try {
      _searchResults = await _searchService.filter(filters);
    } catch (e) {
      _errorMessage = 'Filter failed: $e';
      _searchResults = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  /// Clear current filters
  Future<void> clearFilters() async {
    _currentFilters = const FilterCriteria();
    
    // If we have a current query, re-search without filters
    if (_currentQuery.isNotEmpty) {
      await search(_currentQuery, type: _currentSearchType);
    } else {
      _clearSearch();
    }
  }
  
  /// Get search suggestions for partial query
  Future<List<String>> getSuggestions(String partialQuery) async {
    if (partialQuery.isEmpty) return [];
    
    try {
      return await _searchService.getSuggestions(partialQuery);
    } catch (e) {
      debugPrint('Failed to get suggestions: $e');
      return [];
    }
  }
  
  /// Load search history
  Future<void> loadSearchHistory() async {
    try {
      _searchHistory = await _searchService.getSearchHistory();
      notifyListeners();
    } catch (e) {
      debugPrint('Failed to load search history: $e');
    }
  }
  
  /// Clear search results and reset state
  void clearSearch() {
    _searchResults = [];
    _currentQuery = '';
    _currentSearchType = SearchType.all;
    _currentFilters = const FilterCriteria();
    _errorMessage = null;
    notifyListeners();
  }
  
  /// Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
  
  /// Update search type
  void updateSearchType(SearchType type) {
    _currentSearchType = type;
    notifyListeners();
  }
  
  /// Get filtered results by type
  List<SearchResult> getResultsByType(SearchType type) {
    return _searchResults.where((result) => result.type == type).toList();
  }
  
  /// Get results count by type
  Map<SearchType, int> getResultsCountByType() {
    final counts = <SearchType, int>{};
    for (final type in SearchType.values) {
      counts[type] = _searchResults.where((result) => result.type == type).length;
    }
    return counts;
  }
  
  /// Get top results by relevance
  List<SearchResult> getTopResults(int count) {
    return _searchResults.take(count).toList();
  }
  
  /// Check if a result matches current filters
  bool resultMatchesFilters(SearchResult result) {
    if (!_currentFilters.hasFilters) return true;
    
    // Date range filter
    if (_currentFilters.dateRange != null) {
      final resultDate = _getResultDate(result);
      if (resultDate != null && !_currentFilters.dateRange!.contains(resultDate)) {
        return false;
      }
    }
    
    // Price range filter
    if (_currentFilters.priceRange != null) {
      final resultPrice = _getResultPrice(result);
      if (resultPrice != null && !_currentFilters.priceRange!.contains(resultPrice)) {
        return false;
      }
    }
    
    // Location filter
    if (_currentFilters.location != null && _currentFilters.location!.isNotEmpty) {
      final resultLocation = _getResultLocation(result);
      if (resultLocation == null || 
          !resultLocation.toLowerCase().contains(_currentFilters.location!.toLowerCase())) {
        return false;
      }
    }
    
    // Active status filter
    if (_currentFilters.isActive != null) {
      final resultActive = _getResultActiveStatus(result);
      if (resultActive != null && resultActive != _currentFilters.isActive) {
        return false;
      }
    }
    
    return true;
  }
  
  // Private methods
  
  Future<void> _saveSearchHistory(String query, SearchType type) async {
    try {
      await _searchService.saveSearchHistory(query);
    } catch (e) {
      debugPrint('Failed to save search history: $e');
    }
  }
  
  Future<void> _loadSearchHistory() async {
    try {
      _searchHistory = await _searchService.getSearchHistory();
    } catch (e) {
      debugPrint('Failed to load search history: $e');
    }
  }
  
  void _clearSearch() {
    _searchResults = [];
    _currentQuery = '';
    _currentSearchType = SearchType.all;
    _currentFilters = const FilterCriteria();
    _errorMessage = null;
    notifyListeners();
  }
  
  // Helper methods for filter matching (duplicated from SearchService for now)
  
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
