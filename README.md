# Lombaro - Pub Bill Manager

A Flutter application for managing pub visits, orders, and bills with hostess assignment tracking.

## Features

### Core Functionality
- **Pub Management**: Create and manage multiple pubs with custom pricing
- **Hostess Management**: Add hostesses to pubs and track their assignments
- **Visit Tracking**: Start and manage active visits with multiple hostesses
- **Order Management**: Add food, drink, and service orders to visits
- **Bill Calculation**: Automatic calculation of totals including tips
- **Visit History**: Complete history of all visits with detailed breakdowns

### Hostess Assignment System
- **Multiple Hostesses**: Assign multiple hostesses to a single visit
- **Assignment Timing**: Track when each hostess was assigned and unassigned
- **Service Orders**: Only service orders are assigned to specific hostesses
- **Pub Pricing**: Hourly rates and drink prices are set at the pub level
- **Active/Inactive Tracking**: Monitor which hostesses are currently active

### Order Categories
- **Drinks**: Beverages ordered from the pub
- **Food**: Meals and snacks ordered from the pub  
- **Services**: Hostess services (assigned to specific hostesses)

### UI Features
- **Modern Design**: Clean, intuitive interface with indigo color scheme
- **Responsive Layout**: Works well on different screen sizes
- **Real-time Updates**: Live updates of visit duration and costs
- **Detailed Summaries**: Comprehensive bill summaries with hostess assignments

## Technical Architecture

### Models
- `Pub`: Represents a pub with pricing, menu items, and hostess assignments
- `Hostess`: Represents a hostess who can work at multiple pubs
- `HostessAssignment`: Tracks individual hostess assignments to visits with timing
- `Visit`: Represents a customer visit with orders and hostess assignments
- `Order`: Contains order items with category and hostess assignment
- `OrderItem`: Individual items within an order
- `MenuItem`: Menu items available at pubs

### Providers
- `AppProvider`: Main state management for the entire application

### Services
- `DataService`: Handles data persistence using SharedPreferences

### Screens
- `HomeScreen`: Main screen showing pubs and active visit status
- `PubDetailScreen`: Detailed pub information with hostess management
- `ActiveVisitScreen`: Active visit management with order and tip functionality

### Widgets
- `AddHostessDialog`: Dialog for adding new hostesses or linking existing ones
- `SelectHostessesDialog`: Dialog for selecting multiple hostesses for a visit
- `ChangeHostessDialog`: Dialog for changing the current hostess during a visit
- `AddOrderDialog`: Dialog for adding orders to the current visit
- `AddTipDialog`: Dialog for adding tips to the current visit
- `BillSummaryDialog`: Comprehensive bill summary with hostess assignments
- `PubFormDialog`: Dialog for creating and editing pubs

## Getting Started

### Prerequisites
- Flutter SDK (latest stable version)
- Dart SDK
- Android Studio / VS Code with Flutter extensions

### Installation
1. Clone the repository
2. Navigate to the project directory
3. Run `flutter pub get` to install dependencies
4. Run `flutter run` to start the application

### Dependencies
```yaml
dependencies:
  flutter:
    sdk: flutter
  provider: ^6.0.5
  shared_preferences: ^2.2.0
  uuid: ^3.0.7
  flutter_form_builder: ^9.1.1
  form_builder_validators: ^9.1.0
```

## Usage

### Managing Pubs
1. Tap the "+" button on the home screen to add a new pub
2. Enter pub details including hourly rate and drink price
3. Add menu items and hostesses as needed
4. Use the edit button on pub detail screen to modify existing pubs

### Managing Hostesses
1. Navigate to a pub's detail screen
2. Tap the "+" button in the hostesses section
3. Choose to create a new hostess or link an existing one
4. Hostesses can work at multiple pubs simultaneously

### Starting a Visit
1. Select a pub from the home screen
2. Tap "Start Visit" to begin a new visit
3. Select one or more hostesses for the visit
4. The visit will start with all selected hostesses assigned

### Managing Orders
1. During an active visit, tap "Add Order"
2. Select items from the pub's menu
3. For service orders, they will be assigned to the current hostess
4. Food and drink orders go directly to the pub

### Adding Tips
1. During an active visit, tap "Add Tip"
2. Choose from suggested tip amounts or enter a custom amount
3. Tips are added to the total bill

### Ending a Visit
1. Tap "End Visit" to complete the current visit
2. All active hostess assignments will be marked as completed
3. View the complete bill summary with all details

## Business Logic

### Hostess Assignment Rules
- A visit can have multiple hostesses assigned simultaneously
- Only service orders are assigned to specific hostesses
- Food and drink orders go directly to the pub
- The "current hostess" is determined by the most recent service order
- If no service orders exist, the first active hostess is considered current

### Pricing Structure
- Hourly rates and drink prices are set at the pub level
- All hostesses at a pub use the same pricing
- Service costs are calculated based on assignment duration
- Tips are added to the total bill

### Visit Lifecycle
- Visits start with selected hostesses assigned
- New hostesses can be added during active visits
- Hostesses can be unassigned during active visits
- When a visit ends, all active assignments are marked as completed
- Closed visits cannot be modified

## Development Status

### Completed Features
- ✅ Pub Management
- ✅ Hostess Management
- ✅ Visit Tracking
- ✅ Order Management
- ✅ Bill Calculation
- ✅ Hostess Assignment System
- ✅ Multiple Hostess Support
- ✅ Assignment Timing
- ✅ Service Order Assignment
- ✅ Pub-level Pricing
- ✅ Modern UI with Indigo Theme
- ✅ Comprehensive Bill Summaries

### Roadmap
- [ ] Menu Item Management (Add/Edit/Delete)
- [ ] Advanced Analytics and Reporting
- [ ] Export Functionality
- [ ] Offline Support
- [ ] Multi-language Support
- [ ] Cloud Synchronization

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Submit a pull request

## License

This project is licensed under the MIT License - see the LICENSE file for details.
