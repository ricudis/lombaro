# Lombaro Development Guide

## 🎯 **Getting Started**

### **Prerequisites**
- Flutter SDK 3.24.4+
- Dart SDK 3.5.4+
- macOS (for desktop development)
- Android Studio / VS Code with Flutter extensions

### **Setup Instructions**
```bash
# Clone the repository
git clone <repository-url>
cd lombaro

# Install dependencies
flutter pub get

# Run the application
flutter run

# Run tests
flutter test

# Generate code (if needed)
flutter packages pub run build_runner build
```

## 📊 **Current Status**

### **✅ Implemented Features**
- **Pub Management**: Complete CRUD operations with image support
- **Hostess Management**: Assignment system with bidirectional relationships
- **Visit Tracking**: Start, manage, and end visits with real-time duration
- **Order Management**: Food, drink, and service orders with item categories
- **Bill Calculation**: Real-time totals including hostess costs and tips
- **Search Functionality**: Working search bars for pubs, hostesses, and visits
- **Data Persistence**: Local storage with SharedPreferences
- **UI/UX**: Material Design 3 with indigo theme
- **Testing**: Comprehensive test suite (191 tests, 30.4% coverage)

### **🔄 Recent Updates (December 2024)**
- **Search Implementation**: Replaced broken global search with working context-aware search
- **Code Quality**: Fixed formatting, linting issues, and deprecated method usage
- **Testing**: All tests passing with improved coverage
- **Performance**: Optimized list rendering and state management

### **📈 Technical Metrics**
- **Codebase**: 7,674 lines of Dart code
- **Test Coverage**: 30.4% (191 tests)
- **Architecture**: Riverpod state management with dependency injection
- **Platform Support**: macOS desktop (primary), cross-platform compatible

## 🏗 **Development Guidelines**

### **Code Style & Architecture**

#### **Naming Conventions**
- Use **hostess** terminology throughout (not waitress)
- Use **camelCase** for variables and methods
- Use **PascalCase** for classes and widgets
- Use **snake_case** for file names
- Use **UPPER_CASE** for constants

#### **State Management**
- Use **Riverpod pattern** with `AppProvider` as the main state manager
- Keep business logic in providers, not in widgets
- Use `Consumer<AppProvider>` for reactive UI updates
- Use `context.read<AppProvider>()` for one-time provider access

#### **Widget Structure**
- Prefer **StatelessWidget** over StatefulWidget when possible
- Use **const constructors** for widgets that don't change
- Extract reusable widgets into separate files
- Use proper widget composition and avoid deep nesting

### **Error Handling**
- Always provide user feedback for errors using `ScaffoldMessenger`
- Use try-catch blocks for async operations
- Validate form inputs with proper error messages
- Handle edge cases gracefully (empty lists, null values)
- Use `orElse` parameters in `firstWhere` calls for functional error handling

### **Testing Guidelines**

#### **Test Structure & Organization**
- **Test Directory**: `test/` with subdirectories for different test types
- **Model Tests**: `test/models/` - Test data models, serialization, validation (103 tests)
- **Provider Tests**: `test/providers/` - Test business logic and state management (23 tests)
- **Widget Tests**: `test/widgets/` - Test UI components and interactions (19 tests)
- **Integration Tests**: `test/integration/` - Test end-to-end workflows (8 tests)

#### **Testing Patterns**
```dart
// Model Tests
test('should create hostess with required fields', () {
  const hostess = Hostess(
    id: 'test-id',
    name: 'Test Hostess',
    contact: 'test@example.com',
    pubIds: ['pub1', 'pub2'],
  );
  expect(hostess.id, equals('test-id'));
  expect(hostess.name, equals('Test Hostess'));
});

// Provider Tests
test('should add pub correctly', () async {
  final provider = container.read(appProvider);
  final pub = Pub.create(name: 'Test Pub', address: 'Test Address');
  
  await provider.addPub(pub);
  
  expect(provider.pubs, contains(pub));
  expect(provider.pubs.length, equals(1));
});
```

#### **Running Tests**
```bash
# Run all tests
flutter test

# Run specific test categories
flutter test test/models/
flutter test test/providers/
flutter test test/widgets/
flutter test test/integration/

# Run with coverage
flutter test --coverage
```

### **Git Workflow**

#### **Commit Conventions**
- Use descriptive commit messages
- Follow conventional commit format: `type(scope): description`
- Keep commits focused and atomic
- Write meaningful pull request descriptions

#### **Branch Strategy**
- `main`: Production-ready code
- `develop`: Integration branch for features
- `feature/*`: Individual feature development
- `hotfix/*`: Critical bug fixes

## 🎨 **UI/UX Development**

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

## 🔧 **Business Logic Implementation**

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

## 📱 **Platform Support**

### **macOS Desktop (Primary)**
- **Build Command**: `flutter build macos`
- **Dependencies**: macOS 10.14+ required
- **Features**: Full feature set with desktop optimizations

### **Cross-Platform Compatibility**
- **Android**: Basic support (not primary focus)
- **iOS**: Basic support (not primary focus)
- **Web**: Not currently supported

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

## 🚀 **Deployment**

### **macOS Desktop Build**
```bash
# Build for macOS
flutter build macos

# Create DMG installer (optional)
# Requires additional tools and configuration
```

### **Release Process**
1. **Version Update**: Update version in `pubspec.yaml`
2. **Testing**: Run full test suite
3. **Build**: Create production build
4. **Documentation**: Update release notes
5. **Deploy**: Distribute to users

## 📝 **Documentation Standards**

### **Code Documentation**
- Add documentation comments for public APIs
- Include usage examples for complex methods
- Document business logic and assumptions
- Keep documentation up to date with code changes

### **Commit Documentation**
- Write clear, descriptive commit messages
- Include context for complex changes
- Reference related issues or features
- Document breaking changes clearly

## 🔍 **Debugging & Troubleshooting**

### **Common Issues**
- **State Management**: Ensure proper provider usage and disposal
- **Memory Leaks**: Check for proper disposal of controllers and listeners
- **Performance**: Monitor widget rebuilds and optimize as needed
- **Testing**: Use TestUtils for consistent test setup

### **Debug Tools**
- **Flutter Inspector**: Widget tree inspection
- **Performance Profiler**: Performance analysis
- **Debug Console**: Logging and error tracking
- **Test Coverage**: Identify untested code

## 📊 **Monitoring & Analytics**

### **Performance Monitoring**
- **App Launch Time**: Target < 2 seconds
- **Search Response Time**: Target < 500ms
- **Memory Usage**: Monitor for leaks
- **Widget Rebuilds**: Optimize unnecessary rebuilds

### **Quality Metrics**
- **Test Coverage**: Maintain 80%+ for critical code
- **Code Quality**: Follow linting rules
- **Performance**: Regular performance testing
- **User Feedback**: Monitor user satisfaction

---

**Last Updated**: December 2024  
**Version**: 1.0.0  
**Maintainer**: Development Team
