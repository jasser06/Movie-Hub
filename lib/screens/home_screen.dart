// home_screen.dart
// Main screen displaying popular movies
// Includes BottomNavigationBar and Drawer navigation
// Fetches movies from TMDB API using MovieProvider

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/movie_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/favorites_provider.dart';
import '../providers/collections_provider.dart';
import '../utils/routes.dart';
import '../widgets/movie_card.dart';
import '../widgets/app_drawer.dart';

/// HomeScreen
/// Main screen with popular movies and navigation
///
/// Features:
/// - BottomNavigationBar for navigation between Home, Search, Favorites
/// - Drawer for Profile, Settings, About
/// - Displays popular movies in a grid
/// - Pull-to-refresh functionality
/// - Loading and error states
class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Current tab index for BottomNavigationBar
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    // Fetch popular movies when screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  /// Loads movie data and favorites
  Future<void> _loadData() async {
    final movieProvider = Provider.of<MovieProvider>(context, listen: false);
    final favoritesProvider =
        Provider.of<FavoritesProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final collectionsProvider =
        Provider.of<CollectionsProvider>(context, listen: false);

    // Fetch popular movies
    await movieProvider.fetchPopularMovies();

    // Load visible collections
    await collectionsProvider.loadVisibleCollections();

    // Load user's favorites
    if (authProvider.isAuthenticated && authProvider.user != null) {
      await favoritesProvider.loadFavorites(authProvider.user!.uid);
    }
  }

  /// Handles bottom navigation tab changes
  void _onTabTapped(int index) {
    setState(() {
      _currentIndex = index;
    });

    // Navigate to different screens based on tab
    switch (index) {
      case 0:
        // Home - already here, do nothing
        break;
      case 1:
        // Search
        AppRoutes.navigateTo(context, AppRoutes.search);
        break;
      case 2:
        // Favorites
        AppRoutes.navigateTo(context, AppRoutes.favorites);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.local_movies_rounded, size: 28),
            SizedBox(width: 8),
            Text('MovieHub'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search_rounded),
            onPressed: () {
              AppRoutes.navigateTo(context, AppRoutes.search);
            },
            tooltip: 'Search Movies',
          ),
          const SizedBox(width: 8),
        ],
      ),

      // Drawer for navigation to Profile, Settings, About
      drawer: const AppDrawer(),

      // Main content - Movie grid
      body: Consumer<MovieProvider>(
        builder: (context, movieProvider, child) {
          // Show loading indicator while fetching
          if (movieProvider.isLoadingPopular) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          // Show error message if fetch failed
          if (movieProvider.popularError != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Colors.red,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    movieProvider.popularError!,
                    style: const TextStyle(fontSize: 16),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () {
                      movieProvider.fetchPopularMovies();
                    },
                    icon: const Icon(Icons.refresh),
                    label: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          // Show empty state if no movies
          if (movieProvider.popularMovies.isEmpty) {
            return const Center(
              child: Text('No movies found'),
            );
          }

          // Display movies in a responsive grid with pull-to-refresh
          return RefreshIndicator(
            color: Theme.of(context).primaryColor,
            onRefresh: () => movieProvider.refreshPopularMovies(),
            child: LayoutBuilder(
              builder: (context, constraints) {
                // Responsive grid columns based on width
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
                    // Collections Section
                    Consumer<CollectionsProvider>(
                      builder: (context, collectionsProvider, _) {
                        if (collectionsProvider.visibleCollections.isNotEmpty) {
                          return SliverToBoxAdapter(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding:
                                      const EdgeInsets.fromLTRB(16, 16, 16, 8),
                                  child: Text(
                                    'Collections',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge
                                        ?.copyWith(
                                          fontWeight: FontWeight.bold,
                                        ),
                                  ),
                                ),
                                SizedBox(
                                  height: 140,
                                  child: ListView.builder(
                                    scrollDirection: Axis.horizontal,
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 16),
                                    itemCount: collectionsProvider
                                        .visibleCollections.length,
                                    itemBuilder: (context, index) {
                                      final collection = collectionsProvider
                                          .visibleCollections[index];
                                      return GestureDetector(
                                        onTap: () {
                                          Navigator.pushNamed(
                                            context,
                                            AppRoutes.collectionDetails,
                                            arguments: collection,
                                          );
                                        },
                                        child: Container(
                                          width: 280,
                                          margin:
                                              const EdgeInsets.only(right: 16),
                                          decoration: BoxDecoration(
                                            gradient: LinearGradient(
                                              colors: [
                                                Theme.of(context).primaryColor,
                                                Theme.of(context)
                                                    .primaryColor
                                                    .withOpacity(0.7),
                                              ],
                                            ),
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                          padding: const EdgeInsets.all(16),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Row(
                                                children: [
                                                  const Icon(Icons.collections,
                                                      color: Colors.white),
                                                  const SizedBox(width: 8),
                                                  Expanded(
                                                    child: Text(
                                                      collection.name,
                                                      style: const TextStyle(
                                                        color: Colors.white,
                                                        fontSize: 18,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                      ),
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              Text(
                                                collection.description,
                                                style: TextStyle(
                                                  color: Colors.white
                                                      .withOpacity(0.9),
                                                  fontSize: 14,
                                                ),
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                              Row(
                                                children: [
                                                  const Icon(
                                                    Icons.movie,
                                                    color: Colors.white70,
                                                    size: 16,
                                                  ),
                                                  const SizedBox(width: 4),
                                                  Text(
                                                    '${collection.movieIds.length} movies',
                                                    style: const TextStyle(
                                                      color: Colors.white70,
                                                      fontSize: 12,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                                const SizedBox(height: 16),
                              ],
                            ),
                          );
                        }
                        return const SliverToBoxAdapter(
                            child: SizedBox.shrink());
                      },
                    ),

                    // Header with title and count
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                      sliver: SliverToBoxAdapter(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Popular Now',
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall
                                      ?.copyWith(
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: -0.5,
                                      ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${movieProvider.popularMovies.length} movies',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(
                                        color: Colors.grey[600],
                                      ),
                                ),
                              ],
                            ),
                            IconButton(
                              icon: const Icon(Icons.filter_list_rounded),
                              onPressed: () {
                                // TODO: Add filter functionality
                              },
                              tooltip: 'Filter',
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Movie grid
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      sliver: SliverGrid(
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: crossAxisCount,
                          childAspectRatio: 0.65,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                        ),
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final movie = movieProvider.popularMovies[index];
                            return MovieCard(
                              movie: movie,
                              onTap: () {
                                movieProvider.setSelectedMovie(movie);
                                AppRoutes.navigateTo(
                                    context, AppRoutes.movieDetails);
                              },
                            );
                          },
                          childCount: movieProvider.popularMovies.length,
                        ),
                      ),
                    ),

                    // Bottom padding
                    const SliverPadding(padding: EdgeInsets.only(bottom: 16)),
                  ],
                );
              },
            ),
          );
        },
      ),

      // Modern Bottom Navigation Bar
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: _onTabTapped,
          type: BottomNavigationBarType.fixed,
          selectedFontSize: 12,
          unselectedFontSize: 12,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.search_outlined),
              activeIcon: Icon(Icons.search_rounded),
              label: 'Search',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.favorite_outline),
              activeIcon: Icon(Icons.favorite_rounded),
              label: 'Favorites',
            ),
          ],
        ),
      ),
    );
  }
}
