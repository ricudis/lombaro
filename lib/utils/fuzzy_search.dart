/// Fuzzy search utilities for intelligent search functionality

import 'dart:math';

/// Fuzzy search implementation for finding relevant matches
class FuzzySearch {
  /// Calculate relevance score between query and target text
  /// 
  /// Returns a score between 0.0 and 1.0, where 1.0 is an exact match
  static double calculateRelevance(String query, String target) {
    if (query.isEmpty) return 0.0;
    if (target.isEmpty) return 0.0;
    
    final queryLower = query.toLowerCase().trim();
    final targetLower = target.toLowerCase().trim();
    
    // Exact match gets highest score
    if (targetLower == queryLower) {
      return 1.0;
    }
    
    // Contains exact query gets high score
    if (targetLower.contains(queryLower)) {
      return 0.9;
    }
    
    // Split into words for partial matching
    final queryWords = queryLower.split(RegExp(r'\s+')).where((word) => word.isNotEmpty).toList();
    final targetWords = targetLower.split(RegExp(r'\s+')).where((word) => word.isNotEmpty).toList();
    
    if (queryWords.isEmpty) return 0.0;
    
    double totalRelevance = 0.0;
    int matchedWords = 0;
    
    for (final queryWord in queryWords) {
      double bestWordRelevance = 0.0;
      
      for (final targetWord in targetWords) {
        // Exact word match
        if (targetWord == queryWord) {
          bestWordRelevance = 1.0;
          break;
        }
        
        // Word starts with query
        if (targetWord.startsWith(queryWord)) {
          bestWordRelevance = max(bestWordRelevance, 0.8);
        }
        
        // Word contains query
        if (targetWord.contains(queryWord)) {
          bestWordRelevance = max(bestWordRelevance, 0.6);
        }
        
        // Partial character matching (for typos)
        if (queryWord.length > 2 && targetWord.length > 2) {
          final similarity = _calculateWordSimilarity(queryWord, targetWord);
          bestWordRelevance = max(bestWordRelevance, similarity * 0.5);
        }
      }
      
      if (bestWordRelevance > 0.0) {
        totalRelevance += bestWordRelevance;
        matchedWords++;
      }
    }
    
    // Return average relevance, but boost for more matched words
    if (matchedWords == 0) return 0.0;
    
    final baseRelevance = totalRelevance / queryWords.length;
    final matchRatio = matchedWords / queryWords.length;
    
    return baseRelevance * (0.7 + 0.3 * matchRatio);
  }
  
  /// Calculate similarity between two words using character matching
  static double _calculateWordSimilarity(String word1, String word2) {
    if (word1.length < 3 || word2.length < 3) return 0.0;
    
    int matches = 0;
    int totalChars = max(word1.length, word2.length);
    
    // Count matching characters in order
    int i = 0, j = 0;
    while (i < word1.length && j < word2.length) {
      if (word1[i] == word2[j]) {
        matches++;
        i++;
        j++;
      } else if (word1.length > word2.length) {
        i++;
      } else {
        j++;
      }
    }
    
    return matches / totalChars;
  }
  
  /// Get search suggestions based on partial query
  static List<String> getSuggestions(String partialQuery, List<String> options) {
    if (partialQuery.isEmpty) return [];
    if (options.isEmpty) return [];
    
    final suggestions = <String>[];
    final partialLower = partialQuery.toLowerCase().trim();
    
    for (final option in options) {
      final optionLower = option.toLowerCase();
      
      // Exact prefix match
      if (optionLower.startsWith(partialLower)) {
        suggestions.add(option);
      }
      // Contains the partial query
      else if (optionLower.contains(partialLower)) {
        suggestions.add(option);
      }
      // Fuzzy match for longer queries
      else if (partialLower.length > 2) {
        final relevance = calculateRelevance(partialLower, optionLower);
        if (relevance > 0.3) {
          suggestions.add(option);
        }
      }
    }
    
    // Sort by relevance and limit results
    suggestions.sort((a, b) {
      final relevanceA = calculateRelevance(partialLower, a.toLowerCase());
      final relevanceB = calculateRelevance(partialLower, b.toLowerCase());
      return relevanceB.compareTo(relevanceA);
    });
    
    return suggestions.take(5).toList();
  }
  
  /// Search through a list of items with a query
  static List<T> searchItems<T>(
    List<T> items,
    String query,
    String Function(T) getSearchableText,
  ) {
    if (query.isEmpty) return items;
    if (items.isEmpty) return [];
    
    final results = <MapEntry<T, double>>[];
    
    for (final item in items) {
      final searchableText = getSearchableText(item);
      final relevance = calculateRelevance(query, searchableText);
      
      if (relevance > 0.0) {
        results.add(MapEntry(item, relevance));
      }
    }
    
    // Sort by relevance (highest first)
    results.sort((a, b) => b.value.compareTo(a.value));
    
    return results.map((entry) => entry.key).toList();
  }
  
  /// Filter items based on multiple criteria
  static List<T> filterItems<T>(
    List<T> items,
    bool Function(T) predicate,
  ) {
    return items.where(predicate).toList();
  }
}
