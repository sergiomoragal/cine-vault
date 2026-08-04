import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../domain/entities/movie.dart';
import 'poster_image.dart';

/// Rejilla de películas con tarjetas flexibles.
class MovieGrid extends StatelessWidget {
  const MovieGrid({super.key, required this.movies});

  final List<Movie> movies;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 12,
        mainAxisSpacing: 16,
        childAspectRatio: 0.5,
      ),
      itemCount: movies.length,
      itemBuilder: (context, index) {
        final movie = movies[index];
        return GestureDetector(
          onTap: () => context.push(
            movie.isTv ? '/tv/${movie.id}' : '/movie/${movie.id}',
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Hero(
                  tag: '${movie.mediaType.name}-poster-${movie.id}',
                  child: PosterImage(
                    url: movie.posterUrl,
                    borderRadius: BorderRadius.circular(12),
                    errorIcon: Icons.movie_outlined,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                movie.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (movie.releaseDate != null && movie.releaseDate!.length >= 4)
                Text(
                  movie.releaseDate!.substring(0, 4),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
