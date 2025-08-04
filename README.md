# CurFlut - Pub Bill Manager

A Flutter application for managing pub bills as a customer. This app allows customers to track their visits to different pubs, manage orders, handle waitress services, and calculate bills with tips.

A Flutter application for managing the bill in a pub as a customer

The customer has a list of pubs.

Every pub has a set of waitresses.

A waitress can work at more than one pub.

Waitresses sit with the client. There might be a fixed per-hour fee for sitting with the client and/or a price for the waitress drink.

The client also can order other things at a fixed price (drinks food etc)

Every visit bill has a date, a start time and an end time and can consist of multiple orders.

The customer can change waitresses in the course of a pub visit.

only one pub visit can be active at a time.

the customer opens a visit and adds items as he orders them. The application should keep track of the time of order and price.

at each pub there might be items with a fixed price that we need shortcuts for, for example the customers favourite drink.

a customer might also tip a waitress an extra fee.

at the end of the visit, the full bill is presented and calculated. no items can be added to the bill after closing.


## Features

### 🏪 Pub Management
- View list of available pubs
- See pub details including address and available waitresses
- Track total spending at each pub
- View visit history per pub

### 👥 Waitress Management
- Multiple waitresses can work at different pubs
- Each waitress has hourly rates and drink prices
- Change waitresses during an active visit
- Track waitress-specific orders

### 📋 Visit Management
- Start a new visit at any pub
- Only one active visit allowed at a time
- Track visit duration with real-time updates
- End visits when finished

### 🍺 Order Management
- Add orders with multiple items
- Categorize items (drinks, food, services)
- Set quantities for each item
- Track order timestamps
- View order history during visit

### 💰 Bill Calculation
- Real-time bill calculation
- Automatic waitress service pricing
- Add tips to the bill
- View detailed bill summary
- No modifications after visit ends

### ⭐ Favorites & Shortcuts
- Mark favorite items for quick access
- Easy reordering of common items
- Category-based filtering

## App Structure

```
lib/
├── models/           # Data models
│   ├── pub.dart      # Pub and MenuItem models
│   ├── waitress.dart # Waitress model
│   ├── visit.dart    # Visit model
│   ├── order.dart    # Order model
│   ├── order_item.dart # OrderItem model
│   └── models.dart   # Barrel export file
├── providers/        # State management
│   └── app_provider.dart
├── screens/          # UI screens
│   ├── home_screen.dart
│   ├── pub_detail_screen.dart
│   └── active_visit_screen.dart
├── widgets/          # Reusable widgets
│   ├── order_item_widget.dart
│   ├── add_order_dialog.dart
│   ├── change_waitress_dialog.dart
│   ├── add_tip_dialog.dart
│   └── bill_summary_dialog.dart
├── services/         # Data services
│   └── data_service.dart
├── utils/           # Utility functions
│   └── formatters.dart
└── main.dart        # App entry point
```

## Getting Started

### Prerequisites
- Flutter SDK (3.24.4 or higher)
- Dart SDK (3.5.4 or higher)

### Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd curflut_app
```

2. Install dependencies:
```bash
flutter pub get
```

3. Run the app:
```bash
flutter run
```

## Usage Guide

### Starting a Visit
1. Open the app and browse available pubs
2. Tap on a pub to view details
3. Tap "Start Visit" and select a waitress
4. The visit will begin and you'll be taken to the active visit screen

### Adding Orders
1. During an active visit, tap the green "+" button
2. Select items from the menu by category
3. Adjust quantities using the +/- buttons
4. Review your selection and tap "Add Order"

### Managing Waitresses
1. Tap the purple swap button to change waitresses
2. Select a new waitress from the available options
3. The change will be applied immediately

### Adding Tips
1. Tap the orange tip button
2. Choose from quick amounts or enter a custom amount
3. Tap "Add Tip" to apply

### Viewing Bill Summary
1. Tap the receipt icon in the app bar
2. View detailed breakdown of all orders
3. See total amounts and visit duration

### Ending a Visit
1. Tap the stop icon in the app bar
2. Confirm that you want to end the visit
3. The visit will be saved and you'll return to the home screen

## Data Storage

The app uses local storage (SharedPreferences) to persist:
- Pub information
- Waitress details
- Visit history
- Active visit state

Sample data is automatically loaded on first run.

## Dependencies

- **provider**: State management
- **shared_preferences**: Local data storage
- **intl**: Date and currency formatting
- **uuid**: Unique ID generation

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests if applicable
5. Submit a pull request

## License

This project is licensed under the MIT License.

## Support

For support or questions, please open an issue in the repository.
