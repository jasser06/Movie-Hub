// constants.dart
// Application-wide constants
// Stores API keys, base URLs, and other configuration values
// IMPORTANT: Never commit API keys to version control in production!

/// AppConstants class
/// Centralized storage for all app constants
class AppConstants {
  // Private constructor to prevent instantiation
  AppConstants._();

  // ============================================
  // TMDB API CONFIGURATION
  // The Movie Database (TMDB) API settings
  // ============================================

  /// TMDB API Key - get yours from https://www.themoviedb.org/settings/api
  static const String tmdbApiKey = 'f63f21ee89d76f23991d419f5ed904dc';

  /// TMDB API Base URL
  /// All API requests are made to this base URL
  static const String tmdbBaseUrl = 'https://api.themoviedb.org/3';

  /// TMDB Image Base URL
  /// Base URL for loading movie posters and backdrops
  static const String tmdbImageBaseUrl = 'https://image.tmdb.org/t/p';

  // ============================================
  // API ENDPOINTS
  // Specific endpoints for different TMDB API calls
  // ============================================

  /// Get popular movies endpoint
  /// Returns a list of current popular movies
  static const String popularMoviesEndpoint = '/movie/popular';

  /// Get top rated movies endpoint
  /// Returns a list of top rated movies
  static const String topRatedMoviesEndpoint = '/movie/top_rated';

  /// Get now playing movies endpoint
  /// Returns movies currently in theaters
  static const String nowPlayingMoviesEndpoint = '/movie/now_playing';

  /// Get upcoming movies endpoint
  /// Returns upcoming movie releases
  static const String upcomingMoviesEndpoint = '/movie/upcoming';

  /// Search movies endpoint
  /// Used to search for movies by title
  /// Requires 'query' parameter
  static const String searchMoviesEndpoint = '/search/movie';

  /// Get movie details endpoint
  /// Returns detailed information about a specific movie
  /// Requires movie ID in path: /movie/{movie_id}
  static const String movieDetailsEndpoint = '/movie';

  // ============================================
  // IMAGE SIZES
  // Different image sizes available from TMDB
  // ============================================

  /// Poster image sizes
  static const String posterSizeW92 = '/w92'; // Very small
  static const String posterSizeW154 = '/w154'; // Small
  static const String posterSizeW185 = '/w185'; // Medium-small
  static const String posterSizeW342 = '/w342'; // Medium
  static const String posterSizeW500 = '/w500'; // Large (default)
  static const String posterSizeW780 = '/w780'; // Extra large
  static const String posterSizeOriginal = '/original'; // Full size

  /// Backdrop image sizes
  static const String backdropSizeW300 = '/w300'; // Small
  static const String backdropSizeW780 = '/w780'; // Medium
  static const String backdropSizeW1280 = '/w1280'; // Large (default)
  static const String backdropSizeOriginal = '/original'; // Full size

  // ============================================
  // APP CONFIGURATION
  // General app settings and limits
  // ============================================

  /// Maximum number of movies to fetch per page
  static const int moviesPerPage = 20;

  /// Timeout duration for API calls (in seconds)
  static const int apiTimeoutSeconds = 30;

  /// Cache duration for images (in days)
  static const int imageCacheDays = 7;

  /// Minimum search query length
  static const int minSearchLength = 2;

  // ============================================
  // FIRESTORE COLLECTION NAMES
  // Names of Firestore collections used in the app
  // ============================================

  /// Collection name for user data
  static const String usersCollection = 'users';

  /// Collection name for favorite movies
  /// Stored as: users/{userId}/favorites/{movieId}
  static const String favoritesCollection = 'favorites';

  // ============================================
  // ERROR MESSAGES
  // Standard error messages used throughout the app
  // ============================================

  static const String networkError =
      'Network error. Please check your internet connection.';
  static const String serverError = 'Server error. Please try again later.';
  static const String unknownError = 'An unknown error occurred.';
  static const String noResultsFound = 'No results found.';
  static const String searchQueryTooShort =
      'Please enter at least 2 characters to search.';

  // ============================================
  // VALIDATION PATTERNS
  // Regular expressions for input validation
  // ============================================

  /// Email validation pattern
  static const String emailPattern = r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$';

  /// Password minimum length
  static const int passwordMinLength = 6;

  // ============================================
  // ANIMATION DURATIONS
  // Standard animation durations (in milliseconds)
  // ============================================

  static const int shortAnimationDuration = 200;
  static const int mediumAnimationDuration = 300;
  static const int longAnimationDuration = 500;

  // ============================================
  // HELPER METHODS
  // Utility methods for building URLs
  // ============================================

  /// Builds a complete poster URL from a poster path
  /// Returns null if path is null or empty
  static String? getPosterUrl(String? posterPath,
      {String size = posterSizeW500}) {
    if (posterPath == null || posterPath.isEmpty) return null;
    return '$tmdbImageBaseUrl$size$posterPath';
  }

  /// Builds a complete backdrop URL from a backdrop path
  /// Returns null if path is null or empty
  static String? getBackdropUrl(String? backdropPath,
      {String size = backdropSizeW1280}) {
    if (backdropPath == null || backdropPath.isEmpty) return null;
    return '$tmdbImageBaseUrl$size$backdropPath';
  }
}
