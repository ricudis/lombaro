/// Global search bar widget with search suggestions and history

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/models.dart' as models;
import '../providers/search_provider.dart';
import '../services/search_service.dart';

// Provider for search functionality
final searchProvider = ChangeNotifierProvider<SearchProvider>((ref) {
  return SearchProvider(SearchService());
});

/// Global search bar widget that provides search functionality across the app
class GlobalSearchBar extends ConsumerStatefulWidget {
  final Function(models.SearchResult)? onResultSelected;
  final bool showSuggestions;
  final bool showHistory;
  final String? hintText;
  final models.SearchType? defaultSearchType;
  
  const GlobalSearchBar({
    super.key,
    this.onResultSelected,
    this.showSuggestions = true,
    this.showHistory = true,
    this.hintText,
    this.defaultSearchType,
  });

  @override
  ConsumerState<GlobalSearchBar> createState() => _GlobalSearchBarState();
}

class _GlobalSearchBarState extends ConsumerState<GlobalSearchBar> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  bool _isSearching = false;
  List<String> _suggestions = [];
  bool _showSuggestions = false;
  bool _showHistory = false;
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
    _searchFocusNode.addListener(_onFocusChanged);
    
    // Load search history on init
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(searchProvider).loadSearchHistory();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    _debounceTimer?.cancel();
    super.dispose();
  }

  void _onSearchChanged() {
    final query = _searchController.text.trim();
    
    // Cancel previous timer
    _debounceTimer?.cancel();
    
    if (query.isEmpty) {
      setState(() {
        _suggestions = [];
        _showSuggestions = false;
        _showHistory = false;
      });
      return;
    }
    
    // Debounce search suggestions
    _debounceTimer = Timer(const Duration(milliseconds: 300), () async {
      if (mounted && widget.showSuggestions) {
        final suggestions = await ref.read(searchProvider).getSuggestions(query);
        setState(() {
          _suggestions = suggestions;
          _showSuggestions = suggestions.isNotEmpty;
          _showHistory = false;
        });
      }
    });
  }

  void _onFocusChanged() {
    if (_searchFocusNode.hasFocus) {
      final query = _searchController.text.trim();
      if (query.isEmpty && widget.showHistory) {
        setState(() {
          _showHistory = true;
          _showSuggestions = false;
        });
      }
    } else {
      setState(() {
        _showSuggestions = false;
        _showHistory = false;
      });
    }
  }

  void _onSearchSubmitted(String query) async {
    if (query.trim().isEmpty) return;
    
    setState(() {
      _isSearching = true;
      _showSuggestions = false;
      _showHistory = false;
    });
    
    try {
      await ref.read(searchProvider).search(
        query.trim(),
        type: widget.defaultSearchType ?? models.SearchType.all,
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSearching = false;
        });
      }
    }
  }

  void _onSuggestionSelected(String suggestion) {
    _searchController.text = suggestion;
    _searchController.selection = TextSelection.fromPosition(
      TextPosition(offset: suggestion.length),
    );
    _onSearchSubmitted(suggestion);
  }

  void _onHistoryItemSelected(models.SearchHistoryItem historyItem) {
    _searchController.text = historyItem.query;
    _searchController.selection = TextSelection.fromPosition(
      TextPosition(offset: historyItem.query.length),
    );
    _onSearchSubmitted(historyItem.query);
  }

  void _showAdvancedFilters() {
    showDialog(
      context: context,
      builder: (context) => const AdvancedFilterDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final searchState = ref.watch(searchProvider);
    
    return Column(
      children: [
        // Main search bar
        SearchBar(
          controller: _searchController,
          focusNode: _searchFocusNode,
          hintText: widget.hintText ?? 'Search pubs, hostesses, visits...',
          leading: _isSearching 
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.search),
          trailing: [
                         if (searchState.hasActiveFilters)
               IconButton(
                 icon: const Icon(Icons.filter_list, color: Colors.orange),
                 onPressed: _showAdvancedFilters,
                 tooltip: 'Active filters',
               ),
             IconButton(
               icon: const Icon(Icons.filter_list),
               onPressed: _showAdvancedFilters,
               tooltip: 'Advanced filters',
             ),
             if (_searchController.text.isNotEmpty)
               IconButton(
                 icon: const Icon(Icons.clear),
                 onPressed: () {
                   _searchController.clear();
                   searchState.clearSearch();
                 },
                 tooltip: 'Clear search',
               ),
          ],
          onChanged: (value) {
            // Handled by controller listener
          },
          onSubmitted: _onSearchSubmitted,
        ),
        
        // Suggestions and history overlay
        if (_showSuggestions || _showHistory)
          Container(
            margin: const EdgeInsets.only(top: 4),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: _buildSuggestionsAndHistory(),
          ),
      ],
    );
  }

  Widget _buildSuggestionsAndHistory() {
    if (_showSuggestions) {
      return _buildSuggestionsList();
    } else if (_showHistory) {
      return _buildHistoryList();
    }
    
    return const SizedBox.shrink();
  }

  Widget _buildSuggestionsList() {
    return ListView.builder(
      shrinkWrap: true,
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: _suggestions.length,
      itemBuilder: (context, index) {
        final suggestion = _suggestions[index];
        return ListTile(
          leading: const Icon(Icons.search, size: 20),
          title: Text(
            suggestion,
            style: const TextStyle(fontSize: 14),
          ),
          onTap: () => _onSuggestionSelected(suggestion),
          dense: true,
        );
      },
    );
  }

  Widget _buildHistoryList() {
    final searchState = ref.watch(searchProvider);
    final history = searchState.searchHistory;
    
    if (history.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Text(
          'No search history',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              const Icon(Icons.history, size: 16),
              const SizedBox(width: 8),
              const Text(
                'Recent searches',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: () {
                  // TODO: Clear search history
                },
                child: const Text('Clear'),
              ),
            ],
          ),
        ),
        ListView.builder(
          shrinkWrap: true,
          itemCount: history.take(5).length,
          itemBuilder: (context, index) {
            final historyItem = history[index];
            return ListTile(
              leading: const Icon(Icons.history, size: 20),
              title: Text(
                historyItem.query,
                style: const TextStyle(fontSize: 14),
              ),
              subtitle: Text(
                '${historyItem.type.name} • ${historyItem.resultCount} results',
                style: const TextStyle(fontSize: 12),
              ),
              onTap: () => _onHistoryItemSelected(historyItem),
              dense: true,
            );
          },
        ),
      ],
    );
  }
}

/// Advanced filter dialog for search filtering
class AdvancedFilterDialog extends ConsumerStatefulWidget {
  const AdvancedFilterDialog({super.key});

  @override
  ConsumerState<AdvancedFilterDialog> createState() => _AdvancedFilterDialogState();
}

class _AdvancedFilterDialogState extends ConsumerState<AdvancedFilterDialog> {
  DateTimeRange? _selectedDateRange;
  RangeValues _priceRange = const RangeValues(0, 1000);
  List<String> _selectedCategories = [];
  String? _selectedLocation;
  bool? _isActive;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Advanced Filters'),
      content: SizedBox(
        width: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Date range picker
            ListTile(
              leading: const Icon(Icons.calendar_today),
              title: const Text('Date Range'),
              subtitle: Text(
                _selectedDateRange != null
                    ? '${_selectedDateRange!.start.toString().substring(0, 10)} - ${_selectedDateRange!.end.toString().substring(0, 10)}'
                    : 'Select date range',
              ),
              onTap: _selectDateRange,
            ),
            
            // Price range slider
            ListTile(
              leading: const Icon(Icons.attach_money),
              title: const Text('Price Range'),
              subtitle: Text('\$${_priceRange.start.round()} - \$${_priceRange.end.round()}'),
            ),
            RangeSlider(
              values: _priceRange,
              min: 0,
              max: 1000,
              divisions: 100,
              labels: RangeLabels(
                '\$${_priceRange.start.round()}',
                '\$${_priceRange.end.round()}',
              ),
              onChanged: (values) {
                setState(() {
                  _priceRange = values;
                });
              },
            ),
            
            // Location filter
            ListTile(
              leading: const Icon(Icons.location_on),
              title: const Text('Location'),
              subtitle: Text(_selectedLocation ?? 'Any location'),
              onTap: _selectLocation,
            ),
            
            // Active status filter
            ListTile(
              leading: const Icon(Icons.check_circle),
              title: const Text('Status'),
              subtitle: Text(_getStatusText()),
              onTap: _selectStatus,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: _clearFilters,
          child: const Text('Clear'),
        ),
        ElevatedButton(
          onPressed: _applyFilters,
          child: const Text('Apply'),
        ),
      ],
    );
  }

  void _selectDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: _selectedDateRange,
    );
    
    if (picked != null) {
      setState(() {
        _selectedDateRange = picked;
      });
    }
  }

  void _selectLocation() {
    // TODO: Implement location selection
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Location'),
        content: const Text('Location selection not implemented yet'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _selectStatus() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Status'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('Any'),
              onTap: () {
                setState(() => _isActive = null);
                Navigator.of(context).pop();
              },
            ),
            ListTile(
              title: const Text('Active'),
              onTap: () {
                setState(() => _isActive = true);
                Navigator.of(context).pop();
              },
            ),
            ListTile(
              title: const Text('Inactive'),
              onTap: () {
                setState(() => _isActive = false);
                Navigator.of(context).pop();
              },
            ),
          ],
        ),
      ),
    );
  }

  String _getStatusText() {
    if (_isActive == null) return 'Any status';
    return _isActive! ? 'Active' : 'Inactive';
  }

  void _clearFilters() {
    setState(() {
      _selectedDateRange = null;
      _priceRange = const RangeValues(0, 1000);
      _selectedCategories = [];
      _selectedLocation = null;
      _isActive = null;
    });
  }

  void _applyFilters() {
    final filters = models.FilterCriteria(
      dateRange: _selectedDateRange != null
          ? models.DateTimeRange(
              start: _selectedDateRange!.start,
              end: _selectedDateRange!.end,
            )
          : null,
      priceRange: models.PriceRange(
        min: _priceRange.start,
        max: _priceRange.end,
      ),
      location: _selectedLocation,
      isActive: _isActive,
    );
    
    ref.read(searchProvider).applyFilters(filters);
    Navigator.of(context).pop();
  }
}
