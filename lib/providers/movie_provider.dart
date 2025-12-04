import 'package:flutter/foundation.dart';
import '../models/movie_model.dart';
import '../services/tmdb_service.dart';

// Movie data state management
class MovieProvider with ChangeNotifier {
  final TMDBService _tmdbService = TMDBService();

  List<Movie> _popularMovies = [];
  List<Movie> _searchResults = [];
  Movie? _selectedMovie;
  bool _isLoadingPopular = false;
  bool _isLoadingSearch = false;
  String? _popularError;
  String? _searchError;
  String _searchQuery = '';
  // GETTERS
  // Expose state to the UI
  // ============================================

  /// Returns the list of popular movies
  List<Movie> get popularMovies => _popularMovies;

  /// Returns the list of search results
  List<Movie> get searchResults => _searchResults;

  /// Returns the currently selected movie
  Movie? get selectedMovie => _selectedMovie;

  /// Returns true if popular movies are loading
  bool get isLoadingPopular => _isLoadingPopular;

  /// Returns true if search is in progress
  bool get isLoadingSearch => _isLoadingSearch;

  /// Returns the error message for popular movies (null if no error)
  String? get popularError => _popularError;

  /// Returns the error message for search (null if no error)
  String? get searchError => _searchError;

  /// Returns the current search query
  String get searchQuery => _searchQuery;

  /// Returns true if search results are empty
  bool get hasNoSearchResults =>
      _searchResults.isEmpty && _searchQuery.isNotEmpty && !_isLoadingSearch;

  // ============================================
  // FETCH POPULAR MOVIES
  // Gets popular movies from TMDB API
  // ============================================

  /// Fetches popular movies from TMDB API
  ///
  /// Usage in UI:
  /// ```dart
  /// final movieProvider = Provider.of<MovieProvider>(context, listen: false);
  /// await movieProvider.fetchPopularMovies();
  ///
  /// // Access movies:
  /// final movies = movieProvider.popularMovies;
  /// ```
  Future<void> fetchPopularMovies() async {
    try {
      print('Fetching popular movies...'); // Debug log

      // Set loading state
      _isLoadingPopular = true;
      _popularError = null;
      notifyListeners();

      // Fetch movies from API
      final movies = await _tmdbService.fetchPopularMovies();

      // Update state with fetched movies
      _popularMovies = movies;
      _isLoadingPopular = false;

      print('Fetched ${movies.length} popular movies'); // Debug log

      // Notify listeners to rebuild UI
      notifyListeners();
    } catch (e) {
      // Handle errors
      print('Error fetching popular movies: $e'); // Debug log

      _popularError = 'Failed to load movies. Please try again.';
      _isLoadingPopular = false;

      notifyListeners();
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
  ///
  /// Usage in UI:
  /// ```dart
  /// final movieProvider = Provider.of<MovieProvider>(context, listen: false);
  /// await movieProvider.searchMovies('Avatar');
  ///
  /// // Access results:
  /// final results = movieProvider.searchResults;
  /// ```
  Future<void> searchMovies(String query) async {
    try {
      // Update search query
      _searchQuery = query;

      // Clear results if query is too short
      if (query.length < 2) {
        _searchResults = [];
        _searchError = null;
        notifyListeners();
        return;
      }

      print('Searching movies: $query'); // Debug log

      // Set loading state
      _isLoadingSearch = true;
      _searchError = null;
      notifyListeners();

      // Search movies via API
      final results = await _tmdbService.searchMovies(query);

      // Update state with search results
      _searchResults = results;
      _isLoadingSearch = false;

      print('Found ${results.length} movies for: $query'); // Debug log

      // Notify listeners to rebuild UI
      notifyListeners();
    } catch (e) {
      // Handle errors
      print('Error searching movies: $e'); // Debug log

      _searchError = 'Search failed. Please try again.';
      _isLoadingSearch = false;

      notifyListeners();
    }
  }

  // ============================================
  // CLEAR SEARCH
  // Clears search results and query
  // ============================================

  /// Clears search results and query
  ///
  /// Usage in UI:
  /// ```dart
  /// movieProvider.clearSearch();
  /// ```
  void clearSearch() {
    _searchQuery = '';
    _searchResults = [];
    _searchError = null;
    notifyListeners();
  }

  // ============================================
  // SET SELECTED MOVIE
  // Sets the currently selected movie for details screen
  // ============================================

  /// Sets the currently selected movie
  /// Used when navigating to movie details screen
  ///
  /// Parameters:
  /// - movie: The movie to select
  ///
  /// Usage in UI:
  /// ```dart
  /// movieProvider.setSelectedMovie(movie);
  /// Navigator.pushNamed(context, AppRoutes.movieDetails);
  /// ```
  void setSelectedMovie(Movie movie) {
    _selectedMovie = movie;
    notifyListeners();
  }

  // ============================================
  // FETCH MOVIE DETAILS
  // Gets detailed information about a specific movie
  // ============================================

  /// Fetches detailed information about a specific movie
  /// Updates the selectedMovie with complete details
  ///
  /// Parameters:
  /// - movieId: The TMDB movie ID
  ///
  /// Usage in UI:
  /// ```dart
  /// await movieProvider.fetchMovieDetails(550);
  /// final movie = movieProvider.selectedMovie;
  /// ```
  Future<void> fetchMovieDetails(int movieId) async {
    try {
      print('Fetching details for movie ID: $movieId'); // Debug log

      // Fetch movie details from API
      final movie = await _tmdbService.getMovieDetails(movieId);

      // Update selected movie with detailed information
      _selectedMovie = movie;

      print('Fetched details for: ${movie.title}'); // Debug log

      // Notify listeners to rebuild UI
      notifyListeners();
    } catch (e) {
      // Handle errors
      print('Error fetching movie details: $e'); // Debug log
      // Error is logged but not displayed to avoid disrupting the UI
      // The movie details screen can still show basic info from the list
    }
  }

  // ============================================
  // REFRESH POPULAR MOVIES
  // Refreshes the popular movies list
  // ============================================

  /// Refreshes the popular movies list
  /// Useful for pull-to-refresh functionality
  ///
  /// Usage in UI:
  /// ```dart
  /// await movieProvider.refreshPopularMovies();
  /// ```
  Future<void> refreshPopularMovies() async {
    // Clear existing data
    _popularMovies = [];
    _popularError = null;

    // Fetch fresh data
    await fetchPopularMovies();
  }

  // ============================================
  // FIND MOVIE BY ID
  // Searches for a movie in the cached lists or fetches from API
  // ============================================

  /// Finds a movie by ID in the cached lists
  /// Searches in both popular movies and search results
  ///
  /// Parameters:
  /// - movieId: The movie ID to find
  ///
  /// Returns: Movie object if found, null otherwise
  Movie? findMovieById(int movieId) {
    // Search in popular movies
    try {
      return _popularMovies.firstWhere((movie) => movie.id == movieId);
    } catch (e) {
      // Not found in popular movies, try search results
      try {
        return _searchResults.firstWhere((movie) => movie.id == movieId);
      } catch (e) {
        // Not found anywhere
        return null;
      }
    }
  }

  /// Gets a movie by ID from the API
  ///
  /// Parameters:
  /// - movieId: The movie ID to fetch
  ///
  /// Returns: Movie object if successful, null if not found or error
  Future<Movie?> getMovieById(int movieId) async {
    try {
      // First check if movie is in cache
      final cachedMovie = findMovieById(movieId);
      if (cachedMovie != null) {
        return cachedMovie;
      }

      // Fetch from API
      final movie = await _tmdbService.getMovieDetails(movieId);
      return movie;
    } catch (e) {
      print('Error fetching movie $movieId: $e');
      return null;
    }
  }

  // ============================================
  // CLEANUP
  // Dispose of resources when done
  // ============================================

  @override
  void dispose() {
    _tmdbService.dispose();
    super.dispose();
  }
}
