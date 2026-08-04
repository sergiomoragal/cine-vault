import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../domain/entities/movie_detail.dart';
import '../../../../domain/entities/watch_list_item.dart';
import '../../bloc/movie_detail_bloc.dart';

/// Botones para añadir la película a Favoritos / Ver más tarde / Viendo / Vistas.
class ListActions extends StatelessWidget {
  const ListActions({super.key, required this.movie, required this.lists});

  final MovieDetail movie;
  final Set<WatchListType> lists;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Row(
      children: [
        Expanded(
          child: _ListButton(
            icon: lists.contains(WatchListType.favorites)
                ? Icons.favorite_rounded
                : Icons.favorite_outline_rounded,
            label: lists.contains(WatchListType.favorites)
                ? l10n.inFavorites
                : l10n.addToFavorites,
            selected: lists.contains(WatchListType.favorites),
            onTap: () => context
                .read<MovieDetailBloc>()
                .add(const ListToggled(WatchListType.favorites)),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _ListButton(
            icon: lists.contains(WatchListType.watchlist)
                ? Icons.bookmark_rounded
                : Icons.bookmark_outline_rounded,
            label: lists.contains(WatchListType.watchlist)
                ? l10n.inWatchlist
                : l10n.addToWatchlist,
            selected: lists.contains(WatchListType.watchlist),
            onTap: () => context
                .read<MovieDetailBloc>()
                .add(const ListToggled(WatchListType.watchlist)),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _ListButton(
            icon: lists.contains(WatchListType.watching)
                ? Icons.play_circle_rounded
                : Icons.play_circle_outline_rounded,
            label: lists.contains(WatchListType.watching)
                ? l10n.inWatching
                : l10n.addToWatching,
            selected: lists.contains(WatchListType.watching),
            onTap: () => context
                .read<MovieDetailBloc>()
                .add(const ListToggled(WatchListType.watching)),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _ListButton(
            icon: lists.contains(WatchListType.watched)
                ? Icons.check_circle_rounded
                : Icons.check_circle_outline_rounded,
            label: lists.contains(WatchListType.watched)
                ? l10n.inWatched
                : l10n.markAsWatched,
            selected: lists.contains(WatchListType.watched),
            onTap: () => context
                .read<MovieDetailBloc>()
                .add(const ListToggled(WatchListType.watched)),
          ),
        ),
      ],
    );
  }
}

class _ListButton extends StatelessWidget {
  const _ListButton({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = selected ? scheme.primary : scheme.onSurfaceVariant;

    return Material(
      color: selected
          ? scheme.primary.withValues(alpha: 0.15)
          : scheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
          child: Column(
            children: [
              Icon(icon, size: 22, color: color),
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: color,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
