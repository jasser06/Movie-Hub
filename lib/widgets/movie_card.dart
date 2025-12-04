// movie_card.dart
// Reusable widget for displaying a movie in a grid
// Shows poster, title, and rating
// Used in Home, Search, and Favorites screens

import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/movie_model.dart';

/// MovieCard widget
/// Displays a movie poster with title and rating
///
/// Features:
/// - Cached network image for poster
/// - Rating badge
/// - Tap to view details
/// - Shimmer loading effect
class MovieCard extends StatelessWidget {
  final Movie movie;
  final VoidCallback onTap;

  const MovieCard({
    Key? key,
    required this.movie,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Movie poster
            movie.hasPoster
                ? CachedNetworkImage(
                    imageUrl: movie.posterUrl!,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Colors.grey[800]!,
                            Colors.grey[900]!,
                          ],
                        ),
                      ),
                      child: const Center(
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.red),
                        ),
                      ),
                    ),
                    errorWidget: (context, url, error) => Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Colors.grey[800]!,
                            Colors.grey[900]!,
                          ],
                        ),
                      ),
                      child: const Icon(
                        Icons.movie_outlined,
                        size: 64,
                        color: Colors.white24,
                      ),
                    ),
                  )
                : Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Colors.grey[800]!,
                          Colors.grey[900]!,
                        ],
                      ),
                    ),
                    child: const Icon(
                      Icons.movie_outlined,
                      size: 64,
                      color: Colors.white24,
                    ),
                  ),

            // Gradient overlay at bottom for better text visibility\n            Positioned(\n              bottom: 0,\n              left: 0,\n              right: 0,\n              child: Container(\n                height: 120,\n                decoration: BoxDecoration(\n                  gradient: LinearGradient(\n                    begin: Alignment.topCenter,\n                    end: Alignment.bottomCenter,\n                    colors: [\n                      Colors.transparent,\n                      Colors.black.withOpacity(0.7),\n                      Colors.black.withOpacity(0.9),\n                    ],\n                  ),\n                ),\n              ),\n            ),

            // Rating badge with modern design\n            Positioned(\n              top: 8,\n              right: 8,\n              child: Container(\n                padding: const EdgeInsets.symmetric(\n                  horizontal: 10,\n                  vertical: 6,\n                ),\n                decoration: BoxDecoration(\n                  color: Colors.black.withOpacity(0.75),\n                  borderRadius: BorderRadius.circular(20),\n                  border: Border.all(\n                    color: Colors.amber.withOpacity(0.3),\n                    width: 1,\n                  ),\n                ),\n                child: Row(\n                  mainAxisSize: MainAxisSize.min,\n                  children: [\n                    const Icon(\n                      Icons.star_rounded,\n                      color: Colors.amber,\n                      size: 18,\n                    ),\n                    const SizedBox(width: 4),\n                    Text(\n                      movie.voteAverage.toStringAsFixed(1),\n                      style: const TextStyle(\n                        color: Colors.white,\n                        fontSize: 13,\n                        fontWeight: FontWeight.w700,\n                        letterSpacing: 0.5,\n                      ),\n                    ),\n                  ],\n                ),\n              ),\n            ),

            // Movie info at bottom\n            Positioned(\n              bottom: 0,\n              left: 0,\n              right: 0,\n              child: Padding(\n                padding: const EdgeInsets.all(12.0),\n                child: Column(\n                  crossAxisAlignment: CrossAxisAlignment.start,\n                  mainAxisSize: MainAxisSize.min,\n                  children: [\n                    Text(\n                      movie.title,\n                      maxLines: 2,\n                      overflow: TextOverflow.ellipsis,\n                      style: const TextStyle(\n                        color: Colors.white,\n                        fontWeight: FontWeight.w700,\n                        fontSize: 15,\n                        height: 1.2,\n                        shadows: [\n                          Shadow(\n                            color: Colors.black,\n                            blurRadius: 4,\n                          ),\n                        ],\n                      ),\n                    ),\n                    const SizedBox(height: 4),\n                    Row(\n                      children: [\n                        Icon(\n                          Icons.calendar_today_rounded,\n                          size: 12,\n                          color: Colors.white.withOpacity(0.8),\n                        ),\n                        const SizedBox(width: 4),\n                        Text(\n                          movie.releaseYear,\n                          style: TextStyle(\n                            fontSize: 12,\n                            color: Colors.white.withOpacity(0.8),\n                            fontWeight: FontWeight.w500,\n                          ),\n                        ),\n                      ],\n                    ),\n                  ],\n                ),\n              ),\n            ),
          ],
        ),
      ),
    );
  }
}
