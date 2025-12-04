// Movie data model
class Movie {
  final int id;
  final String title;
  final String originalTitle;
  final String overview;
  final String? posterPath;
  final String? backdropPath;
  final double voteAverage;
  final int voteCount;
  final String releaseDate;
  final List<int> genreIds;
  final double popularity;
  final bool adult;
  final String originalLanguage;

  Movie({
    required this.id,
    required this.title,
    required this.originalTitle,
    required this.overview,
    this.posterPath,
    this.backdropPath,
    required this.voteAverage,
    required this.voteCount,
    required this.releaseDate,
    required this.genreIds,
    required this.popularity,
    required this.adult,
    required this.originalLanguage,
  });

  // ============================================
  // JSON SERIALIZATION
  // Methods to convert between JSON and Movie objects
  // ============================================

  /// Creates a Movie object from JSON data
  /// Used when parsing API responses from TMDB
  ///
  /// Example JSON from TMDB:
  /// {
  ///   "id": 550,
  ///   "title": "Fight Club",
  ///   "overview": "A ticking-time-bomb...",
  ///   "poster_path": "/pB8BM7pdSp6B6Ih7QZ4DrQ3PmJK.jpg",
  ///   ...
  /// }
  factory Movie.fromJson(Map<String, dynamic> json) {
    return Movie(
      id: json['id'] ?? 0,
      title: json['title'] ?? 'Unknown Title',
      originalTitle: json['original_title'] ?? '',
      overview: json['overview'] ?? 'No overview available',
      posterPath: json['poster_path'], // Can be null
      backdropPath: json['backdrop_path'], // Can be null
      voteAverage: (json['vote_average'] ?? 0).toDouble(),
      voteCount: json['vote_count'] ?? 0,
      releaseDate: json['release_date'] ?? '',
      genreIds: List<int>.from(json['genre_ids'] ?? []),
      popularity: (json['popularity'] ?? 0).toDouble(),
      adult: json['adult'] ?? false,
      originalLanguage: json['original_language'] ?? '',
    );
  }

  /// Converts a Movie object to JSON
  /// Used when storing movies in Firestore (for favorites)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'original_title': originalTitle,
      'overview': overview,
      'poster_path': posterPath,
      'backdrop_path': backdropPath,
      'vote_average': voteAverage,
      'vote_count': voteCount,
      'release_date': releaseDate,
      'genre_ids': genreIds,
      'popularity': popularity,
      'adult': adult,
      'original_language': originalLanguage,
    };
  }

  // ============================================
  // HELPER METHODS
  // Utility methods for working with movie data
  // ============================================

  /// Returns the full URL for the poster image
  /// TMDB provides only the path, we need to add the base URL
  ///
  /// Image sizes available:
  /// - w92, w154, w185, w342, w500, w780, original
  /// Using w500 for good quality/size balance
  String? get posterUrl {
    if (posterPath == null) return null;
    return 'https://image.tmdb.org/t/p/w500$posterPath';
  }

  /// Returns the full URL for the backdrop image
  /// Used for movie details screen background
  String? get backdropUrl {
    if (backdropPath == null) return null;
    return 'https://image.tmdb.org/t/p/w1280$backdropPath';
  }

  /// Returns a formatted release year
  /// Example: "2023-05-12" -> "2023"
  String get releaseYear {
    if (releaseDate.isEmpty) return 'Unknown';
    return releaseDate.split('-').first;
  }

  /// Returns a formatted rating string
  /// Example: 8.5 -> "8.5/10"
  String get formattedRating {
    return '${voteAverage.toStringAsFixed(1)}/10';
  }

  /// Returns true if the movie has a valid poster
  bool get hasPoster {
    return posterPath != null && posterPath!.isNotEmpty;
  }

  /// Returns true if the movie has a valid backdrop
  bool get hasBackdrop {
    return backdropPath != null && backdropPath!.isNotEmpty;
  }

  // ============================================
  // COMPARISON & EQUALITY
  // For comparing movies and using in collections
  // ============================================

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Movie && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'Movie(id: $id, title: $title, rating: $voteAverage)';
  }
}
