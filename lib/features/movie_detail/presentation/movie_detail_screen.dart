import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/config/locale_prefs.dart';
import '../../../core/di/injector.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/utils/formatters.dart';
import '../../../domain/entities/cast.dart';
import '../../../domain/entities/media_type.dart';
import '../../../domain/entities/movie_detail.dart';
import '../../../domain/entities/video.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/loading_view.dart';
import '../../../shared/widgets/poster_image.dart';
import '../../../shared/widgets/rating_stars.dart';
import '../../auth/bloc/auth_bloc.dart';
import '../bloc/movie_detail_bloc.dart';
import 'widgets/list_actions.dart';
import 'widgets/release_reminder_button.dart';
import 'widgets/review_card.dart';
import 'widgets/review_dialog.dart';

/// Indica si la película tiene un estreno futuro (para mostrar la campana).
bool _isUpcoming(String? releaseDate) {
  if (releaseDate == null) return false;
  final date = DateTime.tryParse(releaseDate);
  if (date == null) return false;
  return date.isAfter(DateTime.now());
}

class MovieDetailScreen extends StatelessWidget {
  const MovieDetailScreen({
    super.key,
    required this.movieId,
    this.mediaType = MediaType.movie,
  });

  final int movieId;
  final MediaType mediaType;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<MovieDetailBloc>()
        ..add(MovieDetailLoadRequested(movieId, mediaType: mediaType)),
      child: Scaffold(
        body: BlocBuilder<MovieDetailBloc, MovieDetailState>(
          builder: (context, state) {
            switch (state.status) {
              case MovieDetailStatus.initial:
              case MovieDetailStatus.loading:
                return const LoadingView();
              case MovieDetailStatus.error:
                return ErrorView(
                  message: context.l10n.t(state.errorKey ?? 'genericError'),
                  onRetry: () => context.read<MovieDetailBloc>().add(
                    MovieDetailRetryRequested(
                      movieId,
                      mediaType: mediaType,
                    ),
                  ),
                );
              case MovieDetailStatus.loaded:
                return _DetailContent(state: state);
            }
          },
        ),
      ),
    );
  }
}

class _DetailContent extends StatelessWidget {
  const _DetailContent({required this.state});

  final MovieDetailState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final movie = state.movie;
    if (movie == null) {
      return const LoadingView();
    }

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          pinned: true,
          backgroundColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          leading: _CircleAction(
            icon: Icons.arrow_back_rounded,
            onTap: () => context.pop(),
          ),
          actions: [
            if (_isUpcoming(movie.releaseDate))
              ReleaseReminderButton(
                movieId: movie.id,
                movieTitle: movie.title,
                releaseDate: DateTime.parse(movie.releaseDate!),
              ),
          ],
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Hero(
                      tag: '${movie.mediaType.name}-poster-${movie.id}',
                      child: PosterImage(
                        url: movie.posterUrl,
                        width: 110,
                        height: 165,
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            movie.title,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          if ((movie.tagline ?? '').isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              movie.tagline!,
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontStyle: FontStyle.italic,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                          const SizedBox(height: 12),
                          _MetaRow(movie: movie),
                          const SizedBox(height: 12),
                          if (movie.genres.isNotEmpty)
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: movie.genres
                                  .take(4)
                                  .map(
                                    (g) => Chip(
                                      label: Text(g.name),
                                      labelStyle: theme.textTheme.labelSmall,
                                      visualDensity: VisualDensity.compact,
                                    ),
                                  )
                                  .toList(),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _ScorePill(movie: movie),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        l10n.ratingsCountText(movie.voteCount),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ListActions(movie: movie, lists: state.lists),
                const SizedBox(height: 24),
                _RatingSection(state: state),
                if (state.videos.any((v) => v.isTrailer)) ...[
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.tonalIcon(
                      onPressed: () => _openTrailer(context),
                      icon: const Icon(Icons.play_circle_outline_rounded),
                      label: Text(l10n.trailer),
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                Text(
                  l10n.overview,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  movie.overview ?? '',
                  style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
                ),
                if (state.cast.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  CastSection(cast: state.cast),
                ],
                const SizedBox(height: 24),
                _ReviewsHeader(state: state),
                const SizedBox(height: 8),
                if (state.reviews.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      l10n.noReviewsYet,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  )
                else
                  ...state.reviews.map(
                    (review) {
                      final isMine =
                          review.userId ==
                          context.select<AuthBloc, String?>(
                            (bloc) => bloc.state.user?.uid,
                          );
                      final card = ReviewCard(
                        review: review,
                        showStars:
                            isMine || state.following.contains(review.userId),
                        onAuthorTap: review.userId.isEmpty
                            ? null
                            : () => context.push('/user/${review.userId}'),
                      );
                      if (!isMine) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: card,
                        );
                      }
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Dismissible(
                          key: ValueKey('detail_review_${review.id}'),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 24),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.errorContainer,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(
                              Icons.delete_outline_rounded,
                              color: theme.colorScheme.onErrorContainer,
                            ),
                          ),
                          confirmDismiss: (_) => _confirmReviewDelete(context),
                          onDismissed: (_) => context
                              .read<MovieDetailBloc>()
                              .add(ReviewDeleted(review.id)),
                          child: card,
                        ),
                      );
                    },
                  ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _openTrailer(BuildContext context) async {
    final video = state.videos.firstWhere(
      (v) => v.isTrailer,
      orElse: () => const Video(key: '', name: ''),
    );
    if (video.key.isEmpty) return;
    final url = 'https://www.youtube.com/watch?v=${video.key}';
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    }
  }

  Future<bool> _confirmReviewDelete(BuildContext context) {
    final l10n = context.l10n;
    return showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        content: Text(l10n.deleteReviewConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    ).then((value) => value ?? false);
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({required this.movie});

  final MovieDetail movie;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final items = <String>[
      if (movie.releaseDate != null)
        Formatters.isoDate(movie.releaseDate, LocalePrefs.language) ?? '',
      if (movie.numberOfSeasons > 0)
        context.l10n.seasonsCountText(movie.numberOfSeasons),
      if (movie.runtime > 0) Formatters.minutesToHours(movie.runtime),
      movie.status ?? '',
    ].where((e) => e.isNotEmpty).toList();

    return Wrap(
      spacing: 8,
      children: items
          .map(
            (item) => Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.calendar_month_rounded,
                  size: 14,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 4),
                Text(
                  item,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          )
          .toList(),
    );
  }
}

class _ScorePill extends StatelessWidget {
  const _ScorePill({required this.movie});

  final MovieDetail movie;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.star_rounded, size: 20, color: Colors.amber),
          const SizedBox(width: 6),
          Text(
            movie.voteAverage.toStringAsFixed(1),
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}

class _RatingSection extends StatelessWidget {
  const _RatingSection({required this.state});

  final MovieDetailState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final isLoggedIn = context.select<AuthBloc, bool>(
      (bloc) => bloc.state.isAuthenticated,
    );

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.yourRating,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (state.myRating != null && state.myRating! > 0)
                RatingStars(rating: state.myRating!, size: 16),
            ],
          ),
          const SizedBox(height: 8),
          if (!isLoggedIn)
            Text(
              l10n.loggedOutPrompt,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            )
          else ...[
            RatingSelector(
              value: state.myRating ?? 0,
              onChanged: (value) =>
                  context.read<MovieDetailBloc>().add(RatingChanged(value)),
            ),
            const SizedBox(height: 8),
            if (state.errorKey != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  l10n.t(state.errorKey!),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ),
            Center(
              child: Text(
                state.isSaving
                    ? l10n.loading
                    : state.myRating != null && state.myRating! > 0
                    ? '${state.myRating! % 1 == 0 ? state.myRating!.toStringAsFixed(0) : state.myRating!.toStringAsFixed(1)}/10'
                    : l10n.tapToRate,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ReviewsHeader extends StatelessWidget {
  const _ReviewsHeader({required this.state});

  final MovieDetailState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final isLoggedIn = context.select<AuthBloc, bool>(
      (bloc) => bloc.state.isAuthenticated,
    );

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          l10n.reviews,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        if (isLoggedIn && state.movieId != null)
          FilledButton.tonalIcon(
            onPressed: () => showReviewDialog(
              context,
              movieId: state.movieId!,
              bloc: context.read<MovieDetailBloc>(),
            ),
            icon: const Icon(Icons.edit_rounded, size: 18),
            label: Text(l10n.writeReview),
            style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
          ),
      ],
    );
  }
}

class _CircleAction extends StatelessWidget {
  const _CircleAction({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Material(
        color: Colors.black.withValues(alpha: 0.35),
        shape: const CircleBorder(),
        child: IconButton(
          onPressed: onTap,
          icon: Icon(icon, color: Colors.white),
        ),
      ),
    );
  }
}

class CastSection extends StatelessWidget {
  const CastSection({super.key, required this.cast});

  final List<CastMember> cast;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.cast,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 160,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: cast.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final member = cast[index];
              return GestureDetector(
                onTap: () => context.push('/actor/${member.id}'),
                child: SizedBox(
                  width: 100,
                  child: Column(
                    children: [
                      Hero(
                        tag: 'actor-${member.id}',
                        child: CircleAvatar(
                          radius: 42,
                          backgroundColor:
                              theme.colorScheme.surfaceContainerHighest,
                          backgroundImage: member.profileUrl != null
                              ? NetworkImage(member.profileUrl!)
                              : null,
                          child: member.profileUrl == null
                              ? const Icon(Icons.person_rounded, size: 40)
                              : null,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        member.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (member.character != null)
                        Text(
                          member.character!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
