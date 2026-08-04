import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/di/injector.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../domain/entities/media_type.dart';
import '../../../domain/entities/user_profile.dart';
import '../../../domain/entities/user_rating.dart';
import '../../../domain/entities/user_review.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/loading_view.dart';
import '../../auth/bloc/auth_bloc.dart';
import '../../movie_detail/presentation/widgets/review_card.dart';
import '../bloc/user_profile_bloc.dart';

class UserProfileScreen extends StatelessWidget {
  const UserProfileScreen({
    super.key,
    required this.uid,
    this.showSettingsAction = false,
  });

  final String uid;
  final bool showSettingsAction;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<UserProfileBloc>()
        ..add(UserProfileLoadRequested(uid)),
      child: Scaffold(
        appBar: AppBar(
          actions: [
            if (showSettingsAction)
              IconButton(
                icon: const Icon(Icons.settings_outlined),
                tooltip: context.l10n.settings,
                onPressed: () => context.push('/settings'),
              ),
          ],
        ),
        body: BlocBuilder<UserProfileBloc, UserProfileState>(
          builder: (context, state) {
            switch (state.status) {
              case UserProfileStatus.initial:
              case UserProfileStatus.loading:
                return const LoadingView();
              case UserProfileStatus.error:
                return ErrorView(
                  message: context.l10n.t(state.errorKey ?? 'genericError'),
                  onRetry: () => context
                      .read<UserProfileBloc>()
                      .add(UserProfileLoadRequested(uid)),
                );
              case UserProfileStatus.loaded:
                return _ProfileBody(uid: uid, state: state);
            }
          },
        ),
      ),
    );
  }
}

class _ProfileBody extends StatelessWidget {
  const _ProfileBody({required this.uid, required this.state});

  final String uid;
  final UserProfileState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final profile = state.profile!;
    final myUid = context.select<AuthBloc, String?>(
      (bloc) => bloc.state.user?.uid,
    );
    final isMe = myUid == profile.uid;

    return DefaultTabController(
      length: 5,
      child: Column(
        children: [
          _ProfileHeader(
            profile: profile,
            isMe: isMe,
            isFollowing: state.isFollowing,
            isSaving: state.isSaving,
            onFollowTap: isMe
                ? null
                : () => context
                    .read<UserProfileBloc>()
                    .add(const UserFollowToggled()),
          ),
          TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              Tab(text: l10n.reviews),
              Tab(text: l10n.followers),
              Tab(text: l10n.following),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                _ReviewsTab(
                  reviews: state.reviews,
                  ratings: state.ratings,
                  profile: profile,
                  isMine: isMe,
                ),
                _UsersTab(users: state.followers, emptyText: l10n.noFollowers),
                _UsersTab(users: state.following, emptyText: l10n.noFollowing),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({
    required this.profile,
    required this.isMe,
    required this.isFollowing,
    required this.isSaving,
    this.onFollowTap,
  });

  final UserProfile profile;
  final bool isMe;
  final bool isFollowing;
  final bool isSaving;
  final VoidCallback? onFollowTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final displayName = (profile.displayName?.trim().isNotEmpty ?? false)
        ? profile.displayName!.trim()
        : null;
    final name = displayName ?? profile.name;
    final username = (profile.username?.trim().isNotEmpty ?? false)
        ? '@${profile.username!.trim()}'
        : null;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 32,
                backgroundColor: theme.colorScheme.primaryContainer,
                child: Text(
                  profile.initials,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (username != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        username,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                    if (profile.email?.isNotEmpty == true && isMe) ...[
                      const SizedBox(height: 2),
                      Text(
                        profile.email!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (!isMe && onFollowTap != null) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.tonal(
                onPressed: isSaving ? null : onFollowTap,
                child: isSaving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(isFollowing ? l10n.unfollow : l10n.follow),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ReviewsTab extends StatelessWidget {
  const _ReviewsTab({
    required this.reviews,
    required this.ratings,
    required this.profile,
    this.isMine = false,
  });

  final List<UserReview> reviews;
  final List<UserRating> ratings;
  final UserProfile profile;
  final bool isMine;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final items = _mergedItems(reviews, ratings, profile);
    if (items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(
            l10n.noReviewsYet,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final review = items[index];
        final hasReview = !review.id.startsWith('rating_');
        final card = ReviewCard(
          review: review,
          showMovie: true,
          showStars: true,
          showAuthor: false,
          onMovieTap: () => context.push(
            review.mediaType == MediaType.tv
                ? '/tv/${review.movieId}'
                : '/movie/${review.movieId}',
          ),
          onAuthorTap: review.userId.isEmpty
              ? null
              : () => context.push('/user/${review.userId}'),
        );
        if (!isMine) return card;
        return Dismissible(
          key: ValueKey('review_${review.mediaType.name}_${review.movieId}_${review.id}'),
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
          confirmDismiss: (_) => _confirmDelete(context),
          onDismissed: (_) => context.read<UserProfileBloc>().add(
                UserProfileItemRemoved(
                  movieId: review.movieId,
                  reviewId: hasReview ? review.id : null,
                  mediaType: review.mediaType,
                ),
              ),
          child: card,
        );
      },
    );
  }

  List<UserReview> _mergedItems(
    List<UserReview> reviews,
    List<UserRating> ratings,
    UserProfile profile,
  ) {
    final byMedia = <String, UserReview>{};
    for (final r in reviews) {
      byMedia['${r.mediaType.name}_${r.movieId}'] = r;
    }
    final displayName = (profile.displayName?.trim().isNotEmpty ?? false)
        ? profile.displayName!.trim()
        : profile.name;
    for (final rt in ratings) {
      final key = '${rt.mediaType.name}_${rt.movieId}';
      final existing = byMedia[key];
      if (existing == null) {
        byMedia[key] = UserReview(
          id: 'rating_${rt.movieId}',
          userId: profile.uid,
          userName: displayName,
          movieId: rt.movieId,
          movieTitle: rt.movieTitle,
          moviePosterPath: rt.moviePosterPath,
          rating: rt.rating,
          title: '',
          content: '',
          createdAt: rt.updatedAt ?? DateTime.now(),
          mediaType: rt.mediaType,
        );
      } else {
        byMedia[key] = existing.copyWith(rating: rt.rating);
      }
    }
    final list = byMedia.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  Future<bool> _confirmDelete(BuildContext context) {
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

class _UsersTab extends StatelessWidget {
  const _UsersTab({required this.users, required this.emptyText});

  final List<UserProfile> users;
  final String emptyText;

  @override
  Widget build(BuildContext context) {
    if (users.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(
            emptyText,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: users.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) => _UserRow(user: users[index]),
    );
  }
}

class _UserRow extends StatelessWidget {
  const _UserRow({required this.user});

  final UserProfile user;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final handle = (user.username?.trim().isNotEmpty ?? false)
        ? '@${user.username!.trim()}'
        : null;

    return Material(
      color: theme.colorScheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: () => context.push('/user/${user.uid}'),
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: theme.colorScheme.primaryContainer,
                child: Text(
                  user.initials,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (handle != null)
                      Text(
                        handle,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
