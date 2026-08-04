import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/config/locale_prefs.dart';
import '../../../core/constants/app_constants.dart';
import '../../../domain/entities/genre.dart';
import '../../../domain/entities/media_type.dart';
import '../../../domain/entities/movie.dart';
import '../../../domain/repositories/tmdb_repository.dart';

enum SearchStatus { idle, loading, loaded, error }

class SearchState extends Equatable {
  const SearchState({
    this.status = SearchStatus.idle,
    this.query = '',
    this.genreId,
    this.genreName,
    this.genreMediaType = MediaType.movie,
    this.results = const [],
    this.genres = const [],
    this.errorKey,
    this.errorDetail,
  });

  final SearchStatus status;
  final String query;
  final int? genreId;
  final String? genreName;
  final MediaType genreMediaType;
  final List<Movie> results;
  final List<Genre> genres;
  final String? errorKey;
  final String? errorDetail;

  bool get isGenreBrowse => genreId != null;

  SearchState copyWith({
    SearchStatus? status,
    String? query,
    int? genreId,
    String? genreName,
    MediaType? genreMediaType,
    List<Movie>? results,
    List<Genre>? genres,
    String? errorKey,
    String? errorDetail,
  }) =>
      SearchState(
        status: status ?? this.status,
        query: query ?? this.query,
        genreId: genreId,
        genreName: genreName ?? this.genreName,
        genreMediaType: genreMediaType ?? this.genreMediaType,
        results: results ?? this.results,
        genres: genres ?? this.genres,
        errorKey: errorKey,
        errorDetail: errorDetail,
      );

  @override
  List<Object?> get props => [
        status,
        query,
        genreId,
        genreName,
        genreMediaType,
        results,
        genres,
        errorKey,
        errorDetail,
      ];
}

abstract class SearchEvent extends Equatable {
  const SearchEvent();

  @override
  List<Object?> get props => const [];
}

class SearchInitRequested extends SearchEvent {
  const SearchInitRequested();
}

class SearchQueryChanged extends SearchEvent {
  const SearchQueryChanged(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

class SearchQuerySubmit extends SearchEvent {
  const SearchQuerySubmit(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

class GenreSelected extends SearchEvent {
  const GenreSelected({
    required this.genreId,
    required this.genreName,
    this.mediaType = MediaType.movie,
  });

  final int genreId;
  final String genreName;
  final MediaType mediaType;

  @override
  List<Object?> get props => [genreId, genreName, mediaType];
}

class SearchCleared extends SearchEvent {
  const SearchCleared();
}

class SearchBloc extends Bloc<SearchEvent, SearchState> {
  SearchBloc(this._repository) : super(const SearchState()) {
    on<SearchInitRequested>(_onInit);
    on<SearchQueryChanged>(_onQueryChanged);
    on<SearchQuerySubmit>(_onQuerySubmit);
    on<GenreSelected>(_onGenreSelected);
    on<SearchCleared>(
      (event, emit) => emit(const SearchState(status: SearchStatus.idle)),
    );
  }

  final TmdbRepository _repository;
  Timer? _debounce;

  Future<void> _onInit(
    SearchInitRequested event,
    Emitter<SearchState> emit,
  ) async {
    try {
      final genres = await _repository.getGenres(
        language: LocalePrefs.tmdbLanguage,
      );
      emit(state.copyWith(genres: genres));
    } on Object {
      // Los géneros son opcionales en la UI.
    }
  }

  Future<void> _onQueryChanged(
    SearchQueryChanged event,
    Emitter<SearchState> emit,
  ) async {
    _debounce?.cancel();
    final query = event.query.trim();
    emit(state.copyWith(status: SearchStatus.loading, query: query));

    if (query.isEmpty) {
      emit(state.copyWith(
        status: SearchStatus.idle,
        query: '',
        genreId: null,
        genreName: null,
        results: const [],
      ));
      return;
    }

    _debounce = Timer(AppConstants.searchDebounce, () {
      add(SearchQuerySubmit(query));
    });
  }

  Future<void> _onQuerySubmit(
    SearchQuerySubmit event,
    Emitter<SearchState> emit,
  ) async {
    try {
      final results = await _repository.searchAll(
        event.query,
        language: LocalePrefs.tmdbLanguage,
      );
      if (state.query != event.query) return;
      emit(state.copyWith(
        status: SearchStatus.loaded,
        results: results,
      ));
    } on Object catch (e) {
      if (state.query != event.query) return;
      emit(state.copyWith(
        status: SearchStatus.error,
        errorKey: 'networkError',
        errorDetail: e.toString(),
      ));
    }
  }

  Future<void> _onGenreSelected(
    GenreSelected event,
    Emitter<SearchState> emit,
  ) async {
    _debounce?.cancel();
    emit(state.copyWith(
      status: SearchStatus.loading,
      genreId: event.genreId,
      genreName: event.genreName,
      genreMediaType: event.mediaType,
      query: '',
      results: const [],
    ));
    try {
      final results = event.mediaType == MediaType.tv
          ? await _repository.discoverByTvGenre(
              event.genreId,
              language: LocalePrefs.tmdbLanguage,
            )
          : await _repository.discoverByGenre(
              event.genreId,
              language: LocalePrefs.tmdbLanguage,
            );
      emit(state.copyWith(status: SearchStatus.loaded, results: results));
    } on Object catch (e) {
      emit(state.copyWith(
        status: SearchStatus.error,
        errorKey: 'networkError',
        errorDetail: e.toString(),
      ));
    }
  }

  @override
  Future<void> close() {
    _debounce?.cancel();
    return super.close();
  }
}
