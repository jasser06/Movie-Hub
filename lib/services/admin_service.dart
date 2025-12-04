import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/collection_model.dart';

// Admin Firestore Service
class AdminService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Create new collection
  Future<String> createCollection(MovieCollection collection) async {
    try {
      final docRef = await _firestore.collection('movieCollections').add(
            collection.toJson(),
          );

      print('Created collection: ${docRef.id}');
      return docRef.id;
    } catch (e) {
      print('Error creating collection: $e');
      throw Exception('Failed to create collection');
    }
  }

  // Get all collections
  Future<List<MovieCollection>> getAllCollections() async {
    try {
      final querySnapshot = await _firestore
          .collection('movieCollections')
          .orderBy('createdAt', descending: true)
          .get();

      final collections = querySnapshot.docs
          .map((doc) => MovieCollection.fromFirestore(doc))
          .toList();

      // Sort by order field in memory
      collections.sort((a, b) => a.order.compareTo(b.order));

      return collections;
    } catch (e) {
      print('Error getting collections: $e');
      return [];
    }
  }

  /// Gets visible collections only (for users)
  Future<List<MovieCollection>> getVisibleCollections() async {
    try {
      final querySnapshot = await _firestore
          .collection('movieCollections')
          .where('isVisible', isEqualTo: true)
          .get();

      final collections = querySnapshot.docs
          .map((doc) => MovieCollection.fromFirestore(doc))
          .toList();

      // Sort by order field in memory
      collections.sort((a, b) => a.order.compareTo(b.order));

      return collections;
    } catch (e) {
      print('Error getting visible collections: $e');
      return [];
    }
  }

  /// Gets a single collection by ID
  Future<MovieCollection?> getCollectionById(String collectionId) async {
    try {
      final doc = await _firestore
          .collection('movieCollections')
          .doc(collectionId)
          .get();

      if (doc.exists) {
        return MovieCollection.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      print('Error getting collection: $e');
      return null;
    }
  }

  /// Updates an existing collection
  Future<void> updateCollection(
    String collectionId,
    MovieCollection collection,
  ) async {
    try {
      await _firestore
          .collection('movieCollections')
          .doc(collectionId)
          .update(collection.toJson());

      print('Updated collection: $collectionId');
    } catch (e) {
      print('Error updating collection: $e');
      throw Exception('Failed to update collection');
    }
  }

  /// Deletes a collection
  Future<void> deleteCollection(String collectionId) async {
    try {
      await _firestore
          .collection('movieCollections')
          .doc(collectionId)
          .delete();

      print('Deleted collection: $collectionId');
    } catch (e) {
      print('Error deleting collection: $e');
      throw Exception('Failed to delete collection');
    }
  }

  /// Adds a movie to a collection
  Future<void> addMovieToCollection(String collectionId, int movieId) async {
    try {
      await _firestore.collection('movieCollections').doc(collectionId).update({
        'movieIds': FieldValue.arrayUnion([movieId]),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      print('Added movie $movieId to collection $collectionId');
    } catch (e) {
      print('Error adding movie to collection: $e');
      throw Exception('Failed to add movie to collection');
    }
  }

  /// Removes a movie from a collection
  Future<void> removeMovieFromCollection(
    String collectionId,
    int movieId,
  ) async {
    try {
      await _firestore.collection('movieCollections').doc(collectionId).update({
        'movieIds': FieldValue.arrayRemove([movieId]),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      print('Removed movie $movieId from collection $collectionId');
    } catch (e) {
      print('Error removing movie from collection: $e');
      throw Exception('Failed to remove movie from collection');
    }
  }
}
