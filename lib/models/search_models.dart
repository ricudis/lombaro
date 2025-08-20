/// Search and filtering models for the Lombaro application

import 'package:flutter/foundation.dart';

enum SearchType { pub, hostess, visit, order, all }

/// Represents a date range for filtering
class DateTimeRange {
  final DateTime start;
  final DateTime end;

  const DateTimeRange({
    required this.start,
    required this.end,
  });

  /// Check if a date falls within this range
  bool contains(DateTime date) {
    return date.isAfter(start.subtract(const Duration(days: 1))) &&
           date.isBefore(end.add(const Duration(days: 1)));
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is DateTimeRange &&
        other.start == start &&
        other.end == end;
  }

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() {
    return 'DateTimeRange(start: $start, end: $end)';
  }
}

/// Represents a search result with metadata
class SearchResult {
  final String id;
  final String title;
  final String subtitle;
  final String description;
  final SearchType type;
  final double relevance;
  final Map<String, dynamic> metadata;

  const SearchResult({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.type,
    required this.relevance,
    this.metadata = const {},
  });

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SearchResult &&
        other.id == id &&
        other.type == type;
  }

  @override
  int get hashCode => Object.hash(id, type);

  @override
  String toString() {
    return 'SearchResult(id: $id, title: $title, type: $type, relevance: $relevance)';
  }
}

/// Criteria for filtering search results
class FilterCriteria {
  final DateTimeRange? dateRange;
  final PriceRange? priceRange;
  final List<String>? categories;
  final List<String>? tags;
  final bool? isActive;
  final String? location;

  const FilterCriteria({
    this.dateRange,
    this.priceRange,
    this.categories,
    this.tags,
    this.isActive,
    this.location,
  });

  /// Check if any filters are applied
  bool get hasFilters {
    return dateRange != null ||
        priceRange != null ||
        (categories != null && categories!.isNotEmpty) ||
        (tags != null && tags!.isNotEmpty) ||
        isActive != null ||
        location != null;
  }

  /// Create a copy with updated values
  FilterCriteria copyWith({
    DateTimeRange? dateRange,
    PriceRange? priceRange,
    List<String>? categories,
    List<String>? tags,
    bool? isActive,
    String? location,
  }) {
    return FilterCriteria(
      dateRange: dateRange ?? this.dateRange,
      priceRange: priceRange ?? this.priceRange,
      categories: categories ?? this.categories,
      tags: tags ?? this.tags,
      isActive: isActive ?? this.isActive,
      location: location ?? this.location,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is FilterCriteria &&
        other.dateRange == dateRange &&
        other.priceRange == priceRange &&
        listEquals(other.categories, categories) &&
        listEquals(other.tags, tags) &&
        other.isActive == isActive &&
        other.location == location;
  }

  @override
  int get hashCode {
    return Object.hash(
      dateRange,
      priceRange,
      Object.hashAll(categories ?? []),
      Object.hashAll(tags ?? []),
      isActive,
      location,
    );
  }
}

/// Represents a price range for filtering
class PriceRange {
  final double min;
  final double max;

  const PriceRange({
    required this.min,
    required this.max,
  });

  /// Check if a price falls within this range
  bool contains(double price) {
    return price >= min && price <= max;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PriceRange &&
        other.min == min &&
        other.max == max;
  }

  @override
  int get hashCode => Object.hash(min, max);

  @override
  String toString() {
    return 'PriceRange(min: $min, max: $max)';
  }
}

/// Represents a search history item
class SearchHistoryItem {
  final String query;
  final SearchType type;
  final DateTime timestamp;
  final int resultCount;

  const SearchHistoryItem({
    required this.query,
    required this.type,
    required this.timestamp,
    required this.resultCount,
  });

  /// Create from JSON
  factory SearchHistoryItem.fromJson(Map<String, dynamic> json) {
    return SearchHistoryItem(
      query: json['query'] as String,
      type: SearchType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => SearchType.all,
      ),
      timestamp: DateTime.parse(json['timestamp'] as String),
      resultCount: json['resultCount'] as int,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'query': query,
      'type': type.name,
      'timestamp': timestamp.toIso8601String(),
      'resultCount': resultCount,
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SearchHistoryItem &&
        other.query == query &&
        other.type == type &&
        other.timestamp == timestamp;
  }

  @override
  int get hashCode => Object.hash(query, type, timestamp);

  @override
  String toString() {
    return 'SearchHistoryItem(query: $query, type: $type, timestamp: $timestamp)';
  }
}
