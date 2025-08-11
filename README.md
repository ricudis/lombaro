# CurFlut - Pub Bill Manager

A comprehensive Flutter application for managing pub bills as a customer. This app allows customers to track their visits to different pubs, manage orders, handle waitress services, calculate bills with tips, and manage pub information through intuitive forms.

## 🍺 Overview

CurFlut is a complete pub management solution that helps customers:
- **Track visits** to multiple pubs with real-time duration
- **Manage orders** with detailed item tracking and pricing
- **Handle waitress services** with hourly rates and drink pricing
- **Calculate bills** automatically including tips and service charges
- **Manage pub information** through comprehensive forms
- **Organize favorites** for quick access to preferred items

## ✨ Key Features

### 🏪 Pub Management
- **View and manage** a list of available pubs
- **Add new pubs** with comprehensive form validation
- **Edit existing pubs** with full CRUD operations
- **Delete pubs** with confirmation dialogs
- **Track spending** and visit history per pub
- **Manage menu items** within each pub

### 👥 Waitress Management
- **Multiple waitresses** can work at different pubs
- **Hourly rates** and drink prices for each waitress
- **Change waitresses** during an active visit
- **Track waitress-specific** orders and services
- **Assign waitresses** to pubs through forms
- **Add new waitresses** or link existing ones to pubs
- **Remove waitresses** from pubs with confirmation
- **Waitress assignment panel** available after pub selection

### 📋 Visit Management
- **Start new visits** at any pub with waitress selection
- **Only one active visit** allowed at a time
- **Real-time duration tracking** with live updates
- **End visits** with complete bill calculation
- **Visit history** with detailed breakdowns

### 🍺 Order Management
- **Add orders** with multiple items and quantities
- **Categorize items** (drinks, food, services)
- **Track order timestamps** and pricing
- **View order history** during active visits
- **Manage favorites** for quick reordering

### 💰 Bill Calculation
- **Real-time bill calculation** with automatic updates
- **Waitress service pricing** based on duration
- **Add tips** with quick amounts or custom values
- **Detailed bill summary** with itemized breakdown
- **No modifications** after visit ends for accuracy

### ⭐ Favorites & Shortcuts
- **Mark favorite items** for quick access
- **Easy reordering** of common items
- **Category-based filtering** for better organization
- **Visual indicators** for favorite items

### 📝 Form Management
- **Flutter Form Builder** integration for robust forms
- **Comprehensive validation** with error messages
- **Dynamic form fields** for menu items and waitresses
- **User-friendly interfaces** with intuitive design
- **Real-time updates** with immediate visual feedback

### 🔄 Reactive UI Updates
- **Live data synchronization** across all screens
- **Immediate visual feedback** after data changes
- **Automatic screen refresh** when pub details are updated
- **Seamless editing experience** with no manual refresh needed

## 🏗️ Technical Architecture

### App Structure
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
│   ├── add_waitress_dialog.dart
│   ├── add_tip_dialog.dart
│   ├── bill_summary_dialog.dart
│   └── pub_form_dialog.dart
├── services/         # Data services
│   └── data_service.dart
├── utils/           # Utility functions
│   └── formatters.dart
└── main.dart        # App entry point
```

### State Management
- **Provider Pattern** for reactive state management
- **Centralized business logic** in AppProvider
- **Real-time updates** with automatic UI refresh
- **Persistent data storage** using SharedPreferences

### Data Models
- **Immutable models** with proper serialization
- **Null safety** throughout the application
- **Type-safe operations** with comprehensive validation
- **JSON serialization** for data persistence

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (3.24.4 or higher)
- Dart SDK (3.5.4 or higher)
- macOS (for desktop development)

### Installation

1. **Clone the repository:**
```bash
git clone <repository-url>
cd curflut_app
```

2. **Install dependencies:**
```bash
flutter pub get
```

3. **Run the app:**
```bash
flutter run
```

4. **Build for macOS:**
```bash
flutter build macos
```

## 📱 Usage Guide

### Managing Pubs

#### Adding a New Pub
1. Open the app and tap the **green "Add New Pub" button**
2. Fill in the pub name and address
3. Add menu items with categories and pricing
4. Assign waitresses to the pub
5. Tap "Add Pub" to save

#### Editing a Pub
1. Navigate to the pub detail screen
2. Tap the **edit icon** in the app bar
3. Modify pub information, menu items, or waitress assignments
4. Tap "Save Changes" to update

#### Deleting a Pub
1. Open the edit pub form
2. Tap the **red "Delete Pub" button**
3. Confirm the deletion in the dialog
4. The pub will be removed from the list

### Managing Visits

#### Starting a Visit
1. Browse available pubs on the home screen
2. Tap on a pub to view details
3. Tap **"Start Visit"** and select a waitress
4. The visit begins with real-time duration tracking

#### Adding Orders
1. During an active visit, tap the **green "+" button**
2. Select items from the menu by category
3. Adjust quantities using the +/- buttons
4. Review your selection and tap "Add Order"

#### Managing Waitresses
1. **During a visit**: Tap the **purple swap button** to change waitresses
2. **Select a new waitress** from the available options
3. **The change is applied immediately** to the current order

#### Adding Waitresses to Pubs
1. **Navigate to pub details** and go to the Info tab
2. **Tap the person icon** next to "Waitresses" section
3. **Choose to create new** or link existing waitress:
   - **New Waitress**: Enter name, hourly rate, and drink price
   - **Link Existing**: Select from available waitresses
4. **Tap "Add Waitress"** to complete the assignment
5. **Remove waitresses** by tapping the red remove icon next to their name

#### Adding Tips
1. Tap the **orange tip button**
2. Choose from quick amounts or enter a custom amount
3. Tap "Add Tip" to apply to the bill

#### Viewing Bill Summary
1. Tap the **receipt icon** in the app bar
2. View detailed breakdown of all orders
3. See total amounts, visit duration, and waitress services

#### Ending a Visit
1. Tap the **stop icon** in the app bar
2. Confirm that you want to end the visit
3. The visit is saved and you return to the home screen

### Managing Menu Items

#### Adding Menu Items
1. Open the pub edit form
2. Tap **"Add Item"** in the Menu Items section
3. Enter item name, price, and select category
4. Optionally mark as favorite
5. Tap "Save" to add the item

#### Editing Menu Items
1. In the pub edit form, tap the **edit icon** next to any menu item
2. Modify the item details
3. Tap "Save" to update the item

#### Managing Favorites
1. Tap the **heart icon** next to menu items to toggle favorites
2. Favorite items are marked with a red heart
3. Use favorites for quick reordering

## 💾 Data Storage

The app uses **local storage (SharedPreferences)** to persist:
- Pub information and menu items
- Waitress details and assignments
- Visit history and active visit state
- User preferences and favorites

**Sample data** is automatically loaded on first run, including:
- 2 sample pubs (The Red Lion, The Blue Anchor)
- 3 sample waitresses (Sarah, Emma, Lisa)
- Various menu items across different categories

## 📦 Dependencies

### Core Dependencies
- **flutter**: Flutter SDK
- **provider**: ^6.1.1 - State management
- **shared_preferences**: ^2.2.2 - Local data storage
- **intl**: ^0.20.2 - Date and currency formatting
- **uuid**: ^4.3.3 - Unique ID generation

### Form Management
- **flutter_form_builder**: ^10.1.0 - Form building and validation
- **form_builder_validators**: ^11.2.0 - Form validation rules

### Development Dependencies
- **flutter_test**: Flutter testing framework
- **flutter_lints**: ^6.0.0 - Code linting and style enforcement

## 🔧 Development

### Code Style
- Follows **Dart coding standards** with 2-space indentation
- Uses **null safety** throughout the codebase
- Implements **proper error handling** with user feedback
- Follows **Flutter widget composition** patterns

### Platform Support
- **Primary**: macOS desktop application
- **Compatible**: Android, iOS, Web, Windows
- **Optimized**: Material Design components for consistency

### Testing
```bash
# Run tests
flutter test

# Run with coverage
flutter test --coverage
```

## 🐛 Troubleshooting

### Common Issues

#### "Bad state: No element" Error
- This occurs when trying to access empty lists
- The app includes proper error handling for this scenario
- Ensure data is properly loaded before accessing lists

#### Form Validation Errors
- All required fields must be filled
- Price fields must contain positive numbers
- Check error messages for specific validation issues

#### Data Persistence Issues
- The app automatically saves data to local storage
- Sample data is loaded on first run
- Check device storage permissions if issues persist

#### UI Update Issues
- Pub details now update immediately after editing
- App bar titles refresh automatically
- All screens are reactive to data changes
- No manual refresh required after edits

## 🤝 Contributing

1. **Fork the repository**
2. **Create a feature branch**
3. **Make your changes** following the coding standards
4. **Add tests** for new functionality
5. **Submit a pull request**

### Development Guidelines
- Follow the established directory structure
- Use Provider pattern for state management
- Implement proper error handling
- Add comprehensive documentation
- Test on multiple platforms

## 📄 License

This project is licensed under the **MIT License** - see the [LICENSE](LICENSE) file for details.

## 🆘 Support

For support or questions:
- **Open an issue** in the repository
- **Check the documentation** for common solutions
- **Review the code examples** in the repository

## 🗺️ Roadmap

### Planned Features
- [x] **Waitress Management Forms** - Add/edit/delete waitresses ✅
- [ ] **Advanced Analytics** - Spending trends and insights
- [ ] **Export Functionality** - Export visit data to CSV/PDF
- [ ] **Cloud Sync** - Backup data to cloud storage
- [ ] **Multi-language Support** - Internationalization
- [ ] **Dark Mode** - Theme customization
- [ ] **Offline Mode** - Enhanced offline capabilities

### Technical Improvements
- [x] **Reactive UI Updates** - Real-time data synchronization ✅
- [x] **Linter Issues Resolution** - Clean code with proper logging ✅
- [x] **Error Handling** - Comprehensive error prevention ✅
- [ ] **Unit Tests** - Comprehensive test coverage
- [ ] **Integration Tests** - End-to-end testing
- [ ] **Performance Optimization** - Enhanced app performance
- [ ] **Accessibility** - Screen reader support
- [ ] **Security** - Enhanced data protection

---

**CurFlut** - Making pub bill management simple and efficient! 🍺✨
