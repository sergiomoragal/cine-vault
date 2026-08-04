import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/di/injector.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../domain/entities/media_type.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/loading_view.dart';
import '../../../shared/widgets/movie_grid.dart';
import '../bloc/search_bloc.dart';

class GenreScreen extends StatelessWidget {
  const GenreScreen({
    super.key,
    required this.genreId,
    this.genreName,
    this.mediaType = MediaType.movie,
  });

  final int genreId;
  final String? genreName;
  final MediaType mediaType;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return BlocProvider(
      create: (context) {
        final bloc = sl<SearchBloc>();
        Future.microtask(() {
          bloc.add(GenreSelected(
            genreId: genreId,
            genreName: genreName ?? '',
            mediaType: mediaType,
          ));
        });
        return bloc;
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(genreName ?? l10n.browseByGenre),
        ),
        body: BlocBuilder<SearchBloc, SearchState>(
          builder: (context, state) {
            if (state.status == SearchStatus.loading) {
              return const LoadingView();
            }
            if (state.status == SearchStatus.error) {
              return ErrorView(
                message: l10n.t(state.errorKey ?? 'genericError'),
                onRetry: () => context.read<SearchBloc>().add(GenreSelected(
                      genreId: genreId,
                      genreName: genreName ?? '',
                      mediaType: mediaType,
                    )),
              );
            }
            if (state.results.isEmpty) {
              return Center(child: Text(l10n.noResults));
            }
            return MovieGrid(movies: state.results);
          },
        ),
      ),
    );
  }
}
