// collection_model.dart
// Data model for admin-created movie collections
// Represents curated lists like "Staff Picks", "Hidden Gems", etc.

import 'package:cloud_firestore/cloud_firestore.dart';

/// MovieCollection Model
/// Represents a curated collection of movies created by admin
///
/// Properties:
/// - id: Unique collection ID
/// - name: Collection name (e.g., "Staff Picks")
/// - description: Collection description
/// - movieIds: List of TMDB movie IDs in this collection
/// - createdAt: When collection was created
/// - updatedAt: Last modification time
/// - isVisible: Whether users can see this collection
/// - order: Display order on home screen
class MovieCollection {
  final String id;
  final String name;
  final String description;
  final List<int> movieIds;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isVisible;
  final int order;

  MovieCollection({
    required this.id,
    required this.name,
    required this.description,
    required this.movieIds,
    required this.createdAt,
    required this.updatedAt,
    this.isVisible = true,
    this.order = 0,
  });

  /// Creates a MovieCollection from Firestore document
  factory MovieCollection.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return MovieCollection(
      id: doc.id,
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      movieIds: List<int>.from(data['movieIds'] ?? []),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
      isVisible: data['isVisible'] ?? true,
      order: data['order'] ?? 0,
    );
  }

  /// Creates a MovieCollection from JSON
  factory MovieCollection.fromJson(Map<String, dynamic> json) {
    return MovieCollection(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      movieIds: List<int>.from(json['movieIds'] ?? []),
      createdAt: json['createdAt'] is Timestamp
          ? (json['createdAt'] as Timestamp).toDate()
          : DateTime.parse(
              json['createdAt'] ?? DateTime.now().toIso8601String()),
      updatedAt: json['updatedAt'] is Timestamp
          ? (json['updatedAt'] as Timestamp).toDate()
          : DateTime.parse(
              json['updatedAt'] ?? DateTime.now().toIso8601String()),
      isVisible: json['isVisible'] ?? true,
      order: json['order'] ?? 0,
    );
  }

  /// Converts MovieCollection to JSON for Firestore
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'movieIds': movieIds,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'isVisible': isVisible,
      'order': order,
    };
  }

  /// Creates a copy with updated fields
  MovieCollection copyWith({
    String? id,
    String? name,
    String? description,
    List<int>? movieIds,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isVisible,
    int? order,
  }) {
    return MovieCollection(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      movieIds: movieIds ?? this.movieIds,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isVisible: isVisible ?? this.isVisible,
      order: order ?? this.order,
    );
  }
}
