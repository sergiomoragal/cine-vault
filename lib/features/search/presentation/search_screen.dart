import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/di/injector.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/loading_view.dart';
import '../../../shared/widgets/movie_grid.dart';
import '../bloc/search_bloc.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return BlocProvider(
      create: (context) {
        final bloc = sl<SearchBloc>();
        Future.microtask(() => bloc.add(const SearchInitRequested()));
        return bloc;
      },
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 8, 16, 8),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => context.pop(),
                      icon: const Icon(Icons.arrow_back_rounded),
                    ),
                    IconButton(
                      onPressed: () => context.push('/user-search'),
                      icon: const Icon(Icons.person_search_rounded),
                      tooltip: l10n.searchUsers,
                    ),
                    Expanded(
                      child: Builder(
                        builder: (fieldContext) => TextField(
                          controller: _controller,
                          onChanged: (value) => fieldContext
                              .read<SearchBloc>()
                              .add(SearchQueryChanged(value)),
                          textInputAction: TextInputAction.search,
                          decoration: InputDecoration(
                            hintText: l10n.searchHint,
                            prefixIcon: const Icon(Icons.search_rounded),
                            suffixIcon: ValueListenableBuilder<TextEditingValue>(
                              valueListenable: _controller,
                              builder: (context, value, _) => value.text.isEmpty
                                  ? const SizedBox.shrink()
                                  : IconButton(
                                      icon: const Icon(Icons.close_rounded),
                                      onPressed: () {
                                        _controller.clear();
                                        context.read<SearchBloc>().add(
                                          const SearchCleared(),
                                        );
                                      },
                                    ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: BlocBuilder<SearchBloc, SearchState>(
                  builder: (context, state) => _buildBody(context, state),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, SearchState state) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    // Búsqueda vacía: sugerencia + géneros
    if (state.status == SearchStatus.idle) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            l10n.browseByGenre,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: state.genres
                .map(
                  (genre) => ActionChip(
                    label: Text(genre.name),
                    onPressed: () => context.read<SearchBloc>().add(
                      GenreSelected(genreId: genre.id, genreName: genre.name),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 48),
          Text(
            l10n.searchSuggest,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      );
    }

    if (state.status == SearchStatus.loading) {
      return const LoadingView();
    }

    if (state.status == SearchStatus.error) {
      return ErrorView(
        message: l10n.t(state.errorKey ?? 'genericError'),
        detail: state.errorDetail,
        onRetry: () => state.query.isNotEmpty
            ? context.read<SearchBloc>().add(SearchQueryChanged(state.query))
            : null,
      );
    }

    if (state.results.isEmpty) {
      return Center(
        child: Text(
          l10n.noResults,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      );
    }

    return MovieGrid(movies: state.results);
  }
}
