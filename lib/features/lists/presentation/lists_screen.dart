import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/app_config.dart';
import '../../../core/config/locale_prefs.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/utils/formatters.dart';
import '../../../domain/entities/media_type.dart';
import '../../../domain/entities/watch_list_item.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/poster_image.dart';
import '../../auth/bloc/auth_bloc.dart';
import '../bloc/lists_bloc.dart';

class ListsScreen extends StatefulWidget {
  const ListsScreen({super.key});

  @override
  State<ListsScreen> createState() => _ListsScreenState();
}

class _ListsScreenState extends State<ListsScreen> {
  @override
  void initState() {
    super.initState();
    context.read<ListsBloc>().add(const ListsLoadRequested());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isLoggedIn = context.select<AuthBloc, bool>(
      (bloc) => bloc.state.isAuthenticated,
    );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.listsTab)),
      body: isLoggedIn
          ? DefaultTabController(
              length: 4,
              child: Column(
                children: [
                  TabBar(
                    tabs: [
                      Tab(text: l10n.favorites),
                      Tab(text: l10n.watchlist),
                      Tab(text: l10n.watching),
                      Tab(text: l10n.watched),
                    ],
                  ),
                  Expanded(
                    child: TabBarView(
                      children: [
                        _ListTab(type: WatchListType.favorites),
                        _ListTab(type: WatchListType.watchlist),
                        _ListTab(type: WatchListType.watching),
                        _ListTab(type: WatchListType.watched),
                      ],
                    ),
                  ),
                ],
              ),
            )
          : _LoginPrompt(),
    );
  }
}

class _LoginPrompt extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.bookmark_outline_rounded,
              size: 64,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(
              l10n.needLogin,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => context.go('/login'),
              child: Text(l10n.login),
            ),
          ],
        ),
      ),
    );
  }
}

class _ListTab extends StatelessWidget {
  const _ListTab({required this.type});

  final WatchListType type;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return BlocBuilder<ListsBloc, ListsState>(
      builder: (context, state) {
        if (state.status == ListsStatus.loading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state.errorKey != null) {
          return ErrorView(
            message: l10n.t(state.errorKey!),
            onRetry: () => context.read<ListsBloc>().add(const ListsLoadRequested()),
          );
        }

        final items = state.itemsFor(type);
        if (items.isEmpty) {
          return _EmptyList(type: type);
        }

        return ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          itemCount: items.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) =>
              _ListTile(item: items[index], type: type),
        );
      },
    );
  }
}

class _EmptyList extends StatelessWidget {
  const _EmptyList({required this.type});

  final WatchListType type;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final message = switch (type) {
      WatchListType.favorites => l10n.emptyFavorites,
      WatchListType.watchlist => l10n.emptyWatchlist,
      WatchListType.watching => l10n.emptyWatching,
      WatchListType.watched => l10n.emptyWatched,
    };

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
      ),
    );
  }
}

class _ListTile extends StatelessWidget {
  const _ListTile({required this.item, required this.type});

  final WatchListItem item;
  final WatchListType type;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: theme.colorScheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: () => context.push(
          item.mediaType == MediaType.tv
              ? '/tv/${item.movieId}'
              : '/movie/${item.movieId}',
        ),
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              PosterImage(
                url: AppConfig.imageUrl(item.posterPath),
                width: 56,
                height: 84,
                borderRadius: BorderRadius.circular(8),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      Formatters.formatDateShort(
                        item.addedAt,
                        LocalePrefs.language,
                      ),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => context
                    .read<ListsBloc>()
                    .add(ListsItemRemoved(type, item.movieId,
                        mediaType: item.mediaType)),
                icon: Icon(
                  Icons.delete_outline_rounded,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                tooltip: context.l10n.delete,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
