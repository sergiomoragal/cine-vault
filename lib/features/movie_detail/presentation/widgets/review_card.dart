import 'package:flutter/material.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/config/locale_prefs.dart';
import '../../../../core/di/injector.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../domain/entities/media_type.dart';
import '../../../../domain/entities/user_review.dart';
import '../../../../domain/repositories/tmdb_repository.dart';
import '../../../../shared/widgets/poster_image.dart';
import '../../../../shared/widgets/rating_stars.dart';

class ReviewCard extends StatelessWidget {
  const ReviewCard({
    super.key,
    required this.review,
    this.showStars = true,
    this.showMovie = false,
    this.showAuthor = true,
    this.onAuthorTap,
    this.onMovieTap,
  });

  final UserReview review;
  final bool showStars;
  final bool showMovie;
  final bool showAuthor;
  final VoidCallback? onAuthorTap;
  final VoidCallback? onMovieTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showMovie && onMovieTap != null) ...[
            InkWell(
              onTap: onMovieTap,
              borderRadius: BorderRadius.circular(8),
              child: Row(
                children: [
                  _ReviewMoviePoster(review: review),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      review.movieTitle?.isNotEmpty == true
                          ? review.movieTitle!
                          : '#${review.movieId}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 18,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ],
              ),
            ),
            const Divider(height: 16),
          ],
          Row(
            children: [
              if (showAuthor)
                InkWell(
                  onTap: onAuthorTap,
                  borderRadius: BorderRadius.circular(18),
                  child: Padding(
                    padding: const EdgeInsets.all(2),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 18,
                          backgroundColor: theme.colorScheme.primaryContainer,
                          child: Text(
                            review.userName.isNotEmpty
                                ? review.userName[0].toUpperCase()
                                : '?',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: theme.colorScheme.onPrimaryContainer,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              review.userName,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              Formatters.formatDateShort(
                                review.createdAt,
                                LocalePrefs.language,
                              ),
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              const Spacer(),
              if (showStars && review.rating > 0)
                RatingStars(rating: review.rating, size: 18),
            ],
          ),
          if (review.title.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              review.title,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
          if (review.content.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              review.content,
              style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
            ),
          ],
        ],
      ),
    );
  }
}

class _ReviewMoviePoster extends StatefulWidget {
  const _ReviewMoviePoster({required this.review});

  final UserReview review;

  @override
  State<_ReviewMoviePoster> createState() => _ReviewMoviePosterState();
}

class _ReviewMoviePosterState extends State<_ReviewMoviePoster> {
  String? _posterPath;
  bool _fetching = false;

  @override
  void initState() {
    super.initState();
    _posterPath = widget.review.moviePosterPath;
    if (_posterPath == null || _posterPath!.isEmpty) {
      _fetchPoster();
    }
  }

  Future<void> _fetchPoster() async {
    if (_fetching) return;
    _fetching = true;
    try {
      final repo = sl<TmdbRepository>();
      final media = widget.review.mediaType == MediaType.tv
          ? await repo.getTvDetail(widget.review.movieId)
          : await repo.getMovieDetail(widget.review.movieId);
      if (!mounted) return;
      setState(() => _posterPath = media.posterPath);
    } on Object {
      // Sin conexión o contenido no encontrado: se queda el placeholder.
    }
  }

  @override
  Widget build(BuildContext context) {
    return PosterImage(
      url: AppConfig.imageUrl(_posterPath),
      width: 40,
      height: 56,
      borderRadius: BorderRadius.circular(8),
    );
  }
}
