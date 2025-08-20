# Phase 1 Implementation Plans: Advanced Search & Filtering + Enhanced UI/UX

## 🎯 **Overview**

This document provides detailed technical specifications and implementation plans for the two highest-priority Phase 1 enhancements:
1. **Advanced Search & Filtering** - Comprehensive search capabilities across the application
2. **Enhanced UI/UX** - Modern, accessible, and responsive user interface improvements

## 🔍 **1. Advanced Search & Filtering Implementation Plan**

### **1.1 Current State Analysis**

**Existing Search Capabilities:**
- ❌ No search functionality in pub lists
- ❌ No search functionality in hostess lists
- ❌ No filtering by date, cost, or other criteria
- ❌ No search history or suggestions
- ❌ No fuzzy matching for typos

**User Pain Points:**
- Difficult to find specific pubs or hostesses in large lists
- No way to filter visits by date range
- No way to search through order history
- No way to find items by price range
- Time-consuming manual browsing

### **1.2 Technical Architecture**

#### **1.2.1 Search Service Architecture**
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

#### **1.2.2 Search Models**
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

### **1.3 Implementation Details**

#### **1.3.1 Search Widget Components**

**Global Search Bar:**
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

**Advanced Filter Dialog:**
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

**Search Results Widget:**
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

#### **1.3.2 Search Algorithms**

**Fuzzy Matching Implementation:**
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

#### **1.3.3 Search Integration**

**Provider Integration:**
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

### **1.4 UI Integration Points**

#### **1.4.1 Home Screen Integration**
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

#### **1.4.2 Hostess Overview Screen Integration**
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

### **1.5 Testing Strategy**

#### **1.5.1 Unit Tests**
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

#### **1.5.2 Widget Tests**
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

### **1.6 Implementation Timeline**

**Week 1:**
- [ ] Create search service architecture
- [ ] Implement basic search functionality
- [ ] Create search models and types
- [ ] Add fuzzy matching algorithm

**Week 2:**
- [ ] Build search UI components
- [ ] Implement advanced filtering
- [ ] Add search history functionality
- [ ] Create search suggestions

**Week 3:**
- [ ] Integrate search into existing screens
- [ ] Add search analytics
- [ ] Performance optimization
- [ ] Comprehensive testing

---

## 🎨 **2. Enhanced UI/UX Implementation Plan**

### **2.1 Current State Analysis**

**Existing UI/UX:**
- ✅ Material Design 3 implementation
- ✅ Indigo color scheme
- ✅ Responsive layouts
- ❌ No dark mode support
- ❌ Limited accessibility features
- ❌ No custom themes
- ❌ Basic animations
- ❌ No haptic feedback
- ❌ Limited gesture support

**User Experience Gaps:**
- No dark mode for low-light environments
- Limited accessibility for users with disabilities
- No tablet-optimized layouts
- Basic animations and transitions
- No haptic feedback for interactions
- Limited gesture navigation

### **2.2 Technical Architecture**

#### **2.2.1 Theme Management System**
```dart
// lib/services/theme_service.dart
class ThemeService extends ChangeNotifier {
  static const String _themeKey = 'selected_theme';
  static const String _colorSchemeKey = 'selected_color_scheme';
  
  ThemeMode _themeMode = ThemeMode.system;
  ColorScheme _colorScheme = ColorScheme.fromSeed(seedColor: Colors.indigo);
  bool _useHapticFeedback = true;
  bool _useAnimations = true;
  
  ThemeMode get themeMode => _themeMode;
  ColorScheme get colorScheme => _colorScheme;
  bool get useHapticFeedback => _useHapticFeedback;
  bool get useAnimations => _useAnimations;
  
  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    await _saveThemeMode();
    notifyListeners();
  }
  
  Future<void> setColorScheme(ColorScheme scheme) async {
    _colorScheme = scheme;
    await _saveColorScheme();
    notifyListeners();
  }
  
  ThemeData getLightTheme() {
    return ThemeData(
      useMaterial3: true,
      colorScheme: _colorScheme,
      brightness: Brightness.light,
      // Custom theme configurations
    );
  }
  
  ThemeData getDarkTheme() {
    return ThemeData(
      useMaterial3: true,
      colorScheme: _colorScheme.copyWith(brightness: Brightness.dark),
      brightness: Brightness.dark,
      // Custom dark theme configurations
    );
  }
}
```

#### **2.2.2 Accessibility Service**
```dart
// lib/services/accessibility_service.dart
class AccessibilityService extends ChangeNotifier {
  bool _isScreenReaderEnabled = false;
  bool _isHighContrastEnabled = false;
  double _textScaleFactor = 1.0;
  bool _isReducedMotionEnabled = false;
  
  bool get isScreenReaderEnabled => _isScreenReaderEnabled;
  bool get isHighContrastEnabled => _isHighContrastEnabled;
  double get textScaleFactor => _textScaleFactor;
  bool get isReducedMotionEnabled => _isReducedMotionEnabled;
  
  void updateAccessibilitySettings() {
    // Listen to system accessibility settings
    final mediaQuery = MediaQuery.of(context);
    _isScreenReaderEnabled = mediaQuery.accessibleNavigation;
    _textScaleFactor = mediaQuery.textScaleFactor;
    _isReducedMotionEnabled = mediaQuery.platformBrightness == Brightness.dark;
    notifyListeners();
  }
  
  String getAccessibleLabel(String text) {
    if (_isScreenReaderEnabled) {
      return text;
    }
    return '';
  }
  
  Duration getAnimationDuration() {
    return _isReducedMotionEnabled 
        ? Duration.zero 
        : Duration(milliseconds: 300);
  }
}
```

#### **2.2.3 Haptic Feedback Service**
```dart
// lib/services/haptic_service.dart
class HapticService {
  static Future<void> lightImpact() async {
    if (await HapticFeedback.canVibrate()) {
      await HapticFeedback.lightImpact();
    }
  }
  
  static Future<void> mediumImpact() async {
    if (await HapticFeedback.canVibrate()) {
      await HapticFeedback.mediumImpact();
    }
  }
  
  static Future<void> heavyImpact() async {
    if (await HapticFeedback.canVibrate()) {
      await HapticFeedback.heavyImpact();
    }
  }
  
  static Future<void> selectionChanged() async {
    if (await HapticFeedback.canVibrate()) {
      await HapticFeedback.selectionChanged();
    }
  }
}
```

### **2.3 Implementation Details**

#### **2.3.1 Dark Mode Implementation**

**Theme Configuration:**
```dart
// lib/theme/app_theme.dart
class AppTheme {
  static ThemeData getLightTheme(ColorScheme colorScheme) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      brightness: Brightness.light,
      
      // App Bar Theme
      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        elevation: 2,
        centerTitle: true,
      ),
      
      // Card Theme
      cardTheme: CardTheme(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      
      // Elevated Button Theme
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        ),
      ),
      
      // Floating Action Button Theme
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        elevation: 6,
      ),
      
      // Input Decoration Theme
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        filled: true,
        fillColor: colorScheme.surface,
      ),
    );
  }
  
  static ThemeData getDarkTheme(ColorScheme colorScheme) {
    final darkColorScheme = colorScheme.copyWith(brightness: Brightness.dark);
    
    return ThemeData(
      useMaterial3: true,
      colorScheme: darkColorScheme,
      brightness: Brightness.dark,
      
      // App Bar Theme
      appBarTheme: AppBarTheme(
        backgroundColor: darkColorScheme.surface,
        foregroundColor: darkColorScheme.onSurface,
        elevation: 0,
        centerTitle: true,
      ),
      
      // Card Theme
      cardTheme: CardTheme(
        elevation: 1,
        color: darkColorScheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      
      // Elevated Button Theme
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: darkColorScheme.primary,
          foregroundColor: darkColorScheme.onPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        ),
      ),
      
      // Floating Action Button Theme
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: darkColorScheme.primary,
        foregroundColor: darkColorScheme.onPrimary,
        elevation: 6,
      ),
      
      // Input Decoration Theme
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        filled: true,
        fillColor: darkColorScheme.surface,
      ),
    );
  }
}
```

**Theme Toggle Widget:**
```dart
// lib/widgets/theme_toggle_widget.dart
class ThemeToggleWidget extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeService = ref.watch(themeServiceProvider);
    
    return PopupMenuButton<ThemeMode>(
      icon: Icon(Icons.brightness_6),
      onSelected: (ThemeMode mode) {
        themeService.setThemeMode(mode);
        HapticService.selectionChanged();
      },
      itemBuilder: (context) => [
        PopupMenuItem(
          value: ThemeMode.system,
          child: Row(
            children: [
              Icon(Icons.settings_system_daydream),
              SizedBox(width: 8),
              Text('System'),
            ],
          ),
        ),
        PopupMenuItem(
          value: ThemeMode.light,
          child: Row(
            children: [
              Icon(Icons.wb_sunny),
              SizedBox(width: 8),
              Text('Light'),
            ],
          ),
        ),
        PopupMenuItem(
          value: ThemeMode.dark,
          child: Row(
            children: [
              Icon(Icons.nightlight_round),
              SizedBox(width: 8),
              Text('Dark'),
            ],
          ),
        ),
      ],
    );
  }
}
```

#### **2.3.2 Enhanced Animations**

**Custom Page Transitions:**
```dart
// lib/utils/page_transitions.dart
class CustomPageRoute<T> extends PageRouteBuilder<T> {
  final Widget child;
  final RouteSettings? settings;
  
  CustomPageRoute({
    required this.child,
    this.settings,
  }) : super(
    pageBuilder: (context, animation, secondaryAnimation) => child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      const begin = Offset(1.0, 0.0);
      const end = Offset.zero;
      const curve = Curves.easeInOut;
      
      var tween = Tween(begin: begin, end: end).chain(
        CurveTween(curve: curve),
      );
      
      return SlideTransition(
        position: animation.drive(tween),
        child: child,
      );
    },
    settings: settings,
  );
}

class FadePageRoute<T> extends PageRouteBuilder<T> {
  final Widget child;
  final RouteSettings? settings;
  
  FadePageRoute({
    required this.child,
    this.settings,
  }) : super(
    pageBuilder: (context, animation, secondaryAnimation) => child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return FadeTransition(
        opacity: animation,
        child: child,
      );
    },
    settings: settings,
  );
}
```

**Animated Widgets:**
```dart
// lib/widgets/animated_card.dart
class AnimatedCard extends StatefulWidget {
  final Widget child;
  final Duration duration;
  final Curve curve;
  
  const AnimatedCard({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 300),
    this.curve = Curves.easeInOut,
  });
  
  @override
  State<AnimatedCard> createState() => _AnimatedCardState();
}

class _AnimatedCardState extends State<AnimatedCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _opacityAnimation;
  
  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.duration,
      vsync: this,
    );
    
    _scaleAnimation = Tween<double>(
      begin: 0.8,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: widget.curve,
    ));
    
    _opacityAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: widget.curve,
    ));
    
    _controller.forward();
  }
  
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Opacity(
            opacity: _opacityAnimation.value,
            child: widget.child,
          ),
        );
      },
    );
  }
}
```

#### **2.3.3 Accessibility Improvements**

**Accessible Widgets:**
```dart
// lib/widgets/accessible_button.dart
class AccessibleButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Widget child;
  final String? tooltip;
  final String? semanticsLabel;
  
  const AccessibleButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.tooltip,
    this.semanticsLabel,
  });
  
  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticsLabel,
      button: true,
      child: Tooltip(
        message: tooltip ?? '',
        child: ElevatedButton(
          onPressed: () {
            HapticService.lightImpact();
            onPressed?.call();
          },
          child: child,
        ),
      ),
    );
  }
}

// lib/widgets/accessible_text_field.dart
class AccessibleTextField extends StatelessWidget {
  final String label;
  final String? hint;
  final String? helperText;
  final String? errorText;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final FormFieldValidator<String>? validator;
  
  const AccessibleTextField({
    super.key,
    required this.label,
    this.hint,
    this.helperText,
    this.errorText,
    this.controller,
    this.onChanged,
    this.validator,
  });
  
  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      hint: hint,
      value: controller?.text,
      textField: true,
      child: TextFormField(
        controller: controller,
        onChanged: onChanged,
        validator: validator,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          helperText: helperText,
          errorText: errorText,
        ),
      ),
    );
  }
}
```

#### **2.3.4 Responsive Design**

**Responsive Layout Widgets:**
```dart
// lib/widgets/responsive_layout.dart
class ResponsiveLayout extends StatelessWidget {
  final Widget mobile;
  final Widget? tablet;
  final Widget? desktop;
  
  const ResponsiveLayout({
    super.key,
    required this.mobile,
    this.tablet,
    this.desktop,
  });
  
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 1200) {
          return desktop ?? tablet ?? mobile;
        } else if (constraints.maxWidth >= 800) {
          return tablet ?? mobile;
        } else {
          return mobile;
        }
      },
    );
  }
}

// lib/widgets/responsive_grid.dart
class ResponsiveGrid extends StatelessWidget {
  final List<Widget> children;
  final double spacing;
  final double runSpacing;
  
  const ResponsiveGrid({
    super.key,
    required this.children,
    this.spacing = 16.0,
    this.runSpacing = 16.0,
  });
  
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        int crossAxisCount;
        
        if (constraints.maxWidth >= 1200) {
          crossAxisCount = 4; // Desktop
        } else if (constraints.maxWidth >= 800) {
          crossAxisCount = 3; // Tablet
        } else if (constraints.maxWidth >= 600) {
          crossAxisCount = 2; // Large mobile
        } else {
          crossAxisCount = 1; // Small mobile
        }
        
        return GridView.builder(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: spacing,
            mainAxisSpacing: runSpacing,
            childAspectRatio: 1.2,
          ),
          itemCount: children.length,
          itemBuilder: (context, index) => children[index],
        );
      },
    );
  }
}
```

### **2.4 UI Integration Points**

#### **2.4.1 Main App Integration**
```dart
// lib/main.dart - Updated
class LombaroApp extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeService = ref.watch(themeServiceProvider);
    final accessibilityService = ref.watch(accessibilityServiceProvider);
    
    return MaterialApp(
      title: 'Lombaro - Pub Bill Manager',
      themeMode: themeService.themeMode,
      theme: AppTheme.getLightTheme(themeService.colorScheme),
      darkTheme: AppTheme.getDarkTheme(themeService.colorScheme),
      
      // Accessibility
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaleFactor: accessibilityService.textScaleFactor,
            accessibleNavigation: accessibilityService.isScreenReaderEnabled,
          ),
          child: child!,
        );
      },
      
      home: const HomeScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
```

#### **2.4.2 Enhanced Home Screen**
```dart
// lib/screens/home_screen.dart - Updated
class HomeScreen extends ConsumerStatefulWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lombaro - Pub Bill Manager'),
        actions: [
          ThemeToggleWidget(),
          IconButton(
            icon: const Icon(Icons.people),
            onPressed: () => _navigateToHostesses(context),
            tooltip: 'Manage Hostesses',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => _resetToDefaultData(context),
            tooltip: 'Reset to Default Data',
          ),
        ],
      ),
      body: ResponsiveLayout(
        mobile: _buildMobileLayout(),
        tablet: _buildTabletLayout(),
        desktop: _buildDesktopLayout(),
      ),
      floatingActionButton: AnimatedCard(
        child: FloatingActionButton(
          onPressed: () => _showAddPubDialog(context),
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
  
  Widget _buildMobileLayout() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: provider.pubs.length,
      itemBuilder: (context, index) {
        final pub = provider.pubs[index];
        return AnimatedCard(
          child: _buildPubCard(context, pub, provider),
        );
      },
    );
  }
  
  Widget _buildTabletLayout() {
    return ResponsiveGrid(
      children: provider.pubs.map((pub) {
        return AnimatedCard(
          child: _buildPubCard(context, pub, provider),
        );
      }).toList(),
    );
  }
  
  Widget _buildDesktopLayout() {
    return Row(
      children: [
        // Sidebar navigation
        NavigationRail(
          selectedIndex: 0,
          onDestinationSelected: (index) {
            // Handle navigation
          },
          destinations: const [
            NavigationRailDestination(
              icon: Icon(Icons.home),
              label: Text('Home'),
            ),
            NavigationRailDestination(
              icon: Icon(Icons.people),
              label: Text('Hostesses'),
            ),
            NavigationRailDestination(
              icon: Icon(Icons.history),
              label: Text('History'),
            ),
          ],
        ),
        
        // Main content
        Expanded(
          child: ResponsiveGrid(
            children: provider.pubs.map((pub) {
              return AnimatedCard(
                child: _buildPubCard(context, pub, provider),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}
```

### **2.5 Testing Strategy**

#### **2.5.1 Theme Tests**
```dart
// test/services/theme_service_test.dart
void main() {
  group('ThemeService Tests', () {
    test('should switch between light and dark themes', () async {
      // Test implementation
    });
    
    test('should save and restore theme preferences', () async {
      // Test implementation
    });
    
    test('should generate correct color schemes', () async {
      // Test implementation
    });
  });
}
```

#### **2.5.2 Accessibility Tests**
```dart
// test/services/accessibility_service_test.dart
void main() {
  group('AccessibilityService Tests', () {
    test('should detect screen reader status', () {
      // Test implementation
    });
    
    test('should handle text scaling', () {
      // Test implementation
    });
    
    test('should respect reduced motion preferences', () {
      // Test implementation
    });
  });
}
```

#### **2.5.3 Widget Tests**
```dart
// test/widgets/theme_toggle_widget_test.dart
void main() {
  group('ThemeToggleWidget Tests', () {
    testWidgets('should show theme options', (WidgetTester tester) async {
      // Test implementation
    });
    
    testWidgets('should change theme when option selected', (WidgetTester tester) async {
      // Test implementation
    });
  });
}
```

### **2.6 Implementation Timeline**

**Week 1:**
- [ ] Create theme management system
- [ ] Implement dark mode support
- [ ] Add accessibility service
- [ ] Create haptic feedback service

**Week 2:**
- [ ] Build enhanced UI components
- [ ] Implement responsive layouts
- [ ] Add custom animations
- [ ] Create accessible widgets

**Week 3:**
- [ ] Integrate enhancements into existing screens
- [ ] Add theme toggle functionality
- [ ] Implement gesture support
- [ ] Comprehensive testing and optimization

---

## 📊 **Success Metrics**

### **Search & Filtering Metrics**
- [ ] Search results appear in < 500ms
- [ ] 80% of users can find items within 3 search attempts
- [ ] Filter accuracy > 95%
- [ ] Search history retention > 90%

### **UI/UX Metrics**
- [ ] App launch time < 2 seconds
- [ ] Smooth animations (60fps)
- [ ] Accessibility score > 90%
- [ ] User satisfaction score > 4.5/5

### **Performance Metrics**
- [ ] Memory usage < 100MB
- [ ] Battery impact < 5%
- [ ] Crash rate < 0.1%
- [ ] Load time improvement > 40%

---

**Document Version**: 1.0  
**Last Updated**: December 2024  
**Next Review**: January 2025  
**Owner**: Development Team  
**Implementation Timeline**: 3 weeks
