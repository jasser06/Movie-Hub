// theme_provider.dart
// State management for app theme using Provider pattern
// Manages light/dark theme switching
// Persists theme preference (can be extended with shared_preferences)

import 'package:flutter/material.dart';

/// ThemeProvider class
/// Manages app theme state using ChangeNotifier
/// Used with Provider package for state management
/// 
/// Responsibilities:
/// - Track current theme mode (light/dark/system)
/// - Toggle between themes
/// - Notify UI when theme changes
class ThemeProvider with ChangeNotifier {
  // ============================================
  // STATE
  // ============================================
  
  /// Current theme mode
  /// ThemeMode.light - Always use light theme
  /// ThemeMode.dark - Always use dark theme
  /// ThemeMode.system - Follow system theme
  ThemeMode _themeMode = ThemeMode.system;
  
  // ============================================
  // GETTERS
  // Expose state to the UI
  // ============================================
  
  /// Returns the current theme mode
  ThemeMode get themeMode => _themeMode;
  
  /// Returns true if dark mode is enabled
  /// Checks if explicitly set to dark or if following system dark mode
  bool get isDarkMode => _themeMode == ThemeMode.dark;
  
  /// Returns true if light mode is enabled
  bool get isLightMode => _themeMode == ThemeMode.light;
  
  /// Returns true if following system theme
  bool get isSystemMode => _themeMode == ThemeMode.system;
  
  // ============================================
  // SET THEME MODE
  // Changes the theme mode
  // ============================================
  
  /// Sets the theme mode
  /// 
  /// Parameters:
  /// - mode: The ThemeMode to set (light, dark, or system)
  /// 
  /// Usage in UI:
  /// ```dart
  /// final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
  /// themeProvider.setThemeMode(ThemeMode.dark);
  /// ```
  void setThemeMode(ThemeMode mode) {
    print('Setting theme mode: $mode'); // Debug log
    
    _themeMode = mode;
    
    // Notify listeners to rebuild the app with new theme
    notifyListeners();
    
    // TODO: Persist theme preference using shared_preferences
    // This would save the user's choice across app restarts
    // Example:
    // final prefs = await SharedPreferences.getInstance();
    // await prefs.setString('theme_mode', mode.toString());
  }
  
  // ============================================
  // TOGGLE THEME
  // Switches between light and dark mode
  // ============================================
  
  /// Toggles between light and dark mode
  /// If system mode is active, switches to light mode first
  /// 
  /// Usage in UI:
  /// ```dart
  /// IconButton(
  ///   icon: Icon(
  ///     themeProvider.isDarkMode
  ///       ? Icons.light_mode
  ///       : Icons.dark_mode,
  ///   ),
  ///   onPressed: () {
  ///     themeProvider.toggleTheme();
  ///   },
  /// )
  /// ```
  void toggleTheme() {
    print('Toggling theme'); // Debug log
    
    // If currently in dark mode, switch to light
    // If currently in light or system mode, switch to dark
    if (_themeMode == ThemeMode.dark) {
      _themeMode = ThemeMode.light;
    } else {
      _themeMode = ThemeMode.dark;
    }
    
    print('New theme mode: $_themeMode'); // Debug log
    
    // Notify listeners to rebuild with new theme
    notifyListeners();
  }
  
  // ============================================
  // SET LIGHT THEME
  // Explicitly sets light theme
  // ============================================
  
  /// Sets the theme to light mode
  void setLightTheme() {
    setThemeMode(ThemeMode.light);
  }
  
  // ============================================
  // SET DARK THEME
  // Explicitly sets dark theme
  // ============================================
  
  /// Sets the theme to dark mode
  void setDarkTheme() {
    setThemeMode(ThemeMode.dark);
  }
  
  // ============================================
  // SET SYSTEM THEME
  // Sets theme to follow system preference
  // ============================================
  
  /// Sets the theme to follow system preference
  void setSystemTheme() {
    setThemeMode(ThemeMode.system);
  }
  
  // ============================================
  // GET THEME MODE NAME
  // Returns a user-friendly name for the current theme
  // ============================================
  
  /// Returns a user-friendly name for the current theme mode
  /// 
  /// Returns: 'Light', 'Dark', or 'System'
  /// 
  /// Usage in UI:
  /// ```dart
  /// Text('Current theme: ${themeProvider.themeModeName}')
  /// ```
  String get themeModeName {
    switch (_themeMode) {
      case ThemeMode.light:
        return 'Light';
      case ThemeMode.dark:
        return 'Dark';
      case ThemeMode.system:
        return 'System';
    }
  }
  
  // ============================================
  // INITIALIZE FROM STORAGE
  // Loads saved theme preference (for future implementation)
  // ============================================
  
  /// Initializes theme from stored preference
  /// Call this during app startup to restore user's theme choice
  /// 
  /// Note: This requires shared_preferences package
  /// 
  /// Usage in main.dart:
  /// ```dart
  /// final themeProvider = ThemeProvider();
  /// await themeProvider.loadThemePreference();
  /// ```
  Future<void> loadThemePreference() async {
    // TODO: Implement with shared_preferences
    // final prefs = await SharedPreferences.getInstance();
    // final themeModeString = prefs.getString('theme_mode');
    // 
    // if (themeModeString != null) {
    //   if (themeModeString.contains('light')) {
    //     _themeMode = ThemeMode.light;
    //   } else if (themeModeString.contains('dark')) {
    //     _themeMode = ThemeMode.dark;
    //   } else {
    //     _themeMode = ThemeMode.system;
    //   }
    //   notifyListeners();
    // }
    
    print('Theme preference loaded (placeholder)'); // Debug log
  }
}
