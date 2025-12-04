import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';

// Authentication state management
class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();

  User? _user;
  bool _isLoading = false;
  String? _errorMessage;

  User? get user => _user;
  bool get isAuthenticated => _user != null;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Returns the user's email (or empty string if not logged in)
  String get userEmail => _user?.email ?? '';

  /// Returns the user's display name (or 'User' if not set)
  String get displayName => _user?.displayName ?? 'User';

  // ============================================
  // CONSTRUCTOR
  // Listen to auth state changes when provider is created
  // ============================================

  AuthProvider() {
    // Initialize current user
    _user = _authService.currentUser;

    // Listen to Firebase Auth state changes
    // This automatically updates the user when login/logout occurs
    _authService.authStateChanges.listen((User? user) {
      print('Auth state changed: ${user?.email}'); // Debug log
      _user = user;
      notifyListeners(); // Notify UI to rebuild
    });
  }

  // ============================================
  // HELPER METHODS
  // Private methods for common operations
  // ============================================

  /// Sets loading state and notifies listeners
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  /// Sets error message and notifies listeners
  void _setError(String? message) {
    _errorMessage = message;
    notifyListeners();
  }

  /// Clears error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // ============================================
  // REGISTER
  // Creates a new user account
  // ============================================

  /// Registers a new user with email and password
  ///
  /// Parameters:
  /// - email: User's email address
  /// - password: User's password
  /// - displayName: User's display name (optional)
  ///
  /// Returns: true if successful, false otherwise
  ///
  /// Usage in UI:
  /// ```dart
  /// final authProvider = Provider.of<AuthProvider>(context, listen: false);
  /// bool success = await authProvider.register(email, password, name);
  /// if (success) {
  ///   // Navigate to home screen
  /// } else {
  ///   // Show error: authProvider.errorMessage
  /// }
  /// ```
  Future<bool> register({
    required String email,
    required String password,
    String? displayName,
  }) async {
    try {
      // Clear any previous errors
      _setError(null);

      // Set loading state
      _setLoading(true);

      // Call the auth service to register
      final User? user = await _authService.registerWithEmailAndPassword(
        email: email,
        password: password,
        displayName: displayName,
      );

      // Update the current user
      _user = user;

      // Clear loading state
      _setLoading(false);

      // Notify listeners that registration was successful
      notifyListeners();

      print('Registration successful: ${user?.email}'); // Debug log

      return true;
    } catch (e) {
      // Handle errors
      print('Registration error: $e'); // Debug log

      _setError(e.toString().replaceAll('Exception: ', ''));
      _setLoading(false);

      return false;
    }
  }

  // ============================================
  // LOGIN
  // Authenticates an existing user
  // ============================================

  /// Signs in a user with email and password
  ///
  /// Parameters:
  /// - email: User's email address
  /// - password: User's password
  ///
  /// Returns: true if successful, false otherwise
  ///
  /// Usage in UI:
  /// ```dart
  /// final authProvider = Provider.of<AuthProvider>(context, listen: false);
  /// bool success = await authProvider.login(email, password);
  /// if (success) {
  ///   // Navigate to home screen
  /// } else {
  ///   // Show error: authProvider.errorMessage
  /// }
  /// ```
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    try {
      // Clear any previous errors
      _setError(null);

      // Set loading state
      _setLoading(true);

      // Call the auth service to sign in
      final User? user = await _authService.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Update the current user
      _user = user;

      // Clear loading state
      _setLoading(false);

      // Notify listeners that login was successful
      notifyListeners();

      print('Login successful: ${user?.email}'); // Debug log

      return true;
    } catch (e) {
      // Handle errors
      print('Login error: $e'); // Debug log

      _setError(e.toString().replaceAll('Exception: ', ''));
      _setLoading(false);

      return false;
    }
  }

  // ============================================
  // LOGOUT
  // Signs out the current user
  // ============================================

  /// Signs out the current user
  ///
  /// Returns: true if successful, false otherwise
  ///
  /// Usage in UI:
  /// ```dart
  /// final authProvider = Provider.of<AuthProvider>(context, listen: false);
  /// await authProvider.logout();
  /// // Navigate to login screen
  /// ```
  Future<bool> logout() async {
    try {
      // Set loading state
      _setLoading(true);

      // Call the auth service to sign out
      await _authService.signOut();

      // Clear the current user
      _user = null;

      // Clear loading state and errors
      _setLoading(false);
      _setError(null);

      // Notify listeners that logout was successful
      notifyListeners();

      print('Logout successful'); // Debug log

      return true;
    } catch (e) {
      // Handle errors
      print('Logout error: $e'); // Debug log

      _setError(e.toString().replaceAll('Exception: ', ''));
      _setLoading(false);

      return false;
    }
  }

  // ============================================
  // PASSWORD RESET
  // Sends password reset email
  // ============================================

  /// Sends a password reset email
  ///
  /// Parameters:
  /// - email: User's email address
  ///
  /// Returns: true if successful, false otherwise
  Future<bool> resetPassword(String email) async {
    try {
      _setError(null);
      _setLoading(true);

      await _authService.sendPasswordResetEmail(email);

      _setLoading(false);

      return true;
    } catch (e) {
      _setError(e.toString().replaceAll('Exception: ', ''));
      _setLoading(false);

      return false;
    }
  }

  // ============================================
  // UPDATE PROFILE
  // Updates user profile information
  // ============================================

  /// Updates the user's display name
  ///
  /// Parameters:
  /// - displayName: New display name
  ///
  /// Returns: true if successful, false otherwise
  Future<bool> updateDisplayName(String displayName) async {
    try {
      _setLoading(true);

      await _authService.updateDisplayName(displayName);

      // Reload user to get updated info
      _user = _authService.currentUser;

      _setLoading(false);
      notifyListeners();

      return true;
    } catch (e) {
      _setError(e.toString().replaceAll('Exception: ', ''));
      _setLoading(false);

      return false;
    }
  }
}
