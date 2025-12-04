import 'package:flutter/material.dart';

import '../screens/splash_screen.dart';
import '../screens/login_screen.dart';
import '../screens/register_screen.dart';
import '../screens/home_screen.dart';
import '../screens/movie_details_screen.dart';
import '../screens/search_screen.dart';
import '../screens/favorites_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/about_screen.dart';
import '../screens/admin/admin_dashboard.dart';
import '../screens/admin/manage_collections.dart';
import '../screens/admin/create_collection.dart';
import '../screens/admin/edit_collection.dart';
import '../screens/collection_details_screen.dart';

// App routes
class AppRoutes {
  AppRoutes._();

  // Route names
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String movieDetails = '/movie-details';

  /// Search screen route - Search for movies by title
  static const String search = '/search';

  /// Favorites screen route - Shows user's favorite movies
  static const String favorites = '/favorites';

  /// Profile screen route - User profile and info
  static const String profile = '/profile';

  /// Settings screen route - App settings and preferences
  static const String settings = '/settings';

  /// About screen route - About the app and developers
  static const String about = '/about';

  /// Collection details route - View movies in a collection (user-facing)
  static const String collectionDetails = '/collection-details';

  /// Admin dashboard route - Admin control panel
  static const String adminDashboard = '/admin/dashboard';

  /// Manage collections route - Admin collections management
  static const String manageCollections = '/admin/collections';

  /// Create collection route - Admin create new collection
  static const String createCollection = '/admin/collections/create';

  /// Edit collection route - Admin edit existing collection
  static const String editCollection = '/admin/collections/edit';

  // ============================================
  // ROUTE MAP
  // Maps route names to their corresponding screens
  // Used by MaterialApp's routes property
  // ============================================

  static Map<String, WidgetBuilder> get routes {
    return {
      // Authentication & Onboarding
      splash: (context) => const SplashScreen(),
      login: (context) => const LoginScreen(),
      register: (context) => const RegisterScreen(),

      // Main Navigation Screens
      home: (context) => const HomeScreen(),
      search: (context) => const SearchScreen(),
      favorites: (context) => const FavoritesScreen(),

      // Detail Screens
      movieDetails: (context) => const MovieDetailsScreen(),

      // Drawer Screens
      profile: (context) => const ProfileScreen(),
      settings: (context) => const SettingsScreen(),
      about: (context) => const AboutScreen(),

      // Admin Screens
      adminDashboard: (context) => const AdminDashboard(),
      manageCollections: (context) => const ManageCollections(),
      createCollection: (context) => const CreateCollection(),
    };
  }

  // ============================================
  // NAVIGATION HELPER METHODS
  // Helper methods for common navigation patterns
  // Makes navigation code more readable
  // ============================================

  /// Navigate to a new screen and remove all previous routes
  /// Useful for login/logout flows
  static void navigateAndRemoveUntil(BuildContext context, String routeName) {
    Navigator.of(context).pushNamedAndRemoveUntil(
      routeName,
      (Route<dynamic> route) => false,
    );
  }

  /// Navigate to a new screen and replace the current one
  /// Useful when you don't want users to go back
  static void navigateAndReplace(BuildContext context, String routeName) {
    Navigator.of(context).pushReplacementNamed(routeName);
  }

  /// Navigate to a new screen normally (can go back)
  static void navigateTo(BuildContext context, String routeName,
      {Object? arguments}) {
    Navigator.of(context).pushNamed(routeName, arguments: arguments);
  }

  // ============================================
  // ROUTE GENERATOR
  // Handles routes that require arguments
  // ============================================

  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case collectionDetails:
        final collection = settings.arguments;
        return MaterialPageRoute(
          builder: (context) =>
              CollectionDetailsScreen(collection: collection as dynamic),
        );

      case editCollection:
        final collection = settings.arguments;
        return MaterialPageRoute(
          builder: (context) =>
              EditCollectionScreen(collection: collection as dynamic),
        );

      default:
        return null; // Let the default routes handle it
    }
  }

  /// Go back to the previous screen
  static void goBack(BuildContext context) {
    Navigator.of(context).pop();
  }
}
