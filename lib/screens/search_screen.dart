// search_screen.dart
// Search screen for finding movies by title
// Uses TMDB API search endpoint via MovieProvider
// Real-time search with debouncing

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/movie_provider.dart';
import '../utils/routes.dart';
import '../widgets/movie_card.dart';

/// SearchScreen
/// Allows users to search for movies by title
///
/// Features:
/// - Real-time search with TextField
/// - Search results displayed in a grid
/// - Loading and error states
/// - Hero animation for movie posters
class SearchScreen extends StatefulWidget {
  const SearchScreen({Key? key}) : super(key: key);

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Handles search query changes
  void _onSearchChanged(String query) {
    final movieProvider = Provider.of<MovieProvider>(context, listen: false);
    movieProvider.searchMovies(query);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Search Movies'),
      ),
      body: Column(
        children: [
          // Search field
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search for movies...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _onSearchChanged('');
                        },
                      )
                    : null,
              ),
              onChanged: _onSearchChanged,
            ),
          ),

          // Search results
          Expanded(
            child: Consumer<MovieProvider>(
              builder: (context, movieProvider, child) {
                // Show loading indicator
                if (movieProvider.isLoadingSearch) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                // Show error message
                if (movieProvider.searchError != null) {
                  return Center(
                    child: Text(movieProvider.searchError!),
                  );
                }

                // Show empty state
                if (movieProvider.hasNoSearchResults) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search_off, size: 64, color: Colors.grey),
                        SizedBox(height: 16),
                        Text('No movies found'),
                      ],
                    ),
                  );
                }

                // Show initial state
                if (movieProvider.searchQuery.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.movie, size: 64, color: Colors.grey),
                        SizedBox(height: 16),
                        Text('Start searching for movies'),
                      ],
                    ),
                  );
                }

                // Display search results
                return LayoutBuilder(
                  builder: (context, constraints) {
                    // Responsive grid columns based on width (same as home screen)
                    int crossAxisCount;
                    if (constraints.maxWidth > 1200) {
                      crossAxisCount = 6;
                    } else if (constraints.maxWidth > 900) {
                      crossAxisCount = 5;
                    } else if (constraints.maxWidth > 600) {
                      crossAxisCount = 4;
                    } else if (constraints.maxWidth > 400) {
                      crossAxisCount = 3;
                    } else {
                      crossAxisCount = 2;
                    }

                    return CustomScrollView(
                      slivers: [
                        // Header with results count
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                          sliver: SliverToBoxAdapter(
                            child: Text(
                              '${movieProvider.searchResults.length} results found',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    color: Colors.grey[600],
                                  ),
                            ),
                          ),
                        ),

                        // Movie grid
                        SliverPadding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          sliver: SliverGrid(
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: crossAxisCount,
                              childAspectRatio: 0.65,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                            ),
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                final movie =
                                    movieProvider.searchResults[index];
                                return MovieCard(
                                  movie: movie,
                                  onTap: () {
                                    movieProvider.setSelectedMovie(movie);
                                    AppRoutes.navigateTo(
                                        context, AppRoutes.movieDetails);
                                  },
                                );
                              },
                              childCount: movieProvider.searchResults.length,
                            ),
                          ),
                        ),

                        // Bottom padding
                        const SliverPadding(
                            padding: EdgeInsets.only(bottom: 16)),
                      ],
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
