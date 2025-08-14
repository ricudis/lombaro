# Lombaro Test Suite - TODO

## 🚨 Critical Issues (High Priority)

### 1. Fix Provider Tests - DataService Coupling
**Status**: ❌ Blocked  
**Issue**: `LateInitializationError: Field '_prefs@...' has not been initialized` in DataService
**Files**: `test/providers/app_provider_*.dart`

**Solutions to Implement**:
- [ ] **Option A**: Dependency Injection
  - [ ] Create `DataServiceProvider` in Riverpod
  - [ ] Modify `AppProvider` to accept `DataService` as dependency
  - [ ] Update tests to inject mock `DataService`
- [ ] **Option B**: Proper Mocking Setup
  - [ ] Register fallback values for all custom types in Mocktail
  - [ ] Mock SharedPreferences initialization
  - [ ] Complete `test/providers/app_provider_mocked_test.dart`
- [ ] **Option C**: Separate DataService Testing
  - [ ] Test `DataService` independently
  - [ ] Create integration tests for AppProvider + DataService
  - [ ] Use real SharedPreferences in integration tests

**Next Action**: Choose and implement one solution approach

### 2. Fix Widget Tests - Provider Context
**Status**: ❌ Not Working  
**Issue**: Widget tests need proper provider setup
**Files**: `test/widgets/hostess_detail_screen_test.dart`

**Tasks**:
- [ ] Set up proper `ProviderScope` with test data
- [ ] Mock `DataService` for widget tests
- [ ] Add test data setup in `setUp()`
- [ ] Test dialog interactions
- [ ] Test form submissions
- [ ] Test navigation

## 📋 Missing Test Coverage (Medium Priority)

### 3. Model Tests - Complete Coverage
**Status**: ✅ Hostess tests complete  
**Missing**: Other model tests

**Tasks**:
- [ ] **Pub Model Tests** (`test/models/pub_test.dart`)
  - [ ] Factory methods (`create`, `copyWith`)
  - [ ] JSON serialization/deserialization
  - [ ] MenuItem management
  - [ ] Pricing logic
  - [ ] Validation rules
- [ ] **Visit Model Tests** (`test/models/visit_test.dart`)
  - [ ] Visit lifecycle (start, end, duration)
  - [ ] Hostess assignment management
  - [ ] Order management
  - [ ] Tip calculations
  - [ ] Status transitions
- [ ] **Order Model Tests** (`test/models/order_test.dart`)
  - [ ] Order creation and modification
  - [ ] OrderItem management
  - [ ] Total calculations
  - [ ] Hostess assignment
- [ ] **OrderItem Model Tests** (`test/models/order_item_test.dart`)
  - [ ] Item creation and pricing
  - [ ] Quantity management
  - [ ] Total calculations
- [ ] **PersonalTip Model Tests** (`test/models/personal_tip_test.dart`)
  - [ ] Tip creation and validation
  - [ ] Date handling
  - [ ] Amount calculations

### 4. Provider Tests - Complete Business Logic
**Status**: ❌ Blocked by DataService issue  
**Missing**: Once DataService coupling is fixed

**Tasks**:
- [ ] **Pub Management**
  - [ ] CRUD operations
  - [ ] Menu item management
  - [ ] Pricing updates
  - [ ] Validation rules
- [ ] **Hostess Management**
  - [ ] CRUD operations
  - [ ] Pub assignments
  - [ ] Contact management
  - [ ] Image handling
- [ ] **Visit Management**
  - [ ] Visit lifecycle
  - [ ] Hostess assignments
  - [ ] Order management
  - [ ] Tip calculations
  - [ ] Duration tracking
- [ ] **Order Management**
  - [ ] Order creation
  - [ ] Item management
  - [ ] Hostess assignments
  - [ ] Total calculations
- [ ] **Personal Tips**
  - [ ] Tip tracking
  - [ ] Date filtering
  - [ ] Total calculations
  - [ ] Hostess filtering

### 5. Widget Tests - Complete UI Coverage
**Status**: ⚠️ Basic structure ready  
**Missing**: Actual test implementation

**Tasks**:
- [ ] **HostessDetailScreen** (in progress)
  - [ ] Fix provider context setup
  - [ ] Test edit dialog
  - [ ] Test add personal tip dialog
  - [ ] Test form validation
  - [ ] Test navigation
- [ ] **PubDetailScreen** (`test/widgets/pub_detail_screen_test.dart`)
  - [ ] Create test file
  - [ ] Test pub information display
  - [ ] Test menu item management
  - [ ] Test pricing updates
- [ ] **VisitScreen** (`test/widgets/visit_screen_test.dart`)
  - [ ] Create test file
  - [ ] Test visit lifecycle
  - [ ] Test hostess assignments
  - [ ] Test order management
- [ ] **OrderScreen** (`test/widgets/order_screen_test.dart`)
  - [ ] Create test file
  - [ ] Test order creation
  - [ ] Test item management
  - [ ] Test calculations

### 6. Integration Tests - End-to-End Workflows
**Status**: ⚠️ Basic structure ready  
**Missing**: Complete implementation

**Tasks**:
- [ ] **Complete Hostess Workflow** (`test/integration/hostess_workflow_test.dart`)
  - [ ] Fix DataService dependency
  - [ ] Test complete hostess lifecycle
  - [ ] Test pub assignments
  - [ ] Test visit participation
  - [ ] Test tip tracking
- [ ] **Pub Management Workflow** (`test/integration/pub_workflow_test.dart`)
  - [ ] Create test file
  - [ ] Test pub creation and management
  - [ ] Test menu item management
  - [ ] Test pricing updates
  - [ ] Test visit management
- [ ] **Visit Lifecycle Workflow** (`test/integration/visit_workflow_test.dart`)
  - [ ] Create test file
  - [ ] Test visit start/end
  - [ ] Test hostess assignments
  - [ ] Test order management
  - [ ] Test tip calculations
- [ ] **Data Persistence Workflow** (`test/integration/persistence_workflow_test.dart`)
  - [ ] Create test file
  - [ ] Test data saving/loading
  - [ ] Test data migration
  - [ ] Test error handling

## 🔧 Infrastructure & Tools (Low Priority)

### 7. Test Infrastructure Improvements
**Status**: ✅ Basic setup complete

**Tasks**:
- [ ] **Test Utilities** (`test/utils/`)
  - [ ] Create test data factories
  - [ ] Create common test helpers
  - [ ] Create mock data generators
- [ ] **Test Configuration** (`test/test_config.dart`)
  - [ ] Centralized test configuration
  - [ ] Environment setup
  - [ ] Mock registration
- [ ] **Coverage Reporting**
  - [ ] Set up coverage thresholds
  - [ ] Configure coverage exclusions
  - [ ] Add coverage badges
- [ ] **CI/CD Integration**
  - [ ] GitHub Actions workflow
  - [ ] Automated test running
  - [ ] Coverage reporting

### 8. Documentation & Maintenance
**Status**: ✅ Basic documentation complete

**Tasks**:
- [ ] **Test Documentation**
  - [ ] Update `test/README.md` with current status
  - [ ] Add troubleshooting guide
  - [ ] Add contribution guidelines
- [ ] **Code Documentation**
  - [ ] Add test documentation comments
  - [ ] Document test patterns
  - [ ] Add examples
- [ ] **Maintenance**
  - [ ] Regular test review schedule
  - [ ] Update test dependencies
  - [ ] Monitor test performance

## 🎯 Immediate Next Steps (This Week)

### Priority 1: Fix Provider Tests
1. **Choose Solution**: Decide between dependency injection, proper mocking, or separate testing
2. **Implement Solution**: Apply chosen approach to fix DataService coupling
3. **Verify Fix**: Run provider tests to confirm they pass
4. **Document Solution**: Update README with chosen approach

### Priority 2: Complete Model Tests
1. **Pub Model**: Create comprehensive tests for Pub model
2. **Visit Model**: Create comprehensive tests for Visit model
3. **Order Models**: Create tests for Order and OrderItem models
4. **PersonalTip Model**: Create tests for PersonalTip model

### Priority 3: Fix Widget Tests
1. **Provider Context**: Set up proper provider context for widget tests
2. **HostessDetailScreen**: Complete widget test implementation
3. **Basic Interactions**: Test dialog and form interactions

## 📊 Progress Tracking

### Current Status
- ✅ **Model Tests**: 1/5 complete (Hostess)
- ❌ **Provider Tests**: 0/1 working (DataService issue)
- ⚠️ **Widget Tests**: 0/1 complete (structure ready)
- ⚠️ **Integration Tests**: 0/1 complete (structure ready)

### Success Criteria
- [ ] All model tests passing (5/5)
- [ ] All provider tests passing (1/1)
- [ ] All widget tests passing (4/4)
- [ ] All integration tests passing (4/4)
- [ ] 80%+ code coverage
- [ ] CI/CD pipeline working

## 🔍 Notes & Observations

### Technical Debt
- DataService coupling makes testing difficult
- Need better separation of concerns
- Consider refactoring for better testability

### Dependencies
- `riverpod_test: ^0.1.9` (downgraded from ^2.6.1)
- `mocktail: ^1.0.3`
- May need to upgrade riverpod_test when compatible

### Known Issues
- SharedPreferences initialization in tests
- Mocktail fallback value registration
- Provider context setup for widget tests

---

**Last Updated**: $(date)  
**Next Review**: Weekly  
**Owner**: Development Team
