import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/movie_model.dart';
import '../utils/constants.dart';

// Firestore Service for favorites
class FirestoreService {
  FirebaseFirestore? _firestore;

  FirestoreService() {
    _firestore = _getFirestore();
  }

  FirebaseFirestore? _getFirestore() {
    try {
      return FirebaseFirestore.instance;
    } catch (e) {
      print('Firestore not available: $e');
      return null;
    }
  }

  // Add movie to favorites
  Future<void> addFavorite(String userId, Movie movie) async {
    if (_firestore == null) {
      print('Firestore not available - skipping favorite');
      return;
    }

    try {
      print(
          'Adding movie to favorites: ${movie.title} for user: $userId'); // Debug log

      // Reference to the user's favorites collection
      // Path: users/{userId}/favorites/{movieId}
      final favoriteRef = _firestore!
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .collection(AppConstants.favoritesCollection)
          .doc(movie.id.toString());

      // Save the movie data to Firestore
      // Using set() to create or update the document
      await favoriteRef.set({
        ...movie.toJson(), // Convert movie to JSON
        'addedAt': FieldValue.serverTimestamp(), // Add timestamp for sorting
      });

      print(
          'Successfully added movie to favorites: ${movie.title}'); // Debug log
    } catch (e) {
      print('Error adding favorite: $e'); // Debug log
      throw Exception('Failed to add movie to favorites: $e');
    }
  }

  // ============================================
  // REMOVE FAVORITE MOVIE
  // Removes a movie from the user's favorites collection
  // ============================================

  /// Removes a movie from the user's favorites in Firestore
  ///
  /// Parameters:
  /// - userId: The current user's ID (from Firebase Auth)
  /// - movieId: The ID of the movie to remove
  ///
  /// Throws: Exception if the operation fails
  Future<void> removeFavorite(String userId, int movieId) async {
    if (_firestore == null) return;

    try {
      print(
          'Removing movie from favorites: $movieId for user: $userId'); // Debug log

      // Reference to the specific favorite document
      final favoriteRef = _firestore!
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .collection(AppConstants.favoritesCollection)
          .doc(movieId.toString());

      // Delete the document from Firestore
      await favoriteRef.delete();

      print('Successfully removed movie from favorites: $movieId'); // Debug log
    } catch (e) {
      print('Error removing favorite: $e'); // Debug log
      throw Exception('Failed to remove movie from favorites: $e');
    }
  }

  // ============================================
  // GET ALL FAVORITE MOVIES
  // Retrieves all favorite movies for a user
  // ============================================

  /// Gets all favorite movies for a user from Firestore
  ///
  /// Parameters:
  /// - userId: The current user's ID (from Firebase Auth)
  ///
  /// Returns: List of Movie objects
  ///
  /// Throws: Exception if the operation fails
  Future<List<Movie>> getFavorites(String userId) async {
    if (_firestore == null) return [];

    try {
      print('Fetching favorites for user: $userId'); // Debug log

      // Reference to the user's favorites collection
      final favoritesRef = _firestore!
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .collection(AppConstants.favoritesCollection);

      // Get all documents in the favorites collection
      // OrderBy addedAt to show most recently added first
      final QuerySnapshot snapshot =
          await favoritesRef.orderBy('addedAt', descending: true).get();

      // Convert each document to a Movie object
      final List<Movie> favorites = snapshot.docs.map((doc) {
        // Get the document data as a Map
        final data = doc.data() as Map<String, dynamic>;

        // Convert to Movie object
        return Movie.fromJson(data);
      }).toList();

      print('Successfully fetched ${favorites.length} favorites'); // Debug log

      return favorites;
    } catch (e) {
      print('Error fetching favorites: $e'); // Debug log
      throw Exception('Failed to fetch favorites: $e');
    }
  }

  // ============================================
  // CHECK IF MOVIE IS FAVORITE
  // Checks if a specific movie is in the user's favorites
  // ============================================

  /// Checks if a movie is in the user's favorites
  ///
  /// Parameters:
  /// - userId: The current user's ID (from Firebase Auth)
  /// - movieId: The ID of the movie to check
  ///
  /// Returns: true if the movie is a favorite, false otherwise
  Future<bool> isFavorite(String userId, int movieId) async {
    if (_firestore == null) return false;

    try {
      // Reference to the specific favorite document
      final favoriteRef = _firestore!
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .collection(AppConstants.favoritesCollection)
          .doc(movieId.toString());

      // Check if the document exists
      final DocumentSnapshot doc = await favoriteRef.get();

      return doc.exists;
    } catch (e) {
      print('Error checking favorite status: $e'); // Debug log
      return false; // Return false on error
    }
  }

  // ============================================
  // STREAM FAVORITES
  // Real-time stream of favorite movies
  // ============================================

  /// Returns a real-time stream of the user's favorite movies
  /// Updates automatically when favorites change
  ///
  /// Parameters:
  /// - userId: The current user's ID (from Firebase Auth)
  ///
  /// Returns: Stream of List<Movie>
  Stream<List<Movie>> streamFavorites(String userId) {
    try {
      // Reference to the user's favorites collection
      final favoritesRef = _firestore!
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .collection(AppConstants.favoritesCollection);

      // Return a stream that converts snapshots to Movie objects
      return favoritesRef
          .orderBy('addedAt', descending: true)
          .snapshots()
          .map((snapshot) {
        return snapshot.docs.map((doc) {
          final data = doc.data();
          return Movie.fromJson(data);
        }).toList();
      });
    } catch (e) {
      print('Error streaming favorites: $e'); // Debug log
      // Return an empty stream on error
      return Stream.value([]);
    }
  }

  // ============================================
  // CLEAR ALL FAVORITES
  // Removes all favorite movies for a user
  // ============================================

  /// Clears all favorite movies for a user
  /// Useful when a user wants to start fresh
  ///
  /// Parameters:
  /// - userId: The current user's ID (from Firebase Auth)
  Future<void> clearAllFavorites(String userId) async {
    if (_firestore == null) return;

    try {
      print('Clearing all favorites for user: $userId'); // Debug log

      // Get all favorite documents
      final favoritesRef = _firestore!
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .collection(AppConstants.favoritesCollection);

      final QuerySnapshot snapshot = await favoritesRef.get();

      // Create a batch to delete all documents at once
      final WriteBatch batch = _firestore!.batch();

      for (var doc in snapshot.docs) {
        batch.delete(doc.reference);
      }

      // Commit the batch deletion
      await batch.commit();

      print('Successfully cleared all favorites'); // Debug log
    } catch (e) {
      print('Error clearing favorites: $e'); // Debug log
      throw Exception('Failed to clear favorites: $e');
    }
  }

  // ============================================
  // GET FAVORITES COUNT
  // Gets the total number of favorite movies
  // ============================================

  /// Gets the total count of favorite movies for a user
  ///
  /// Parameters:
  /// - userId: The current user's ID (from Firebase Auth)
  ///
  /// Returns: Number of favorite movies
  Future<int> getFavoritesCount(String userId) async {
    if (_firestore == null) return 0;

    try {
      final favoritesRef = _firestore!
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .collection(AppConstants.favoritesCollection);

      final QuerySnapshot snapshot = await favoritesRef.get();

      return snapshot.docs.length;
    } catch (e) {
      print('Error getting favorites count: $e'); // Debug log
      return 0;
    }
  }
}
