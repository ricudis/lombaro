# Lombaro Architecture Documentation

## 🎯 **Project Overview**

Lombaro is a Flutter application for managing pub visits, orders, and bills with hostess assignment tracking. The application uses modern Flutter architecture patterns with Riverpod for state management and follows Material Design 3 principles.

## 🏗 **System Architecture**

### **High-Level Architecture**
```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   UI Layer      │    │  Business Logic │    │  Data Layer     │
│                 │    │                 │    │                 │
│ • Screens       │◄──►│ • Providers     │◄──►│ • Services      │
│ • Widgets       │    │ • Models        │    │ • SharedPrefs   │
│ • Dialogs       │    │ • Business      │    │ • File Storage  │
└─────────────────┘    │   Logic         │    └─────────────────┘
                       └─────────────────┘
```

### **Technology Stack**
- **Framework**: Flutter 3.24.4+
- **Language**: Dart 3.5.4+
- **State Management**: Riverpod 2.6.1
- **UI Framework**: Material Design 3
- **Data Persistence**: SharedPreferences
- **Testing**: Flutter Test + Riverpod Test
- **Platform**: macOS (primary), cross-platform compatible

## 📊 **Current Codebase Metrics**

- **Total Lines**: 7,674 lines of Dart code
- **Files**: 20+ core files
- **Test Coverage**: 30.4% (191 tests)
- **Architecture**: Clean separation of concerns
- **Dependencies**: 15+ production dependencies

## 🗂 **Directory Structure**

```
lib/
├── models/           # Data models and business entities
├── providers/        # State management with Riverpod
├── screens/          # UI screens and navigation
├── widgets/          # Reusable UI components
├── services/         # Business logic and data operations
├── utils/           # Utility functions and helpers
└── main.dart        # Application entry point

test/
├── models/          # Model unit tests
├── providers/       # Provider and business logic tests
├── widgets/         # Widget tests
├── integration/     # End-to-end workflow tests
├── utils/           # Test utilities and helpers
└── mocks/           # Mock implementations
```

## 🎯 **Core Components**

### **1. Data Models (`lib/models/`)**

#### **Pub Model**
```dart
class Pub {
  final String id;
  final String name;
  final String address;
  final double hourlyRate;
  final double minuteRate; // Calculated as hourlyRate / 60.0
  final double drinkPrice;
  final List<String> hostessIds; // Bidirectional relationship
  final List<MenuItem> menuItems;
  final double totalSpent;
  final String? imagePath;
  
  // Business logic methods
  double calculateServiceCost(Duration duration);
}
```

#### **Hostess Model**
```dart
class Hostess {
  final String id;
  final String name;
  final String contact;
  final List<String> pubIds; // Pubs where this hostess works
  final String? imagePath;
}
```

#### **Visit Model**
```dart
class Visit {
  final String id;
  final String pubId;
  final DateTime startTime;
  final DateTime? endTime;
  final List<Order> orders;
  final double tip;
  final bool isActive;
  
  // Business logic methods
  double calculateHostessCost(Pub pub);
  double calculateTotalBill(Pub pub);
  Duration getHostessDuration(String hostessId);
  List<String> get allHostessIds;
}
```

#### **Order & OrderItem Models**
```dart
class Order {
  final String id;
  final String hostessId; // Only for service orders
  final List<OrderItem> items;
  final DateTime timestamp;
}

class OrderItem {
  final String id;
  final String menuItemId;
  final int quantity;
  final double price;
  final ItemCategory category; // drink, food, hostessTime
}
```

### **2. State Management (`lib/providers/`)**

#### **AppProvider (Main State Manager)**
```dart
class AppProvider extends ChangeNotifier {
  // Data collections
  List<Pub> _pubs = [];
  List<Hostess> _hostesses = [];
  List<Visit> _visits = [];
  Visit? _activeVisit;
  
  // Business logic methods
  Future<void> addPub(Pub pub);
  Future<void> addHostess(Hostess hostess);
  Future<void> startVisit(String pubId);
  Future<void> endVisit();
  Future<void> addOrder(Order order);
  
  // Data analysis methods
  double getTotalSpentAtPub(String pubId);
  List<Visit> getVisitsForPub(String pubId);
  List<Hostess> getHostessesForPub(String pubId);
}
```

#### **SearchProvider (Search Functionality)**
```dart
class SearchProvider extends ChangeNotifier {
  List<SearchResult> _searchResults = [];
  List<SearchHistoryItem> _searchHistory = [];
  bool _isLoading = false;
  
  Future<void> search(String query, SearchType type);
  Future<List<String>> getSuggestions(String partialQuery);
  Future<void> applyFilters(FilterCriteria criteria);
}
```

### **3. Services (`lib/services/`)**

#### **DataService (Data Persistence)**
```dart
class DataService {
  Future<void> saveData(AppData data);
  Future<AppData> loadData();
  Future<void> resetToDefaultData();
  Future<void> exportData();
  Future<void> importData(String jsonData);
}
```

#### **SearchService (Search Operations)**
```dart
class SearchService {
  Future<List<SearchResult>> search(String query, SearchType type);
  Future<List<SearchResult>> filter(FilterCriteria criteria);
  Future<List<String>> getSuggestions(String partialQuery);
  double calculateRelevance(String query, String target);
}
```

#### **HostessPriceService (Business Logic)**
```dart
class HostessPriceService {
  double calculateServiceCost(Duration duration, double hourlyRate);
  double calculateTieredServiceCost(Duration duration, TieredPricing pricing);
  double calculateTotalBill(Visit visit, Pub pub);
  Map<String, double> getIndividualHostessCosts(Visit visit, Pub pub);
}
```

### **4. UI Components (`lib/screens/` & `lib/widgets/`)**

#### **Main Screens**
- **HomeScreen**: Pub list with search and navigation
- **PubDetailScreen**: Pub information with hostess management
- **ActiveVisitScreen**: Visit management with orders and billing
- **HostessOverviewScreen**: All hostesses with search functionality
- **HostessDetailScreen**: Individual hostess details and history

#### **Key Widgets**
- **SearchBar**: Context-aware search functionality
- **PubFormDialog**: Pub creation and editing
- **AddHostessDialog**: Hostess management
- **AddOrderDialog**: Order creation with item selection
- **BillSummaryDialog**: Comprehensive bill breakdown

## 🔄 **Data Flow**

### **1. State Management Flow**
```
User Action → Widget → Provider → Service → Data Storage
     ↑                                    ↓
     └────────── UI Update ←──────────────┘
```

### **2. Search Flow**
```
User Input → SearchBar → SearchProvider → SearchService → Filtered Results
     ↑                                                      ↓
     └─────────── UI Update ←───────────────────────────────┘
```

### **3. Data Persistence Flow**
```
AppProvider → DataService → SharedPreferences → JSON Storage
     ↑                                    ↓
     └─────────── UI Update ←──────────────┘
```

## 🎨 **UI/UX Architecture**

### **Design System**
- **Framework**: Material Design 3
- **Color Scheme**: Indigo primary color
- **Typography**: Material Design type scale
- **Components**: Material 3 components with custom styling

### **Responsive Design**
- **Mobile-First**: Optimized for mobile devices
- **Tablet Support**: Responsive layouts for larger screens
- **Desktop**: macOS desktop application support

### **Accessibility**
- **Screen Reader**: Semantic labels and descriptions
- **High Contrast**: Support for high contrast mode
- **Text Scaling**: Dynamic text scaling support
- **Navigation**: Keyboard and gesture navigation

## 🔧 **Business Logic**

### **Hostess Assignment System**
- **Multiple Hostesses**: Multiple hostesses can be assigned to a single visit
- **Assignment Timing**: Track when each hostess was assigned and unassigned
- **Service Orders**: Only service orders are assigned to specific hostesses
- **Pub Pricing**: Hourly rates and drink prices are set at the pub level
- **Bidirectional Relationships**: Hostess-pub assignments maintained in both directions

### **Billing Logic**
- **Hostess Cost Calculation**: Total time allocated × Pub's minute rate
- **Time Tracking**: Multiple non-overlapping time intervals per visit
- **Aggregation**: Sum durations across all hostess time orders per hostess
- **Rate Display**: Per-minute rates for easier debugging and user understanding

### **Visit Lifecycle**
- **Active Visits**: Can be modified, orders added, hostesses assigned
- **Closed Visits**: Cannot be changed, serve as historical records
- **Single Active Visit**: Only one visit can be active at a time
- **Automatic End**: Visits can be ended manually or automatically

## 🧪 **Testing Architecture**

### **Test Structure**
- **Model Tests**: Data models, serialization, validation (103 tests)
- **Provider Tests**: Business logic and state management (23 tests)
- **Widget Tests**: UI components and interactions (19 tests)
- **Integration Tests**: End-to-end workflows (8 tests)

### **Testing Patterns**
- **Dependency Injection**: TestDataService for in-memory testing
- **TestUtils**: Helper utilities for consistent test setup
- **Mocking**: Mocktail for complex dependency mocking
- **Coverage Goals**: 80%+ coverage for critical business logic

## 🔒 **Security & Performance**

### **Data Security**
- **Local Storage**: All data stored locally on device
- **No Network**: No external data transmission
- **Input Validation**: Comprehensive form validation
- **Error Handling**: Graceful error handling and user feedback

### **Performance Optimization**
- **Lazy Loading**: Efficient list rendering for large datasets
- **Memory Management**: Proper disposal of controllers and listeners
- **Widget Optimization**: Const constructors and minimal rebuilds
- **State Management**: Efficient Riverpod provider usage

## 📈 **Scalability Considerations**

### **Current Limitations**
- **SharedPreferences**: Limited data size for large datasets
- **Single Device**: No cross-device synchronization
- **No Backup**: No automatic data backup capabilities
- **Performance**: May slow down with very large datasets

### **Future Scalability**
- **SQLite Migration**: For larger datasets and complex queries
- **Cloud Sync**: Cross-device synchronization
- **Offline-First**: Enhanced offline capabilities
- **Performance Monitoring**: Real-time performance tracking

## 🔗 **Dependencies**

### **Core Dependencies**
```yaml
flutter_riverpod: ^2.6.1          # State management
shared_preferences: ^2.2.2        # Data persistence
flutter_form_builder: ^10.1.0     # Form management
intl: ^0.20.2                     # Internationalization
uuid: ^4.3.3                      # Unique ID generation
```

### **Development Dependencies**
```yaml
riverpod_test: ^0.1.9             # Testing utilities
mocktail: ^1.0.3                  # Mocking framework
flutter_lints: ^6.0.0             # Code quality
build_runner: ^2.5.4              # Code generation
```

---

**Last Updated**: December 2024  
**Version**: 1.0.0  
**Maintainer**: Development Team
