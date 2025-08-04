import 'package:intl/intl.dart';

/// Utility class for formatting data
class Formatters {
  static final DateFormat _dateFormat = DateFormat('MMM dd, yyyy');
  static final DateFormat _timeFormat = DateFormat('HH:mm');
  static final DateFormat _dateTimeFormat = DateFormat('MMM dd, yyyy HH:mm');
  static final NumberFormat _currencyFormat = NumberFormat.currency(
    symbol: '\$',
    decimalDigits: 2,
  );

  /// Format a date
  static String formatDate(DateTime date) {
    return _dateFormat.format(date);
  }

  /// Format a time
  static String formatTime(DateTime time) {
    return _timeFormat.format(time);
  }

  /// Format a date and time
  static String formatDateTime(DateTime dateTime) {
    return _dateTimeFormat.format(dateTime);
  }

  /// Format currency
  static String formatCurrency(double amount) {
    return _currencyFormat.format(amount);
  }

  /// Format duration in a human-readable format
  static String formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;
    
    if (hours > 0) {
      return '${hours}h ${minutes}m';
    } else {
      return '${minutes}m';
    }
  }

  /// Format duration for display in visit screen
  static String formatVisitDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;
    final seconds = duration.inSeconds % 60;
    
    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    } else {
      return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
  }

  /// Get category display name
  static String getCategoryName(String category) {
    switch (category.toLowerCase()) {
      case 'drink':
        return 'Drinks';
      case 'food':
        return 'Food';
      case 'service':
        return 'Services';
      default:
        return category;
    }
  }

  /// Get category icon
  static String getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'drink':
        return '🍺';
      case 'food':
        return '🍕';
      case 'service':
        return '👩‍💼';
      default:
        return '📋';
    }
  }
} 