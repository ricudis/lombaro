# Advanced Search & Filtering Implementation Plan

## 🎯 **Overview**

This document provides detailed technical specifications and implementation plan for the Advanced Search & Filtering enhancement, a high-priority Phase 1 feature.

## 🔍 **Current State Analysis**

### **Existing Search Capabilities**
- ❌ No search functionality in pub lists
- ❌ No search functionality in hostess lists
- ❌ No filtering by date, cost, or other criteria
- ❌ No search history or suggestions
- ❌ No fuzzy matching for typos

### **User Pain Points**
- Difficult to find specific pubs or hostesses in large lists
- No way to filter visits by date range
- No way to search through order history
- No way to find items by price range
- Time-consuming manual browsing

## 🏗 **Technical Architecture**

### **Search Service Architecture**
```dart
// lib/services/search_service.dart
class SearchService {
  // Core search functionality
  Future<List<SearchResult>> search(String query, SearchType type);
  
  // Advanced filtering
  Future<List<SearchResult>> filter(FilterCriteria criteria);
  
  // Search suggestions
  Future<List<String>> getSuggestions(String partialQuery);
  
  // Search history
  Future<List<SearchHistoryItem>> getSearchHistory();
  Future<void> saveSearchHistory(String query);
  
  // Fuzzy matching
  double calculateRelevance(String query, String target);
}
```

### **Search Models**
```dart
// lib/models/search_models.dart
enum SearchType { pub, hostess, visit, order, all }

class SearchResult {
  final String id;
  final String title;
  final String subtitle;
  final String description;
  final SearchType type;
  final double relevance;
  final Map<String, dynamic> metadata;
}

class FilterCriteria {
  final DateTimeRange? dateRange;
  final PriceRange? priceRange;
  final List<String>? categories;
  final List<String>? tags;
  final bool? isActive;
  final String? location;
}

class SearchHistoryItem {
  final String query;
  final SearchType type;
  final DateTime timestamp;
  final int resultCount;
}
```

## 🎨 **UI Components**

### **Global Search Bar**
```dart
// lib/widgets/global_search_bar.dart
class GlobalSearchBar extends StatefulWidget {
  final Function(SearchResult) onResultSelected;
  final bool showSuggestions;
  final bool showHistory;
  
  @override
  Widget build(BuildContext context) {
    return SearchBar(
      hintText: 'Search pubs, hostesses, visits...',
      leading: Icon(Icons.search),
      trailing: [
        IconButton(
          icon: Icon(Icons.filter_list),
          onPressed: _showAdvancedFilters,
        ),
      ],
      onChanged: _onSearchChanged,
      onSubmitted: _onSearchSubmitted,
    );
  }
}
```

### **Advanced Filter Dialog**
```dart
// lib/widgets/advanced_filter_dialog.dart
class AdvancedFilterDialog extends StatefulWidget {
  final FilterCriteria initialCriteria;
  final Function(FilterCriteria) onApply;
  
  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Advanced Filters'),
      content: Column(
        children: [
          // Date range picker
          DateRangePicker(
            onChanged: _onDateRangeChanged,
          ),
          
          // Price range slider
          RangeSlider(
            values: _priceRange,
            min: 0,
            max: 1000,
            divisions: 100,
            labels: RangeLabels(
              '\$${_priceRange.start.round()}',
              '\$${_priceRange.end.round()}',
            ),
            onChanged: _onPriceRangeChanged,
          ),
          
          // Category checkboxes
          CategoryFilter(
            categories: _availableCategories,
            selectedCategories: _selectedCategories,
            onChanged: _onCategoriesChanged,
          ),
          
          // Location filter
          LocationFilter(
            locations: _availableLocations,
            selectedLocation: _selectedLocation,
            onChanged: _onLocationChanged,
          ),
        ],
      ),
    );
  }
}
```

### **Search Results Widget**
```dart
// lib/widgets/search_results_widget.dart
class SearchResultsWidget extends StatelessWidget {
  final List<SearchResult> results;
  final bool isLoading;
  final String? errorMessage;
  final Function(SearchResult) onResultTap;
  
  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Center(child: CircularProgressIndicator());
    }
    
    if (errorMessage != null) {
      return Center(child: Text(errorMessage!));
    }
    
    if (results.isEmpty) {
      return Center(
        child: Column(
          children: [
            Icon(Icons.search_off, size: 64, color: Colors.grey),
            Text('No results found'),
            Text('Try adjusting your search terms or filters'),
          ],
        ),
      );
    }
    
    return ListView.builder(
      itemCount: results.length,
      itemBuilder: (context, index) {
        final result = results[index];
        return SearchResultCard(
          result: result,
          onTap: () => onResultTap(result),
        );
      },
    );
  }
}
```

## 🔧 **Search Algorithms**

### **Fuzzy Matching Implementation**
```dart
// lib/utils/fuzzy_search.dart
class FuzzySearch {
  static double calculateRelevance(String query, String target) {
    final queryLower = query.toLowerCase();
    final targetLower = target.toLowerCase();
    
    // Exact match
    if (targetLower.contains(queryLower)) {
      return 1.0;
    }
    
    // Partial word match
    final queryWords = queryLower.split(' ');
    final targetWords = targetLower.split(' ');
    
    double relevance = 0.0;
    for (final queryWord in queryWords) {
      for (final targetWord in targetWords) {
        if (targetWord.startsWith(queryWord)) {
          relevance += 0.8;
        } else if (targetWord.contains(queryWord)) {
          relevance += 0.6;
        }
      }
    }
    
    return relevance / queryWords.length;
  }
  
  static List<String> getSuggestions(String partialQuery, List<String> options) {
    if (partialQuery.isEmpty) return [];
    
    final suggestions = <String>[];
    for (final option in options) {
      if (option.toLowerCase().contains(partialQuery.toLowerCase())) {
        suggestions.add(option);
      }
    }
    
    return suggestions.take(5).toList();
  }
}
```

## 🔄 **Provider Integration**

### **Search Provider**
```dart
// lib/providers/search_provider.dart
class SearchProvider extends ChangeNotifier {
  final SearchService _searchService;
  final AppProvider _appProvider;
  
  List<SearchResult> _searchResults = [];
  List<SearchHistoryItem> _searchHistory = [];
  bool _isLoading = false;
  String? _errorMessage;
  
  List<SearchResult> get searchResults => _searchResults;
  List<SearchHistoryItem> get searchHistory => _searchHistory;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  
  Future<void> search(String query, SearchType type) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    
    try {
      _searchResults = await _searchService.search(query, type);
      await _searchService.saveSearchHistory(query);
      await _loadSearchHistory();
    } catch (e) {
      _errorMessage = 'Search failed: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  Future<void> filter(FilterCriteria criteria) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    
    try {
      _searchResults = await _searchService.filter(criteria);
    } catch (e) {
      _errorMessage = 'Filter failed: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
```

## 🎯 **UI Integration Points**

### **Home Screen Integration**
```dart
// lib/screens/home_screen.dart - Updated
class HomeScreen extends ConsumerStatefulWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lombaro - Pub Bill Manager'),
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(60),
          child: GlobalSearchBar(
            onResultSelected: _onSearchResultSelected,
            showSuggestions: true,
            showHistory: true,
          ),
        ),
      ),
      body: Consumer(
        builder: (context, ref, child) {
          final searchProvider = ref.watch(searchProvider);
          
          if (searchProvider.isLoading) {
            return Center(child: CircularProgressIndicator());
          }
          
          if (searchProvider.searchResults.isNotEmpty) {
            return SearchResultsWidget(
              results: searchProvider.searchResults,
              onResultTap: _onSearchResultSelected,
            );
          }
          
          // Default pub list view
          return _buildPubList();
        },
      ),
    );
  }
}
```

### **Hostess Overview Screen Integration**
```dart
// lib/screens/hostess_overview_screen.dart - Updated
class HostessOverviewScreen extends ConsumerStatefulWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hostesses'),
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(60),
          child: GlobalSearchBar(
            onResultSelected: _onHostessSelected,
            showSuggestions: true,
            showHistory: false,
          ),
        ),
      ),
      body: Consumer(
        builder: (context, ref, child) {
          final searchProvider = ref.watch(searchProvider);
          
          if (searchProvider.searchResults.isNotEmpty) {
            return SearchResultsWidget(
              results: searchProvider.searchResults,
              onResultTap: _onHostessSelected,
            );
          }
          
          // Default hostess list view
          return _buildHostessList();
        },
      ),
    );
  }
}
```

## 🧪 **Testing Strategy**

### **Unit Tests**
```dart
// test/services/search_service_test.dart
void main() {
  group('SearchService Tests', () {
    test('should search pubs correctly', () async {
      // Test implementation
    });
    
    test('should filter by date range', () async {
      // Test implementation
    });
    
    test('should provide search suggestions', () async {
      // Test implementation
    });
    
    test('should save and retrieve search history', () async {
      // Test implementation
    });
  });
}
```

### **Widget Tests**
```dart
// test/widgets/global_search_bar_test.dart
void main() {
  group('GlobalSearchBar Widget Tests', () {
    testWidgets('should show search suggestions', (WidgetTester tester) async {
      // Test implementation
    });
    
    testWidgets('should show search history', (WidgetTester tester) async {
      // Test implementation
    });
    
    testWidgets('should handle search submission', (WidgetTester tester) async {
      // Test implementation
    });
  });
}
```

## 📅 **Implementation Timeline**

### **Week 1: Core Search Infrastructure**
- [ ] Create search service architecture
- [ ] Implement basic search functionality
- [ ] Create search models and types
- [ ] Add fuzzy matching algorithm

### **Week 2: UI Components**
- [ ] Build search UI components
- [ ] Implement advanced filtering
- [ ] Add search history functionality
- [ ] Create search suggestions

### **Week 3: Integration & Testing**
- [ ] Integrate search into existing screens
- [ ] Add search analytics
- [ ] Performance optimization
- [ ] Comprehensive testing

## 📊 **Success Metrics**

### **Performance Metrics**
- [ ] Search results appear in < 500ms
- [ ] Filter operations complete in < 300ms
- [ ] Search suggestions load in < 200ms

### **User Experience Metrics**
- [ ] 80% of users can find items within 3 search attempts
- [ ] Filter accuracy > 95%
- [ ] Search history retention > 90%
- [ ] User satisfaction score > 4.5/5

### **Technical Metrics**
- [ ] Search index size < 10MB
- [ ] Memory usage increase < 20MB
- [ ] Battery impact < 2%
- [ ] Crash rate < 0.05%

---

**Document Version**: 1.0  
**Last Updated**: December 2024  
**Implementation Timeline**: 3 weeks  
**Priority**: High (Phase 1)
