# Lombaro Test Suite

This directory contains comprehensive tests for the Lombaro Flutter application using Riverpod testing facilities.

## Test Structure

### Provider Tests (`providers/`)
- **`app_provider_simple_test.dart`**: Tests for the main AppProvider using Riverpod
  - Initialization tests
  - Pub management (add, update, delete, get hostesses)
  - Hostess management (add, update, remove from pub)
  - Visit management (start, end, add orders, add tips)
  - Hostess assignment (add/remove from visits)
  - Personal tips (add, get, calculate totals)
  - Menu items (add, update, delete)
  - Data analysis (visits per pub, total spent)

### Model Tests (`models/`)
- **`hostess_test.dart`**: Tests for the Hostess model
  - Creation with required and optional fields
  - Factory methods with default values
  - CopyWith functionality
  - JSON serialization/deserialization
  - Equality and hashCode consistency

### Widget Tests (`widgets/`)
- **`hostess_detail_screen_test.dart`**: Tests for the HostessDetailScreen widget
  - Display of hostess information
  - Pub assignments and counts
  - Visit history display
  - Personal tips display and totals
  - Edit functionality
  - Avatar display
  - Contact information handling

### Integration Tests (`integration/`)
- **`hostess_workflow_test.dart`**: End-to-end workflow tests
  - Complete hostess lifecycle
  - Multiple hostesses in same visit
  - Hostess removal and reassignment
  - Multiple visits with totals
  - Personal tips across multiple hostesses
  - Menu item management
  - Concurrent operations

## Running Tests

### Run All Tests
```bash
flutter test
```

### Run Specific Test Categories
```bash
# Provider tests only
flutter test test/providers/

# Model tests only
flutter test test/models/

# Widget tests only
flutter test test/widgets/

# Integration tests only
flutter test test/integration/
```

### Run Individual Test Files
```bash
# Run specific test file
flutter test test/providers/app_provider_simple_test.dart

# Run with verbose output
flutter test test/providers/app_provider_simple_test.dart --verbose
```

### Run Tests with Coverage
```bash
flutter test --coverage
```

## Test Dependencies

The tests use the following dependencies:
- `flutter_test`: Core Flutter testing framework
- `flutter_riverpod`: Riverpod testing utilities
- `mocktail`: Mocking library for creating test doubles

## Test Patterns

### Provider Testing
- Uses `ProviderContainer` for isolated testing
- Tests both synchronous and asynchronous operations
- Verifies state changes and side effects
- Tests error conditions and edge cases

### Widget Testing
- Uses `ProviderScope` to wrap widgets with Riverpod
- Tests UI interactions and state updates
- Verifies correct display of data from providers
- Tests dialog interactions and form validation

### Integration Testing
- Tests complete workflows from start to finish
- Verifies data consistency across operations
- Tests concurrent operations for thread safety
- Validates business logic and constraints

## Best Practices

1. **Test Organization**: Group related tests using `group()` blocks
2. **Descriptive Names**: Use clear, descriptive test names that explain what is being tested
3. **Setup/Teardown**: Use `setUp()` and `tearDown()` for common test preparation
4. **Isolation**: Each test should be independent and not rely on other tests
5. **Edge Cases**: Test boundary conditions and error scenarios
6. **Async Testing**: Properly handle asynchronous operations with `await`
7. **Mocking**: Use mocks for external dependencies to isolate unit tests

## Adding New Tests

When adding new tests:

1. **Follow the existing structure**: Place tests in appropriate directories
2. **Use consistent naming**: Follow the existing naming conventions
3. **Test both success and failure cases**: Ensure comprehensive coverage
4. **Update this README**: Document new test categories or patterns
5. **Run existing tests**: Ensure new tests don't break existing functionality

## Troubleshooting

### Common Issues

1. **Provider not found**: Ensure `ProviderScope` wraps test widgets
2. **Async operations**: Use `await` and `pumpAndSettle()` for async operations
3. **State persistence**: Use `ProviderContainer` for isolated testing
4. **Mock setup**: Ensure mocks are properly configured before use

### Debugging Tests

```bash
# Run with debug output
flutter test --verbose

# Run specific test with debugger
flutter test --start-paused test/providers/app_provider_simple_test.dart
```

## Coverage Goals

- **Provider Tests**: 90%+ coverage of business logic
- **Model Tests**: 100% coverage of data models
- **Widget Tests**: 80%+ coverage of UI interactions
- **Integration Tests**: 100% coverage of critical workflows

## Continuous Integration

Tests are automatically run in CI/CD pipelines to ensure:
- All tests pass before merging
- Code coverage is maintained
- No regressions are introduced
- Code quality standards are met
