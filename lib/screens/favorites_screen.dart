// favorites_screen.dart
// Screen displaying user's favorite movies
// Syncs with Cloud Firestore via FavoritesProvider
// Allows removing favorites

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/favorites_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/movie_provider.dart';
import '../utils/routes.dart';
import '../widgets/movie_card.dart';

/// FavoritesScreen
/// Displays all movies marked as favorite by the user
///
/// Features:
/// - Grid view of favorite movies
/// - Pull-to-refresh to sync with Firestore
/// - Empty state when no favorites
/// - Remove favorites functionality
class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({Key? key}) : super(key: key);

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  @override
  void initState() {
    super.initState();
    // Schedule the load after the frame is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadFavorites();
    });
  }

  Future<void> _loadFavorites() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final favoritesProvider =
        Provider.of<FavoritesProvider>(context, listen: false);

    if (authProvider.user != null) {
      await favoritesProvider.loadFavorites(authProvider.user!.uid);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Favorites'),
      ),
      body: Consumer2<FavoritesProvider, AuthProvider>(
        builder: (context, favoritesProvider, authProvider, child) {
          // Show loading indicator
          if (favoritesProvider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          // Show empty state
          if (favoritesProvider.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.favorite_border, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'No favorites yet',
                    style: TextStyle(fontSize: 18),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Start adding movies to your favorites!',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          // Display favorites in a responsive grid
          return RefreshIndicator(
            onRefresh: _loadFavorites,
            child: LayoutBuilder(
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
                    // Header with favorites count
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                      sliver: SliverToBoxAdapter(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'My Favorites',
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
                              '${favoritesProvider.favorites.length} movies',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    color: Colors.grey[600],
                                  ),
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
                            final movie = favoritesProvider.favorites[index];
                            final movieProvider = Provider.of<MovieProvider>(
                                context,
                                listen: false);

                            return MovieCard(
                              movie: movie,
                              onTap: () {
                                movieProvider.setSelectedMovie(movie);
                                AppRoutes.navigateTo(
                                    context, AppRoutes.movieDetails);
                              },
                            );
                          },
                          childCount: favoritesProvider.favorites.length,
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
    );
  }
}
