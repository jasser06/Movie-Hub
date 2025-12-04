// favorites_provider.dart
// State management for favorite movies using Provider pattern
// Manages user's favorite movies with Cloud Firestore integration
// Syncs favorites across devices in real-time

import 'package:flutter/foundation.dart';
import '../models/movie_model.dart';
import '../services/firestore_service.dart';

/// FavoritesProvider class
/// Manages favorite movies state using ChangeNotifier
/// Used with Provider package for state management
///
/// Responsibilities:
/// - Track user's favorite movies
/// - Add/remove favorites
/// - Sync with Cloud Firestore
/// - Check if a movie is favorited
class FavoritesProvider with ChangeNotifier {
  // ============================================
  // SERVICES & STATE
  // ============================================

  final FirestoreService _firestoreService = FirestoreService();

  /// List of favorite movies
  List<Movie> _favorites = [];

  /// Set of favorite movie IDs for quick lookup
  /// Using a Set for O(1) lookup performance
  Set<int> _favoriteIds = {};

  /// Loading state for favorites operations
  bool _isLoading = false;

  /// Error message from last operation
  String? _errorMessage;

  // ============================================
  // GETTERS
  // Expose state to the UI
  // ============================================

  /// Returns the list of favorite movies
  List<Movie> get favorites => _favorites;

  /// Returns the count of favorite movies
  int get favoritesCount => _favorites.length;

  /// Returns true if favorites are loading
  bool get isLoading => _isLoading;

  /// Returns the last error message (null if no error)
  String? get errorMessage => _errorMessage;

  /// Returns true if there are no favorites
  bool get isEmpty => _favorites.isEmpty;

  /// Returns true if there are favorites
  bool get isNotEmpty => _favorites.isNotEmpty;

  // ============================================
  // CHECK IF MOVIE IS FAVORITE
  // Fast lookup using Set for O(1) performance
  // ============================================

  /// Checks if a movie is in favorites
  /// Uses Set for fast O(1) lookup
  ///
  /// Parameters:
  /// - movieId: The movie ID to check
  ///
  /// Returns: true if the movie is favorited, false otherwise
  ///
  /// Usage in UI:
  /// ```dart
  /// final isFavorite = favoritesProvider.isFavorite(movie.id);
  /// Icon(isFavorite ? Icons.favorite : Icons.favorite_border)
  /// ```
  bool isFavorite(int movieId) {
    return _favoriteIds.contains(movieId);
  }

  // ============================================
  // LOAD FAVORITES
  // Fetches all favorites from Firestore
  // ============================================

  /// Loads all favorite movies from Firestore
  /// Should be called when user logs in or when favorites screen is opened
  ///
  /// Parameters:
  /// - userId: The current user's ID (from Firebase Auth)
  ///
  /// Usage in UI:
  /// ```dart
  /// final favoritesProvider = Provider.of<FavoritesProvider>(context, listen: false);
  /// await favoritesProvider.loadFavorites(userId);
  /// ```
  Future<void> loadFavorites(String userId) async {
    try {
      print('Loading favorites for user: $userId');

      // Fetch favorites from Firestore
      final favorites = await _firestoreService.getFavorites(userId);

      // Update state with fetched favorites
      _favorites = favorites;

      // Build the favorite IDs set for quick lookup
      _favoriteIds = favorites.map((movie) => movie.id).toSet();

      // Clear loading and error state
      _isLoading = false;
      _errorMessage = null;

      print('Loaded ${favorites.length} favorites');

      // Notify listeners once with all updates
      notifyListeners();
    } catch (e) {
      // Handle errors
      print('Error loading favorites: $e'); // Debug log

      _errorMessage = 'Failed to load favorites. Please try again.';
      _isLoading = false;

      notifyListeners();
    }
  }

  // ============================================
  // ADD FAVORITE
  // Adds a movie to favorites
  // ============================================

  /// Adds a movie to favorites
  /// Saves to Firestore and updates local state
  ///
  /// Parameters:
  /// - userId: The current user's ID (from Firebase Auth)
  /// - movie: The movie to add to favorites
  ///
  /// Returns: true if successful, false otherwise
  ///
  /// Usage in UI:
  /// ```dart
  /// final success = await favoritesProvider.addFavorite(userId, movie);
  /// if (success) {
  ///   ScaffoldMessenger.of(context).showSnackBar(
  ///     SnackBar(content: Text('Added to favorites')),
  ///   );
  /// }
  /// ```
  Future<bool> addFavorite(String userId, Movie movie) async {
    try {
      print('Adding movie to favorites: ${movie.title}'); // Debug log

      // Check if already favorited to avoid duplicates
      if (isFavorite(movie.id)) {
        print('Movie already in favorites'); // Debug log
        return true; // Already favorited, consider it a success
      }

      // Add to Firestore
      await _firestoreService.addFavorite(userId, movie);

      // Update local state
      _favorites.insert(0, movie); // Add to beginning of list
      _favoriteIds.add(movie.id);

      // Clear any previous error
      _errorMessage = null;

      print('Successfully added to favorites: ${movie.title}'); // Debug log

      // Notify listeners to rebuild UI
      notifyListeners();

      return true;
    } catch (e) {
      // Handle errors
      print('Error adding favorite: $e'); // Debug log

      _errorMessage = 'Failed to add to favorites. Please try again.';
      notifyListeners();

      return false;
    }
  }

  // ============================================
  // REMOVE FAVORITE
  // Removes a movie from favorites
  // ============================================

  /// Removes a movie from favorites
  /// Deletes from Firestore and updates local state
  ///
  /// Parameters:
  /// - userId: The current user's ID (from Firebase Auth)
  /// - movieId: The ID of the movie to remove
  ///
  /// Returns: true if successful, false otherwise
  ///
  /// Usage in UI:
  /// ```dart
  /// final success = await favoritesProvider.removeFavorite(userId, movieId);
  /// if (success) {
  ///   ScaffoldMessenger.of(context).showSnackBar(
  ///     SnackBar(content: Text('Removed from favorites')),
  ///   );
  /// }
  /// ```
  Future<bool> removeFavorite(String userId, int movieId) async {
    try {
      print('Removing movie from favorites: $movieId'); // Debug log

      // Remove from Firestore
      await _firestoreService.removeFavorite(userId, movieId);

      // Update local state
      _favorites.removeWhere((movie) => movie.id == movieId);
      _favoriteIds.remove(movieId);

      // Clear any previous error
      _errorMessage = null;

      print('Successfully removed from favorites: $movieId'); // Debug log

      // Notify listeners to rebuild UI
      notifyListeners();

      return true;
    } catch (e) {
      // Handle errors
      print('Error removing favorite: $e'); // Debug log

      _errorMessage = 'Failed to remove from favorites. Please try again.';
      notifyListeners();

      return false;
    }
  }

  // ============================================
  // TOGGLE FAVORITE
  // Adds or removes a movie from favorites
  // ============================================

  /// Toggles a movie's favorite status
  /// If movie is favorited, removes it. If not favorited, adds it.
  ///
  /// Parameters:
  /// - userId: The current user's ID (from Firebase Auth)
  /// - movie: The movie to toggle
  ///
  /// Returns: true if successful, false otherwise
  ///
  /// Usage in UI:
  /// ```dart
  /// IconButton(
  ///   icon: Icon(
  ///     favoritesProvider.isFavorite(movie.id)
  ///       ? Icons.favorite
  ///       : Icons.favorite_border,
  ///   ),
  ///   onPressed: () {
  ///     favoritesProvider.toggleFavorite(userId, movie);
  ///   },
  /// )
  /// ```
  Future<bool> toggleFavorite(String userId, Movie movie) async {
    if (isFavorite(movie.id)) {
      // Remove from favorites
      return await removeFavorite(userId, movie.id);
    } else {
      // Add to favorites
      return await addFavorite(userId, movie);
    }
  }

  // ============================================
  // CLEAR ALL FAVORITES
  // Removes all favorites
  // ============================================

  /// Clears all favorite movies
  /// Useful for logout or reset functionality
  ///
  /// Parameters:
  /// - userId: The current user's ID (from Firebase Auth)
  Future<void> clearAllFavorites(String userId) async {
    try {
      print('Clearing all favorites for user: $userId'); // Debug log

      // Clear from Firestore
      await _firestoreService.clearAllFavorites(userId);

      // Clear local state
      _favorites = [];
      _favoriteIds = {};

      _errorMessage = null;

      print('Successfully cleared all favorites'); // Debug log

      notifyListeners();
    } catch (e) {
      print('Error clearing favorites: $e'); // Debug log

      _errorMessage = 'Failed to clear favorites.';
      notifyListeners();
    }
  }

  // ============================================
  // CLEAR LOCAL STATE
  // Clears favorites from memory (e.g., on logout)
  // ============================================

  /// Clears favorites from local state only (not from Firestore)
  /// Used when user logs out to clear cached data
  void clearLocalFavorites() {
    _favorites = [];
    _favoriteIds = {};
    _errorMessage = null;
    notifyListeners();
  }

  // ============================================
  // REFRESH FAVORITES
  // Reloads favorites from Firestore
  // ============================================

  /// Refreshes favorites from Firestore
  /// Useful for pull-to-refresh functionality
  ///
  /// Parameters:
  /// - userId: The current user's ID (from Firebase Auth)
  Future<void> refreshFavorites(String userId) async {
    await loadFavorites(userId);
  }
}
