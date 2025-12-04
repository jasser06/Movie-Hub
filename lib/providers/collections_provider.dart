// collections_provider.dart
// State management for movie collections
// Handles CRUD operations and state updates for collections

import 'package:flutter/foundation.dart';
import '../models/collection_model.dart';
import '../services/admin_service.dart';

/// CollectionsProvider
/// Manages movie collections state using ChangeNotifier
///
/// Responsibilities:
/// - Load and cache collections
/// - Create, update, delete collections (admin only)
/// - Notify UI of changes
class CollectionsProvider with ChangeNotifier {
  final AdminService _adminService = AdminService();

  /// All collections (admin view)
  List<MovieCollection> _allCollections = [];

  /// Visible collections only (user view)
  List<MovieCollection> _visibleCollections = [];

  /// Currently selected collection for details view
  MovieCollection? _selectedCollection;

  /// Loading state
  bool _isLoading = false;

  /// Error message
  String? _errorMessage;

  // ============================================
  // GETTERS
  // ============================================

  /// Returns all collections (for admin)
  List<MovieCollection> get allCollections => _allCollections;

  /// Returns visible collections (for users)
  List<MovieCollection> get visibleCollections => _visibleCollections;

  /// Returns selected collection
  MovieCollection? get selectedCollection => _selectedCollection;

  /// Returns loading state
  bool get isLoading => _isLoading;

  /// Returns error message
  String? get errorMessage => _errorMessage;

  /// Returns true if no collections exist
  bool get isEmpty => _allCollections.isEmpty;

  // ============================================
  // LOAD COLLECTIONS
  // ============================================

  /// Loads all collections (admin)
  Future<void> loadAllCollections() async {
    try {
      _isLoading = true;
      _errorMessage = null;

      _allCollections = await _adminService.getAllCollections();

      _isLoading = false;
      print('Loaded ${_allCollections.length} collections');
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to load collections: $e';
      _isLoading = false;
      print('Error loading collections: $e');
      notifyListeners();
    }
  }

  /// Loads visible collections only (users)
  Future<void> loadVisibleCollections() async {
    try {
      _isLoading = true;
      _errorMessage = null;

      _visibleCollections = await _adminService.getVisibleCollections();

      _isLoading = false;
      print('Loaded ${_visibleCollections.length} visible collections');
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to load visible collections: $e';
      _isLoading = false;
      print('Error loading visible collections: $e');
      notifyListeners();
    }
  }

  /// Sets selected collection for details view
  void setSelectedCollection(MovieCollection collection) {
    _selectedCollection = collection;
    notifyListeners();
  }

  // ============================================
  // CREATE COLLECTION
  // ============================================

  /// Creates a new collection
  /// Returns true if successful
  Future<bool> createCollection({
    required String name,
    required String description,
    List<int>? movieIds,
    bool isVisible = true,
    int order = 0,
  }) async {
    try {
      final collection = MovieCollection(
        id: '', // Will be set by Firestore
        name: name,
        description: description,
        movieIds: movieIds ?? [],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        isVisible: isVisible,
        order: order,
      );

      final collectionId = await _adminService.createCollection(collection);
      print('Created collection with ID: $collectionId');

      // Reload collections
      await loadAllCollections();

      return true;
    } catch (e) {
      _errorMessage = 'Failed to create collection: $e';
      print('Error creating collection: $e');
      notifyListeners();
      return false;
    }
  }

  // ============================================
  // UPDATE COLLECTION
  // ============================================

  /// Updates an existing collection
  /// Returns true if successful
  Future<bool> updateCollection(MovieCollection collection) async {
    try {
      final updatedCollection = collection.copyWith(
        updatedAt: DateTime.now(),
      );

      await _adminService.updateCollection(
        collection.id,
        updatedCollection,
      );

      print('Updated collection: ${collection.id}');

      // Reload collections
      await loadAllCollections();

      return true;
    } catch (e) {
      _errorMessage = 'Failed to update collection: $e';
      print('Error updating collection: $e');
      notifyListeners();
      return false;
    }
  }

  // ============================================
  // DELETE COLLECTION
  // ============================================

  /// Deletes a collection
  /// Returns true if successful
  Future<bool> deleteCollection(String collectionId) async {
    try {
      await _adminService.deleteCollection(collectionId);

      print('Deleted collection: $collectionId');

      // Remove from local state
      _allCollections.removeWhere((c) => c.id == collectionId);
      _visibleCollections.removeWhere((c) => c.id == collectionId);

      notifyListeners();

      return true;
    } catch (e) {
      _errorMessage = 'Failed to delete collection: $e';
      print('Error deleting collection: $e');
      notifyListeners();
      return false;
    }
  }

  // ============================================
  // ADD/REMOVE MOVIES FROM COLLECTION
  // ============================================

  /// Adds a movie to a collection
  Future<bool> addMovieToCollection(String collectionId, int movieId) async {
    try {
      await _adminService.addMovieToCollection(collectionId, movieId);

      // Update local state
      final index = _allCollections.indexWhere((c) => c.id == collectionId);
      if (index != -1) {
        final collection = _allCollections[index];
        final updatedMovieIds = [...collection.movieIds, movieId];
        _allCollections[index] = collection.copyWith(
          movieIds: updatedMovieIds,
          updatedAt: DateTime.now(),
        );
      }

      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to add movie: $e';
      print('Error adding movie to collection: $e');
      notifyListeners();
      return false;
    }
  }

  /// Removes a movie from a collection
  Future<bool> removeMovieFromCollection(
    String collectionId,
    int movieId,
  ) async {
    try {
      await _adminService.removeMovieFromCollection(collectionId, movieId);

      // Update local state
      final index = _allCollections.indexWhere((c) => c.id == collectionId);
      if (index != -1) {
        final collection = _allCollections[index];
        final updatedMovieIds =
            collection.movieIds.where((id) => id != movieId).toList();
        _allCollections[index] = collection.copyWith(
          movieIds: updatedMovieIds,
          updatedAt: DateTime.now(),
        );
      }

      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to remove movie: $e';
      print('Error removing movie from collection: $e');
      notifyListeners();
      return false;
    }
  }

  // ============================================
  // CLEAR STATE
  // ============================================

  /// Clears all collections from local state
  void clearCollections() {
    _allCollections = [];
    _visibleCollections = [];
    _selectedCollection = null;
    _errorMessage = null;
    notifyListeners();
  }
}
