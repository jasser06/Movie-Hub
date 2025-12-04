import 'package:firebase_auth/firebase_auth.dart';

// Firebase Authentication Service
class AuthService {
  FirebaseAuth? _auth;

  AuthService() {
    _auth = _getFirebaseAuth();
  }

  FirebaseAuth? _getFirebaseAuth() {
    try {
      return FirebaseAuth.instance;
    } catch (e) {
      print('Firebase Auth not available: $e');
      return null;
    }
  }

  User? get currentUser => _auth?.currentUser;

  Stream<User?> get authStateChanges =>
      _auth?.authStateChanges() ?? Stream.value(null);

  // Register new user
  Future<User?> registerWithEmailAndPassword({
    required String email,
    required String password,
    String? displayName,
  }) async {
    if (_auth == null) {
      throw Exception(
          'Firebase not configured. Please add Firebase configuration.');
    }

    try {
      print('Registering user: $email');

      final UserCredential userCredential =
          await _auth!.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final User? user = userCredential.user;

      if (user != null && displayName != null && displayName.isNotEmpty) {
        await user.updateDisplayName(displayName);
        await user.reload();
        print('Updated display name to: $displayName');
      }

      print('Successfully registered user: ${user?.email}');
      return _auth!.currentUser;
    } on FirebaseAuthException catch (e) {
      print('Registration error: ${e.code} - ${e.message}');

      switch (e.code) {
        case 'email-already-in-use':
          throw Exception(
              'This email is already registered. Please login instead.');
        case 'invalid-email':
          throw Exception('Invalid email address format.');
        case 'weak-password':
          throw Exception(
              'Password is too weak. Please use at least 6 characters.');
        default:
          throw Exception(
              e.message ?? 'Registration failed. Please try again.');
      }
    } catch (e) {
      print('Unexpected registration error: $e');
      throw Exception('An unexpected error occurred during registration.');
    }
  }

  // Sign in user
  Future<User?> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    if (_auth == null) {
      throw Exception(
          'Firebase not configured. Please add Firebase configuration.');
    }

    try {
      print('Signing in user: $email');

      final UserCredential userCredential =
          await _auth!.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      print('Successfully signed in: ${userCredential.user?.email}');
      return userCredential.user;
    } on FirebaseAuthException catch (e) {
      print('Sign in error: ${e.code} - ${e.message}');

      switch (e.code) {
        case 'user-not-found':
          throw Exception(
              'No account found with this email. Please register first.');
        case 'wrong-password':
          throw Exception('Incorrect password. Please try again.');
        case 'invalid-email':
          throw Exception('Invalid email address format.');
        case 'user-disabled':
          throw Exception('This account has been disabled.');
        default:
          throw Exception(e.message ?? 'Login failed. Please try again.');
      }
    } catch (e) {
      print('Unexpected sign in error: $e');
      throw Exception('An unexpected error occurred during login.');
    }
  }

  /// Signs out the current user
  Future<void> signOut() async {
    if (_auth == null) return;

    try {
      print('Signing out user: ${_auth!.currentUser?.email}');
      await _auth!.signOut();
      print('Successfully signed out');
    } catch (e) {
      print('Sign out error: $e');
      throw Exception('Failed to sign out. Please try again.');
    }
  }

  /// Sends a password reset email to the specified address
  Future<void> sendPasswordResetEmail(String email) async {
    if (_auth == null) {
      throw Exception('Firebase not configured.');
    }

    try {
      print('Sending password reset email to: $email');
      await _auth!.sendPasswordResetEmail(email: email);
      print('Password reset email sent successfully');
    } on FirebaseAuthException catch (e) {
      print('Password reset error: ${e.code} - ${e.message}');

      switch (e.code) {
        case 'user-not-found':
          throw Exception('No account found with this email.');
        case 'invalid-email':
          throw Exception('Invalid email address format.');
        default:
          throw Exception(e.message ?? 'Failed to send password reset email.');
      }
    } catch (e) {
      print('Unexpected password reset error: $e');
      throw Exception('An unexpected error occurred.');
    }
  }

  /// Updates the current user's display name
  Future<void> updateDisplayName(String displayName) async {
    if (_auth == null) {
      throw Exception('Firebase not configured.');
    }

    try {
      final user = _auth!.currentUser;
      if (user == null) {
        throw Exception('No user is currently signed in.');
      }

      await user.updateDisplayName(displayName);
      await user.reload();
      print('Display name updated to: $displayName');
    } catch (e) {
      print('Update display name error: $e');
      throw Exception('Failed to update display name.');
    }
  }

  /// Deletes the current user's account (requires recent authentication)
  Future<void> deleteAccount() async {
    if (_auth == null) {
      throw Exception('Firebase not configured.');
    }

    try {
      final user = _auth!.currentUser;
      if (user == null) {
        throw Exception('No user is currently signed in.');
      }

      await user.delete();
      print('User account deleted successfully');
    } on FirebaseAuthException catch (e) {
      if (e.code == 'requires-recent-login') {
        throw Exception(
            'Please sign out and sign in again before deleting your account.');
      }
      throw Exception(e.message ?? 'Failed to delete account.');
    } catch (e) {
      print('Delete account error: $e');
      throw Exception('Failed to delete account.');
    }
  }
}
