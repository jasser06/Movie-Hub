// admin_helper.dart
// Helper functions for admin access control
// Determines if a user has admin privileges

/// AdminHelper
/// Provides admin access control functionality
///
/// Admin users are defined by their email addresses
/// Can be extended to use Firestore for dynamic admin management
class AdminHelper {
  // List of admin email addresses
  // TODO: Move to Firestore for dynamic management
  static const List<String> _adminEmails = [
    'jassersaad15@gmail.com', // Your email
    'admin@moviehub.com',
    // Add more admin emails here
  ];

  /// Checks if a user email is an admin
  ///
  /// Parameters:
  /// - email: User's email address
  ///
  /// Returns: true if user is admin, false otherwise
  ///
  /// Usage:
  /// ```dart
  /// final isAdmin = AdminHelper.isAdmin(user.email);
  /// if (isAdmin) {
  ///   // Show admin features
  /// }
  /// ```
  static bool isAdmin(String? email) {
    if (email == null || email.isEmpty) return false;
    return _adminEmails.contains(email.toLowerCase());
  }

  /// Checks if current user is admin using AuthProvider
  ///
  /// Usage:
  /// ```dart
  /// final authProvider = Provider.of<AuthProvider>(context);
  /// final isAdmin = AdminHelper.isCurrentUserAdmin(authProvider);
  /// ```
  static bool isCurrentUserAdmin(dynamic authProvider) {
    try {
      final email = authProvider?.user?.email;
      return isAdmin(email);
    } catch (e) {
      print('Error checking admin status: $e');
      return false;
    }
  }

  /// Returns list of admin emails (for display purposes)
  static List<String> get adminEmails => List.unmodifiable(_adminEmails);

  /// Checks if user has permission for specific admin actions
  /// Can be extended for role-based access control
  ///
  /// Permissions:
  /// - manage_collections: Create, edit, delete collections
  /// - manage_users: View and manage user accounts
  /// - view_analytics: Access analytics and stats
  static bool hasPermission(String? email, String permission) {
    if (!isAdmin(email)) return false;

    // Currently all admins have all permissions
    // Can be extended with role-based permissions
    switch (permission) {
      case 'manage_collections':
      case 'manage_users':
      case 'view_analytics':
        return true;
      default:
        return false;
    }
  }
}
