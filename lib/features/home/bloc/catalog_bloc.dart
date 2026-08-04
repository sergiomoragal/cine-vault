import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/config/locale_prefs.dart';
import '../../../domain/entities/genre.dart';
import '../../../domain/entities/movie.dart';
import '../../../domain/repositories/tmdb_repository.dart';

enum CatalogTab { movies, tv }

class CatalogState extends Equatable {
  const CatalogState({
    this.status = CatalogStatus.initial,
    this.tab = CatalogTab.movies,
    this.nowPlaying = const [],
    this.upcoming = const [],
    this.popular = const [],
    this.topRated = const [],
    this.popularTv = const [],
    this.airingTodayTv = const [],
    this.onTheAirTv = const [],
    this.topRatedTv = const [],
    this.genres = const [],
    this.tvGenres = const [],
    this.errorKey,
    this.errorDetail,
  });

  final CatalogStatus status;
  final CatalogTab tab;
  final List<Movie> nowPlaying;
  final List<Movie> upcoming;
  final List<Movie> popular;
  final List<Movie> topRated;
  final List<Movie> popularTv;
  final List<Movie> airingTodayTv;
  final List<Movie> onTheAirTv;
  final List<Movie> topRatedTv;
  final List<Genre> genres;
  final List<Genre> tvGenres;
  final String? errorKey;
  final String? errorDetail;

  CatalogState copyWith({
    CatalogStatus? status,
    CatalogTab? tab,
    List<Movie>? nowPlaying,
    List<Movie>? upcoming,
    List<Movie>? popular,
    List<Movie>? topRated,
    List<Movie>? popularTv,
    List<Movie>? airingTodayTv,
    List<Movie>? onTheAirTv,
    List<Movie>? topRatedTv,
    List<Genre>? genres,
    List<Genre>? tvGenres,
    String? errorKey,
    String? errorDetail,
  }) =>
      CatalogState(
        status: status ?? this.status,
        tab: tab ?? this.tab,
        nowPlaying: nowPlaying ?? this.nowPlaying,
        upcoming: upcoming ?? this.upcoming,
        popular: popular ?? this.popular,
        topRated: topRated ?? this.topRated,
        popularTv: popularTv ?? this.popularTv,
        airingTodayTv: airingTodayTv ?? this.airingTodayTv,
        onTheAirTv: onTheAirTv ?? this.onTheAirTv,
        topRatedTv: topRatedTv ?? this.topRatedTv,
        genres: genres ?? this.genres,
        tvGenres: tvGenres ?? this.tvGenres,
        errorKey: errorKey,
        errorDetail: errorDetail,
      );

  @override
  List<Object?> get props => [
        status,
        tab,
        nowPlaying,
        upcoming,
        popular,
        topRated,
        popularTv,
        airingTodayTv,
        onTheAirTv,
        topRatedTv,
        genres,
        tvGenres,
        errorKey,
        errorDetail,
      ];
}

enum CatalogStatus { initial, loading, loaded, error }

abstract class CatalogEvent extends Equatable {
  const CatalogEvent();

  @override
  List<Object?> get props => const [];
}

class CatalogLoadRequested extends CatalogEvent {
  const CatalogLoadRequested();
}

class CatalogRefreshRequested extends CatalogEvent {
  const CatalogRefreshRequested();
}

class CatalogTabChanged extends CatalogEvent {
  const CatalogTabChanged(this.tab);

  final CatalogTab tab;

  @override
  List<Object?> get props => [tab];
}

class CatalogBloc extends Bloc<CatalogEvent, CatalogState> {
  CatalogBloc(this._repository) : super(const CatalogState()) {
    on<CatalogLoadRequested>(_onLoad);
    on<CatalogRefreshRequested>(_onLoad);
    on<CatalogTabChanged>(
      (event, emit) => emit(state.copyWith(tab: event.tab)),
    );
  }

  final TmdbRepository _repository;

  Future<void> _onLoad(
    CatalogEvent event,
    Emitter<CatalogState> emit,
  ) async {
    final isRefresh = state.status == CatalogStatus.loaded;
    emit(state.copyWith(
      status: isRefresh ? CatalogStatus.loaded : CatalogStatus.loading,
    ));

    final language = LocalePrefs.tmdbLanguage;
    try {
      final results = await Future.wait([
        _repository.getNowPlaying(language: language),
        _repository.getUpcoming(language: language),
        _repository.getPopular(language: language),
        _repository.getTopRated(language: language),
        _repository.getPopularTv(language: language),
        _repository.getAiringTodayTv(language: language),
        _repository.getOnTheAirTv(language: language),
        _repository.getTopRatedTv(language: language),
        _repository.getGenres(language: language),
        _repository.getTvGenres(language: language),
      ]);

      emit(state.copyWith(
        status: CatalogStatus.loaded,
        nowPlaying: results[0] as List<Movie>,
        upcoming: results[1] as List<Movie>,
        popular: results[2] as List<Movie>,
        topRated: results[3] as List<Movie>,
        popularTv: results[4] as List<Movie>,
        airingTodayTv: results[5] as List<Movie>,
        onTheAirTv: results[6] as List<Movie>,
        topRatedTv: results[7] as List<Movie>,
        genres: results[8] as List<Genre>,
        tvGenres: results[9] as List<Genre>,
        errorKey: null,
      ));
    } on Object catch (e) {
      emit(state.copyWith(
        status: CatalogStatus.error,
        errorKey: _errorKey(e),
        errorDetail: e.toString(),
      ));
    }
  }

  String _errorKey(Object e) {
    if (e.toString().contains('network')) return 'networkError';
    return 'genericError';
  }
}
