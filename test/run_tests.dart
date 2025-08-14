import 'package:flutter_test/flutter_test.dart';

// Import all test files
import 'providers/app_provider_simple_test.dart' as provider_tests;
import 'models/hostess_test.dart' as model_tests;
import 'widgets/hostess_detail_screen_test.dart' as widget_tests;
import 'integration/hostess_workflow_test.dart' as integration_tests;

void main() {
  group('Lombaro Test Suite', () {
    group('Provider Tests', () {
      provider_tests.main();
    });

    group('Model Tests', () {
      model_tests.main();
    });

    group('Widget Tests', () {
      widget_tests.main();
    });

    group('Integration Tests', () {
      integration_tests.main();
    });
  });
}
