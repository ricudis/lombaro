# Lombaro - Personal Expenses Manager for Asian KTV Pubs

A Flutter application designed for customers to manage their personal expenses at Asian KTV pubs. Track your visits, hostess services, food and drink orders, and maintain detailed spending records.

## 🎯 **Purpose**

Lombaro is a personal expenses management tool specifically designed for customers who frequent Asian KTV establishments. It helps you:

- **Track Your Spending**: Monitor your expenses across different KTV pubs
- **Manage Hostess Services**: Keep detailed records of hostess assignments and costs
- **Organize Your Visits**: Maintain complete history of your KTV experiences
- **Control Your Budget**: Set spending limits and track your entertainment expenses
- **Personal Records**: Keep private, local records of your KTV activities

## ✨ **Features**

### **Personal Expenses Management**
- **Visit Tracking**: Record your visits to different KTV pubs with timestamps
- **Expense Categorization**: Separate food, drinks, and hostess service costs
- **Real-time Calculations**: Automatic expense calculation with tips and service fees
- **Spending History**: Complete history of all your KTV expenses
- **Budget Control**: Track your spending patterns and set personal limits

### **KTV Pub Management**
- **Pub Directory**: Maintain a personal list of KTV establishments you visit
- **Custom Pricing**: Record each pub's pricing structure (hourly rates, drink prices)
- **Menu Items**: Track food and drink items available at each location
- **Location Details**: Store addresses and contact information for easy reference

### **Hostess Service Tracking**
- **Service Records**: Track which hostesses provided services during your visits
- **Time-based Billing**: Accurate calculation of hostess service costs by duration
- **Multiple Hostesses**: Record when multiple hostesses were assigned to your visit
- **Service History**: Maintain records of hostess assignments for each visit

### **Order Management**
- **Food Orders**: Track meals and snacks ordered during your visits
- **Drink Orders**: Record beverages consumed with quantities and prices
- **Service Orders**: Document hostess services with timing and costs
- **Item Categories**: Organize orders by type for better expense tracking

### **Personal Finance Features**
- **Expense Summaries**: Detailed breakdowns of all visit expenses
- **Tip Management**: Add and track tips for hostess services
- **Cost Analysis**: Analyze your spending patterns over time
- **Export Capabilities**: Export your data for personal record keeping

### **User Experience**
- **Modern Interface**: Clean, intuitive design with indigo color scheme
- **Search Functionality**: Quickly find specific pubs, hostesses, or visits
- **Responsive Design**: Works seamlessly on desktop and mobile devices
- **Offline Operation**: All data stored locally on your device for privacy
- **Real-time Updates**: Live calculation of costs and visit duration

## 🏗 **Technical Architecture**

### **Data Models**
- `Pub`: KTV establishment with pricing, menu, and location details
- `Hostess`: Service provider with contact information and pub assignments
- `Visit`: Your personal visit record with orders and hostess services
- `Order`: Collection of items ordered during a visit
- `OrderItem`: Individual food, drink, or service items
- `MenuItem`: Available items at each KTV pub

### **State Management**
- **Riverpod**: Modern state management for reactive UI updates
- **Local Storage**: All data stored locally using SharedPreferences
- **Real-time Updates**: Live calculation of costs and visit status

### **Platform Support**
- **Primary**: macOS desktop application
- **Compatible**: Cross-platform Flutter application
- **Offline-First**: No internet connection required

## 🚀 **Getting Started**

### **Prerequisites**
- Flutter SDK 3.24.4+
- Dart SDK 3.5.4+
- macOS (for desktop development)
- Android Studio / VS Code with Flutter extensions

### **Installation**
```bash
# Clone the repository
git clone <repository-url>
cd lombaro

# Install dependencies
flutter pub get

# Run the application
flutter run

# Build for macOS
flutter build macos
```

### **Core Dependencies**
```yaml
flutter_riverpod: ^2.6.1          # State management
shared_preferences: ^2.2.2        # Local data storage
flutter_form_builder: ^10.1.0     # Form management
intl: ^0.20.2                     # Internationalization
uuid: ^4.3.3                      # Unique ID generation
```

## 📱 **Usage Guide**

### **Setting Up Your KTV Directory**
1. **Add KTV Pubs**: Use the "+" button to add KTV establishments you visit
2. **Record Pricing**: Enter each pub's hourly rates and drink prices
3. **Add Menu Items**: Document food and drink options available
4. **Store Details**: Save addresses and contact information

### **Managing Hostess Information**
1. **Add Hostesses**: Record hostesses you encounter at different KTVs
2. **Link to Pubs**: Associate hostesses with specific establishments
3. **Contact Details**: Store contact information for future reference
4. **Service History**: Track which hostesses provided services

### **Recording Your Visits**
1. **Start Visit**: Select a KTV pub and begin recording your visit
2. **Assign Hostesses**: Record which hostesses are providing services
3. **Add Orders**: Document food, drinks, and services ordered
4. **Track Time**: Monitor visit duration and hostess service time
5. **Add Tips**: Record tips for hostess services
6. **End Visit**: Complete the visit and view detailed bill summary

### **Managing Your Expenses**
1. **Real-time Tracking**: Monitor costs as you add orders and services
2. **Expense Calculation**: Automatic calculation of totals including tips
3. **Service Costs**: Accurate time-based billing for hostess services
4. **Visit History**: Review complete history of all your KTV visits
5. **Spending Analysis**: Analyze your entertainment expenses over time

### **Search and Organization**
1. **Find Pubs**: Search your KTV directory by name or location
2. **Locate Hostesses**: Find specific hostesses across different establishments
3. **Review Visits**: Search through your visit history by date or pub
4. **Filter Records**: Organize data by various criteria

## 💰 **Business Logic**

### **Cost Calculation**
- **Food & Drinks**: Direct pricing from pub menu
- **Hostess Services**: Time-based calculation (duration × hourly rate)
- **Tips**: User-defined amounts added to total
- **Visit Totals**: Sum of all orders, services, and tips

### **Service Tracking**
- **Multiple Hostesses**: Record when multiple hostesses provide services
- **Time Allocation**: Track individual hostess service duration
- **Service Orders**: Link specific services to individual hostesses
- **Assignment History**: Maintain complete service assignment records

### **Visit Management**
- **Active Visits**: Only one visit can be active at a time
- **Order Addition**: Add orders throughout the visit duration
- **Hostess Changes**: Modify hostess assignments during active visits
- **Visit Completion**: End visits to create permanent records

## 📊 **Current Status**

### **✅ Implemented Features**
- **Personal Expenses Management**: Complete expense tracking system
- **KTV Pub Directory**: Manage multiple KTV establishments
- **Hostess Service Tracking**: Time-based service cost calculation
- **Order Management**: Food, drink, and service order tracking
- **Search Functionality**: Find pubs, hostesses, and visits quickly
- **Expense Calculation**: Real-time cost calculation with tips
- **Visit History**: Complete records of all KTV visits
- **Local Storage**: Private, offline data storage
- **Modern UI**: Material Design 3 with responsive layout
- **Comprehensive Testing**: 191 tests with 30.4% coverage

### **📈 Technical Metrics**
- **Codebase**: 7,674 lines of Dart code
- **Test Coverage**: 30.4% (191 tests)
- **Architecture**: Riverpod state management with dependency injection
- **Platform**: macOS desktop (primary), cross-platform compatible

## 🔒 **Privacy & Security**

### **Data Privacy**
- **Local Storage**: All data stored locally on your device
- **No Cloud Sync**: No data transmitted to external servers
- **Private Records**: Your KTV visit history remains private
- **Offline Operation**: No internet connection required

### **Data Control**
- **Export Capabilities**: Export your data for personal backup
- **Data Management**: Full control over your personal records
- **No Tracking**: No analytics or usage tracking
- **User Ownership**: You own and control all your data

## 🛠 **Development**

### **Testing**
```bash
# Run all tests
flutter test

# Run with coverage
flutter test --coverage

# Run specific test categories
flutter test test/models/
flutter test test/providers/
flutter test test/widgets/
```

### **Code Quality**
- **Linting**: Comprehensive code quality checks
- **Formatting**: Consistent code formatting
- **Documentation**: Detailed code documentation
- **Best Practices**: Modern Flutter development patterns

## 📚 **Documentation**

- **[Architecture](./docs/ARCHITECTURE.md)** - Technical architecture details
- **[Development Guide](./docs/DEVELOPMENT.md)** - Development guidelines
- **[Feature Roadmap](./docs/ROADMAP.md)** - Future enhancements
- **[Development History](./docs/HISTORY.md)** - Project evolution

## 🤝 **Contributing**

This is a personal expenses management application. If you're interested in contributing:

1. Fork the repository
2. Create a feature branch
3. Implement your changes
4. Add comprehensive tests
5. Submit a pull request

## 📄 **License**

This project is licensed under the GNU General Public License v3.0 - see the LICENSE file for details.

---

**Note**: This application is designed for personal use to help customers manage their KTV entertainment expenses. It is not affiliated with any KTV establishments and does not process payments or bookings.

**Last Updated**: December 2024  
**Version**: 1.0.0  
**Platform**: macOS Desktop (Primary)
