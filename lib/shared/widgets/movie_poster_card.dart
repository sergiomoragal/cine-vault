import 'package:flutter/material.dart';

import '../../domain/entities/movie.dart';
import 'poster_image.dart';

/// Tarjeta de póster con título, usada en carruseles y rejillas.
class MoviePosterCard extends StatelessWidget {
  const MoviePosterCard({
    super.key,
    required this.movie,
    required this.onTap,
    this.width = 120,
    this.showTitle = true,
    this.heroTag,
  });

  final Movie movie;
  final VoidCallback onTap;
  final double width;
  final bool showTitle;
  final String? heroTag;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final height = width * 1.5;

    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: width,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Hero(
              tag: heroTag ?? 'movie-poster-${movie.id}',
              child: PosterImage(
                url: movie.posterUrl,
                width: width,
                height: height,
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            if (showTitle) ...[
              const SizedBox(height: 8),
              Text(
                movie.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                movie.releaseDate?.substring(0, 4) ?? '',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
