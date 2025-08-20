/// Theme service for managing dark mode and theme preferences

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Service for managing theme preferences and settings
class ThemeService extends ChangeNotifier {
  static const String _themeKey = 'selected_theme';
  static const String _colorSchemeKey = 'selected_color_scheme';
  static const String _useHapticFeedbackKey = 'use_haptic_feedback';
  static const String _useAnimationsKey = 'use_animations';
  
  ThemeMode _themeMode = ThemeMode.system;
  ColorScheme _colorScheme = ColorScheme.fromSeed(seedColor: Colors.indigo);
  bool _useHapticFeedback = true;
  bool _useAnimations = true;
  
  // Getters
  ThemeMode get themeMode => _themeMode;
  ColorScheme get colorScheme => _colorScheme;
  bool get useHapticFeedback => _useHapticFeedback;
  bool get useAnimations => _useAnimations;
  
  /// Initialize theme service and load saved preferences
  Future<void> initialize() async {
    await _loadThemeMode();
    await _loadColorScheme();
    await _loadHapticFeedback();
    await _loadAnimations();
    notifyListeners();
  }
  
  /// Set theme mode (system, light, dark)
  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    await _saveThemeMode();
    notifyListeners();
  }
  
  /// Set color scheme
  Future<void> setColorScheme(ColorScheme scheme) async {
    _colorScheme = scheme;
    await _saveColorScheme();
    notifyListeners();
  }
  
  /// Toggle haptic feedback
  Future<void> toggleHapticFeedback() async {
    _useHapticFeedback = !_useHapticFeedback;
    await _saveHapticFeedback();
    notifyListeners();
  }
  
  /// Toggle animations
  Future<void> toggleAnimations() async {
    _useAnimations = !_useAnimations;
    await _saveAnimations();
    notifyListeners();
  }
  
  /// Get light theme configuration
  ThemeData getLightTheme() {
    return ThemeData(
      useMaterial3: true,
      colorScheme: _colorScheme,
      brightness: Brightness.light,
      
      // App Bar Theme
      appBarTheme: AppBarTheme(
        backgroundColor: _colorScheme.primary,
        foregroundColor: _colorScheme.onPrimary,
        elevation: 2,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: _colorScheme.onPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
      ),
      
      // Card Theme
      cardTheme: CardThemeData(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        color: _colorScheme.surface,
      ),
      
      // Elevated Button Theme
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: _colorScheme.primary,
          foregroundColor: _colorScheme.onPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          elevation: 2,
        ),
      ),
      
      // Floating Action Button Theme
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: _colorScheme.primary,
        foregroundColor: _colorScheme.onPrimary,
        elevation: 6,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      
      // Input Decoration Theme
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        filled: true,
        fillColor: _colorScheme.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
      
      // List Tile Theme
      listTileTheme: ListTileThemeData(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      
      // Icon Theme
      iconTheme: IconThemeData(
        color: _colorScheme.onSurface,
        size: 24,
      ),
      
      // Text Theme
      textTheme: TextTheme(
        headlineLarge: TextStyle(
          color: _colorScheme.onSurface,
          fontSize: 32,
          fontWeight: FontWeight.bold,
        ),
        headlineMedium: TextStyle(
          color: _colorScheme.onSurface,
          fontSize: 24,
          fontWeight: FontWeight.w600,
        ),
        titleLarge: TextStyle(
          color: _colorScheme.onSurface,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
        bodyLarge: TextStyle(
          color: _colorScheme.onSurface,
          fontSize: 16,
        ),
        bodyMedium: TextStyle(
          color: _colorScheme.onSurface,
          fontSize: 14,
        ),
      ),
    );
  }
  
  /// Get dark theme configuration
  ThemeData getDarkTheme() {
    final darkColorScheme = _colorScheme.copyWith(brightness: Brightness.dark);
    
    return ThemeData(
      useMaterial3: true,
      colorScheme: darkColorScheme,
      brightness: Brightness.dark,
      
      // App Bar Theme
      appBarTheme: AppBarTheme(
        backgroundColor: darkColorScheme.surface,
        foregroundColor: darkColorScheme.onSurface,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: darkColorScheme.onSurface,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
      ),
      
      // Card Theme
      cardTheme: CardThemeData(
        elevation: 1,
        color: darkColorScheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      
      // Elevated Button Theme
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: darkColorScheme.primary,
          foregroundColor: darkColorScheme.onPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          elevation: 2,
        ),
      ),
      
      // Floating Action Button Theme
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: darkColorScheme.primary,
        foregroundColor: darkColorScheme.onPrimary,
        elevation: 6,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      
      // Input Decoration Theme
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        filled: true,
        fillColor: darkColorScheme.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
      
      // List Tile Theme
      listTileTheme: ListTileThemeData(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      
      // Icon Theme
      iconTheme: IconThemeData(
        color: darkColorScheme.onSurface,
        size: 24,
      ),
      
      // Text Theme
      textTheme: TextTheme(
        headlineLarge: TextStyle(
          color: darkColorScheme.onSurface,
          fontSize: 32,
          fontWeight: FontWeight.bold,
        ),
        headlineMedium: TextStyle(
          color: darkColorScheme.onSurface,
          fontSize: 24,
          fontWeight: FontWeight.w600,
        ),
        titleLarge: TextStyle(
          color: darkColorScheme.onSurface,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
        bodyLarge: TextStyle(
          color: darkColorScheme.onSurface,
          fontSize: 16,
        ),
        bodyMedium: TextStyle(
          color: darkColorScheme.onSurface,
          fontSize: 14,
        ),
      ),
    );
  }
  
  /// Get animation duration based on user preference
  Duration getAnimationDuration() {
    return _useAnimations 
        ? const Duration(milliseconds: 300)
        : Duration.zero;
  }
  
  /// Get animation curve based on user preference
  Curve getAnimationCurve() {
    return _useAnimations 
        ? Curves.easeInOut
        : Curves.linear;
  }
  
  // Private methods for persistence
  
  Future<void> _loadThemeMode() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final themeIndex = prefs.getInt(_themeKey) ?? 0;
      _themeMode = ThemeMode.values[themeIndex];
    } catch (e) {
      // Use default theme mode if loading fails
      _themeMode = ThemeMode.system;
    }
  }
  
  Future<void> _saveThemeMode() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_themeKey, _themeMode.index);
    } catch (e) {
      // Ignore save errors
    }
  }
  
  Future<void> _loadColorScheme() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final colorSchemeIndex = prefs.getInt(_colorSchemeKey) ?? 0;
      
      // Default color schemes
      final colorSchemes = [
        ColorScheme.fromSeed(seedColor: Colors.indigo),
        ColorScheme.fromSeed(seedColor: Colors.blue),
        ColorScheme.fromSeed(seedColor: Colors.green),
        ColorScheme.fromSeed(seedColor: Colors.purple),
        ColorScheme.fromSeed(seedColor: Colors.orange),
      ];
      
      _colorScheme = colorSchemes[colorSchemeIndex % colorSchemes.length];
    } catch (e) {
      // Use default color scheme if loading fails
      _colorScheme = ColorScheme.fromSeed(seedColor: Colors.indigo);
    }
  }
  
  Future<void> _saveColorScheme() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      // For now, save as index 0 (indigo)
      await prefs.setInt(_colorSchemeKey, 0);
    } catch (e) {
      // Ignore save errors
    }
  }
  
  Future<void> _loadHapticFeedback() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _useHapticFeedback = prefs.getBool(_useHapticFeedbackKey) ?? true;
    } catch (e) {
      // Use default value if loading fails
      _useHapticFeedback = true;
    }
  }
  
  Future<void> _saveHapticFeedback() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_useHapticFeedbackKey, _useHapticFeedback);
    } catch (e) {
      // Ignore save errors
    }
  }
  
  Future<void> _loadAnimations() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _useAnimations = prefs.getBool(_useAnimationsKey) ?? true;
    } catch (e) {
      // Use default value if loading fails
      _useAnimations = true;
    }
  }
  
  Future<void> _saveAnimations() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_useAnimationsKey, _useAnimations);
    } catch (e) {
      // Ignore save errors
    }
  }
}
