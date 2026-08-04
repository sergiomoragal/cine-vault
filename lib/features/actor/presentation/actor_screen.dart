import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/locale_prefs.dart';
import '../../../core/di/injector.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/loading_view.dart';
import '../../../shared/widgets/poster_image.dart';
import '../bloc/actor_bloc.dart';

class ActorScreen extends StatelessWidget {
  const ActorScreen({super.key, required this.personId});

  final int personId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<ActorBloc>()..add(ActorLoadRequested(personId)),
      child: Scaffold(
        body: BlocBuilder<ActorBloc, ActorState>(
          builder: (context, state) {
            switch (state.status) {
              case ActorStatus.initial:
              case ActorStatus.loading:
                return const LoadingView();
              case ActorStatus.error:
                return ErrorView(
                  message: context.l10n.genericError,
                  onRetry: () => context
                      .read<ActorBloc>()
                      .add(ActorLoadRequested(personId)),
                );
              case ActorStatus.loaded:
                return _ActorContent(state: state);
            }
          },
        ),
      ),
    );
  }
}

class _ActorContent extends StatelessWidget {
  const _ActorContent({required this.state});

  final ActorState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final person = state.person!;

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          pinned: true,
          expandedHeight: 260,
          flexibleSpace: FlexibleSpaceBar(
            background: Hero(
              tag: 'actor-${person.id}',
              child: Stack(
                fit: StackFit.expand,
                children: [
                  person.profileUrl != null
                      ? Image.network(
                          person.profileUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) =>
                              const _ProfilePlaceholder(),
                        )
                      : const _ProfilePlaceholder(),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.7),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  person.name,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if ((person.knownForDepartment ?? '').isNotEmpty)
                  Text(
                    person.knownForDepartment!,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 16,
                  runSpacing: 8,
                  children: [
                    if (person.birthday != null)
                      _InfoItem(
                        icon: Icons.cake_outlined,
                        text: '${l10n.born}: '
                            '${Formatters.isoDate(person.birthday, LocalePrefs.language) ?? person.birthday}',
                      ),
                    if ((person.placeOfBirth ?? '').isNotEmpty)
                      _InfoItem(
                        icon: Icons.place_outlined,
                        text: person.placeOfBirth!,
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  l10n.biography,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  (person.biography ?? '').isNotEmpty
                      ? person.biography!
                      : l10n.noBio,
                  style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
                ),
                const SizedBox(height: 24),
                Text(
                  l10n.filmography,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
        if (state.filmography.isNotEmpty)
          SliverPadding(
            padding: const EdgeInsets.only(bottom: 24),
            sliver: SliverToBoxAdapter(
              child: SizedBox(
                height: 280,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  scrollDirection: Axis.horizontal,
                  itemCount: state.filmography.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 12),
                  itemBuilder: (context, index) {
                    final movie = state.filmography[index];
                    return SizedBox(
                      width: 130,
                      child: GestureDetector(
                        onTap: () => context.push('/movie/${movie.id}'),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Hero(
                              tag: 'movie-poster-${movie.id}',
                              child: PosterImage(
                                url: movie.posterUrl,
                                width: 130,
                                height: 190,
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
                            if (movie.releaseDate != null &&
                                movie.releaseDate!.length >= 4)
                              Text(
                                movie.releaseDate!.substring(0, 4),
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
            ),
          ),
        if (state.filmography.isEmpty)
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: Text('No filmography available')),
            ),
          ),
      ],
    );
  }
}

class _ProfilePlaceholder extends StatelessWidget {
  const _ProfilePlaceholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: const Center(
        child: Icon(Icons.person_rounded, size: 80),
      ),
    );
  }
}

class _InfoItem extends StatelessWidget {
  const _InfoItem({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: theme.colorScheme.onSurfaceVariant),
        const SizedBox(width: 6),
        Text(
          text,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
