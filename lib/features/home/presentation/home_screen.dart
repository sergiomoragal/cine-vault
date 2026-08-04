import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/di/injector.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../domain/entities/genre.dart';
import '../../../domain/entities/movie.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/loading_view.dart';
import '../../../shared/widgets/movie_poster_card.dart';
import '../../../shared/widgets/section_header.dart';
import '../../auth/bloc/auth_bloc.dart';
import '../bloc/catalog_bloc.dart';
import 'widgets/now_playing_carousel.dart';
import '../../../domain/entities/app_user.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<CatalogBloc>()..add(const CatalogLoadRequested()),
      child: BlocBuilder<CatalogBloc, CatalogState>(
        builder: (context, state) {
          return Scaffold(
            body: SafeArea(
              bottom: false,
              child: RefreshIndicator(
                onRefresh: () async => context.read<CatalogBloc>().add(
                  const CatalogRefreshRequested(),
                ),
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverToBoxAdapter(
                      child: _Header(
                        onSearchTap: () => context.push('/search'),
                      ),
                    ),
                    ..._buildContent(context, state),
                    const SliverToBoxAdapter(child: SizedBox(height: 32)),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  List<Widget> _buildContent(BuildContext context, CatalogState state) {
    final l10n = context.l10n;

    switch (state.status) {
      case CatalogStatus.initial:
      case CatalogStatus.loading:
        if (state.nowPlaying.isEmpty && state.popularTv.isEmpty) {
          return const [
            SliverFillRemaining(hasScrollBody: false, child: LoadingView()),
          ];
        }
        return _sectionsForTab(context, state, l10n);
      case CatalogStatus.error:
        return [
          SliverFillRemaining(
            hasScrollBody: false,
            child: ErrorView(
              message: l10n.t(state.errorKey ?? 'genericError'),
              detail: state.errorDetail,
              onRetry: () =>
                  context.read<CatalogBloc>().add(const CatalogLoadRequested()),
            ),
          ),
        ];
      case CatalogStatus.loaded:
        return _sectionsForTab(context, state, l10n);
    }
  }

  List<Widget> _sectionsForTab(
    BuildContext context,
    CatalogState state,
    AppLocalizations l10n,
  ) {
    return [
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: SegmentedButton<CatalogTab>(
            segments: [
              ButtonSegment(
                value: CatalogTab.movies,
                label: Text(l10n.moviesTab),
              ),
              ButtonSegment(
                value: CatalogTab.tv,
                label: Text(l10n.seriesTab),
              ),
            ],
            selected: {state.tab},
            showSelectedIcon: false,
            onSelectionChanged: (selection) => context
                .read<CatalogBloc>()
                .add(CatalogTabChanged(selection.first)),
          ),
        ),
      ),
      ...(state.tab == CatalogTab.tv
          ? _tvSections(state, l10n)
          : _sections(state, l10n)),
    ];
  }

  List<Widget> _sections(CatalogState state, AppLocalizations l10n) {
    final upcoming = state.upcoming.where(_isUpcoming).toList();
    return [
      if (state.nowPlaying.isNotEmpty)
        SliverToBoxAdapter(child: NowPlayingCarousel(movies: state.nowPlaying)),
      if (upcoming.isNotEmpty)
        SliverToBoxAdapter(child: SectionHeader(title: l10n.upcoming)),
      if (upcoming.isNotEmpty) _horizontalSection(upcoming, 'upcoming'),
      if (state.popular.isNotEmpty)
        SliverToBoxAdapter(child: SectionHeader(title: l10n.popular)),
      if (state.popular.isNotEmpty)
        _horizontalSection(state.popular, 'popular'),
      if (state.topRated.isNotEmpty)
        SliverToBoxAdapter(child: SectionHeader(title: l10n.topRated)),
      if (state.topRated.isNotEmpty)
        _horizontalSection(state.topRated, 'topRated'),
      if (state.genres.isNotEmpty)
        SliverToBoxAdapter(child: SectionHeader(title: l10n.browseByGenre)),
      if (state.genres.isNotEmpty)
        _genreChips(state.genres, '/genre'),
    ];
  }

  SliverToBoxAdapter _genreChips(List<Genre> genres, String routePrefix) {
    return SliverToBoxAdapter(
      child: SizedBox(
        height: 44,
        child: ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          scrollDirection: Axis.horizontal,
          itemCount: genres.length,
          separatorBuilder: (_, _) => const SizedBox(width: 8),
          itemBuilder: (context, index) {
            final genre = genres[index];
            return ActionChip(
              label: Text(genre.name),
              onPressed: () => context.push(
                '$routePrefix/${genre.id}',
                extra: genre.name,
              ),
            );
          },
        ),
      ),
    );
  }

  List<Widget> _tvSections(CatalogState state, AppLocalizations l10n) {
    return [
      if (state.airingTodayTv.isNotEmpty)
        SliverToBoxAdapter(
          child: NowPlayingCarousel(movies: state.airingTodayTv),
        ),
      if (state.onTheAirTv.isNotEmpty)
        SliverToBoxAdapter(child: SectionHeader(title: l10n.currentSeries)),
      if (state.onTheAirTv.isNotEmpty)
        _horizontalSection(state.onTheAirTv, 'tv-current'),
      if (state.popularTv.isNotEmpty)
        SliverToBoxAdapter(child: SectionHeader(title: l10n.popular)),
      if (state.popularTv.isNotEmpty)
        _horizontalSection(state.popularTv, 'tv-popular'),
      if (state.topRatedTv.isNotEmpty)
        SliverToBoxAdapter(child: SectionHeader(title: l10n.topRated)),
      if (state.topRatedTv.isNotEmpty)
        _horizontalSection(state.topRatedTv, 'tv-topRated'),
      if (state.tvGenres.isNotEmpty)
        SliverToBoxAdapter(child: SectionHeader(title: l10n.browseByGenre)),
      if (state.tvGenres.isNotEmpty)
        _genreChips(state.tvGenres, '/genre/tv'),
    ];
  }

  SliverToBoxAdapter _horizontalSection(List<Movie> movies, String section) {
    return SliverToBoxAdapter(
      child: SizedBox(
        height: 244,
        child: ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          scrollDirection: Axis.horizontal,
          itemCount: movies.length,
          separatorBuilder: (_, _) => const SizedBox(width: 12),
          itemBuilder: (context, index) {
            final movie = movies[index];
            return MoviePosterCard(
              movie: movie,
              onTap: () => context.push(
                movie.isTv ? '/tv/${movie.id}' : '/movie/${movie.id}',
              ),
              heroTag: 'poster-$section-${movie.id}',
            );
          },
        ),
      ),
    );
  }

  static bool _isUpcoming(Movie movie) {
    final release = movie.releaseDate;
    if (release == null || release.length < 10) return false;
    final date = DateTime.tryParse(release);
    if (date == null) return false;
    final today = DateTime.now();
    return date.isAfter(DateTime(today.year, today.month, today.day));
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onSearchTap});

  final VoidCallback onSearchTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final user = context.select<AuthBloc, AppUser?>((bloc) => bloc.state.user);
    final displayName = user?.displayName ?? user?.email ?? '';

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.appTitle,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  displayName.isEmpty ? l10n.exploreTab : displayName,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          IconButton.filledTonal(
            onPressed: onSearchTap,
            icon: const Icon(Icons.search_rounded),
            tooltip: l10n.searchTab,
          ),
        ],
      ),
    );
  }
}
