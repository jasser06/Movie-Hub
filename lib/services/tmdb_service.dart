import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/movie_model.dart';
import '../utils/constants.dart';

// TMDB API Service
class TMDBService {
  final http.Client _client = http.Client();

  // Fetch popular movies
  Future<List<Movie>> fetchPopularMovies({int page = 1}) async {
    try {
      final url = Uri.parse(
          '${AppConstants.tmdbBaseUrl}${AppConstants.popularMoviesEndpoint}'
          '?api_key=${AppConstants.tmdbApiKey}'
          '&page=$page'
          '&language=en-US');

      print('Fetching popular movies from: $url');

      final response = await _client.get(url).timeout(
            const Duration(seconds: AppConstants.apiTimeoutSeconds),
          );

      // Check if request was successful (status code 200)
      if (response.statusCode == 200) {
        // Parse the JSON response
        final Map<String, dynamic> jsonData = json.decode(response.body);

        // Extract the 'results' array from the response
        final List<dynamic> results = jsonData['results'] ?? [];

        // Convert each JSON object to a Movie object
        final List<Movie> movies =
            results.map((movieJson) => Movie.fromJson(movieJson)).toList();

        print(
            'Successfully fetched ${movies.length} popular movies'); // Debug log

        return movies;
      } else {
        // Request failed - throw an exception with status code
        throw Exception(
            'Failed to load popular movies. Status: ${response.statusCode}');
      }
    } catch (e) {
      // Catch any errors (network issues, timeouts, parsing errors, etc.)
      print('Error fetching popular movies: $e'); // Debug log
      throw Exception('Failed to fetch popular movies: $e');
    }
  }

  // ============================================
  // SEARCH MOVIES
  // Searches for movies by title
  // ============================================

  /// Searches for movies by title
  ///
  /// Parameters:
  /// - query: Search query (movie title)
  /// - page: Page number for pagination (default: 1)
  ///
  /// Returns: List of Movie objects matching the search
  ///
  /// Throws: Exception if the API call fails
  Future<List<Movie>> searchMovies(String query, {int page = 1}) async {
    try {
      // Validate query length
      if (query.length < AppConstants.minSearchLength) {
        return []; // Return empty list for short queries
      }

      // Build the search URL with encoded query
      // Example: https://api.themoviedb.org/3/search/movie?api_key=xxx&query=fight%20club
      final url = Uri.parse(
          '${AppConstants.tmdbBaseUrl}${AppConstants.searchMoviesEndpoint}'
          '?api_key=${AppConstants.tmdbApiKey}'
          '&query=${Uri.encodeComponent(query)}' // Encode query for URL safety
          '&page=$page'
          '&language=en-US');

      print('Searching movies: $query'); // Debug log

      // Make the HTTP GET request
      final response = await _client.get(url).timeout(
            const Duration(seconds: AppConstants.apiTimeoutSeconds),
          );

      // Check if request was successful
      if (response.statusCode == 200) {
        // Parse the JSON response
        final Map<String, dynamic> jsonData = json.decode(response.body);

        // Extract the 'results' array
        final List<dynamic> results = jsonData['results'] ?? [];

        // Convert to Movie objects
        final List<Movie> movies =
            results.map((movieJson) => Movie.fromJson(movieJson)).toList();

        print('Found ${movies.length} movies for query: $query'); // Debug log

        return movies;
      } else {
        throw Exception(
            'Failed to search movies. Status: ${response.statusCode}');
      }
    } catch (e) {
      print('Error searching movies: $e'); // Debug log
      throw Exception('Failed to search movies: $e');
    }
  }

  // ============================================
  // GET MOVIE DETAILS
  // Fetches detailed information about a specific movie
  // ============================================

  /// Gets detailed information about a specific movie
  ///
  /// Parameters:
  /// - movieId: The TMDB movie ID
  ///
  /// Returns: Movie object with detailed information
  ///
  /// Throws: Exception if the API call fails
  Future<Movie> getMovieDetails(int movieId) async {
    try {
      // Build the movie details URL
      // Example: https://api.themoviedb.org/3/movie/550?api_key=xxx
      final url = Uri.parse(
          '${AppConstants.tmdbBaseUrl}${AppConstants.movieDetailsEndpoint}/$movieId'
          '?api_key=${AppConstants.tmdbApiKey}'
          '&language=en-US');

      print('Fetching details for movie ID: $movieId'); // Debug log

      // Make the HTTP GET request
      final response = await _client.get(url).timeout(
            const Duration(seconds: AppConstants.apiTimeoutSeconds),
          );

      // Check if request was successful
      if (response.statusCode == 200) {
        // Parse the JSON response
        final Map<String, dynamic> jsonData = json.decode(response.body);

        // Convert to Movie object
        // Note: Movie details response has a slightly different structure
        // We need to extract genre_ids from genres array
        final List<dynamic> genres = jsonData['genres'] ?? [];
        jsonData['genre_ids'] = genres.map((g) => g['id'] as int).toList();

        final Movie movie = Movie.fromJson(jsonData);

        print('Successfully fetched details for: ${movie.title}'); // Debug log

        return movie;
      } else {
        throw Exception(
            'Failed to load movie details. Status: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching movie details: $e'); // Debug log
      throw Exception('Failed to fetch movie details: $e');
    }
  }

  // ============================================
  // FETCH TOP RATED MOVIES
  // Gets a list of top rated movies from TMDB
  // ============================================

  /// Fetches top rated movies from TMDB API
  ///
  /// Parameters:
  /// - page: Page number for pagination (default: 1)
  ///
  /// Returns: List of Movie objects
  Future<List<Movie>> fetchTopRatedMovies({int page = 1}) async {
    try {
      final url = Uri.parse(
          '${AppConstants.tmdbBaseUrl}${AppConstants.topRatedMoviesEndpoint}'
          '?api_key=${AppConstants.tmdbApiKey}'
          '&page=$page'
          '&language=en-US');

      final response = await _client.get(url).timeout(
            const Duration(seconds: AppConstants.apiTimeoutSeconds),
          );

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = json.decode(response.body);
        final List<dynamic> results = jsonData['results'] ?? [];

        return results.map((movieJson) => Movie.fromJson(movieJson)).toList();
      } else {
        throw Exception('Failed to load top rated movies');
      }
    } catch (e) {
      throw Exception('Failed to fetch top rated movies: $e');
    }
  }

  /// Fetches movie trailer/video from TMDB API
  /// Returns YouTube video ID for the official trailer
  Future<String?> fetchMovieTrailer(int movieId) async {
    try {
      final url = Uri.parse('${AppConstants.tmdbBaseUrl}/movie/$movieId/videos'
          '?api_key=${AppConstants.tmdbApiKey}'
          '&language=en-US');

      print('Fetching trailer for movie: $movieId');

      final response = await _client.get(url).timeout(
            const Duration(seconds: AppConstants.apiTimeoutSeconds),
          );

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = json.decode(response.body);
        final List<dynamic> results = jsonData['results'] ?? [];

        // Find official trailer from YouTube
        for (var video in results) {
          if (video['site'] == 'YouTube' &&
              (video['type'] == 'Trailer' || video['type'] == 'Teaser')) {
            String videoKey = video['key'];
            print('Found trailer: $videoKey');
            return videoKey;
          }
        }

        print('No trailer found for movie: $movieId');
        return null;
      } else {
        throw Exception('Failed to load trailer');
      }
    } catch (e) {
      print('Error fetching trailer: $e');
      return null;
    }
  }

  /// Closes the HTTP client
  void dispose() {
    _client.close();
  }
}
