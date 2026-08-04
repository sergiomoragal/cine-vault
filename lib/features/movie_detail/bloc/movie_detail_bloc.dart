import 'dart:async';
import 'dart:math';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/config/locale_prefs.dart';
import '../../../domain/entities/cast.dart';
import '../../../domain/entities/media_type.dart';
import '../../../domain/entities/movie_detail.dart';
import '../../../domain/entities/movie_stats.dart';
import '../../../domain/entities/user_review.dart';
import '../../../domain/entities/video.dart';
import '../../../domain/entities/watch_list_item.dart';
import '../../../domain/repositories/tmdb_repository.dart';
import '../../../domain/repositories/user_repository.dart';

enum MovieDetailStatus { initial, loading, loaded, error }

class MovieDetailState extends Equatable {
  const MovieDetailState({
    this.status = MovieDetailStatus.initial,
    this.movieId,
    this.mediaType = MediaType.movie,
    this.movie,
    this.cast = const [],
    this.videos = const [],
    this.stats,
    this.reviews = const [],
    this.myRating,
    this.lists = const {},
    this.following = const {},
    this.isSaving = false,
    this.errorKey,
  });

  final MovieDetailStatus status;
  final int? movieId;
  final MediaType mediaType;
  final MovieDetail? movie;
  final List<CastMember> cast;
  final List<Video> videos;
  final MovieStats? stats;
  final List<UserReview> reviews;
  final double? myRating;
  final Set<WatchListType> lists;

  /// Usuarios a los que sigue el usuario actual.
  final Set<String> following;
  final bool isSaving;
  final String? errorKey;

  bool get isInFavorites => lists.contains(WatchListType.favorites);
  bool get isInWatchlist => lists.contains(WatchListType.watchlist);
  bool get isWatched => lists.contains(WatchListType.watched);

  MovieDetailState copyWith({
    MovieDetailStatus? status,
    int? movieId,
    MediaType? mediaType,
    MovieDetail? movie,
    List<CastMember>? cast,
    List<Video>? videos,
    MovieStats? stats,
    List<UserReview>? reviews,
    double? myRating,
    Set<WatchListType>? lists,
    Set<String>? following,
    bool? isSaving,
    String? errorKey,
  }) =>
      MovieDetailState(
        status: status ?? this.status,
        movieId: movieId ?? this.movieId,
        mediaType: mediaType ?? this.mediaType,
        movie: movie ?? this.movie,
        cast: cast ?? this.cast,
        videos: videos ?? this.videos,
        stats: stats ?? this.stats,
        reviews: reviews ?? this.reviews,
        myRating: myRating ?? this.myRating,
        lists: lists ?? this.lists,
        following: following ?? this.following,
        isSaving: isSaving ?? this.isSaving,
        errorKey: errorKey,
      );

  @override
  List<Object?> get props => [
        status,
        movieId,
        mediaType,
        movie,
        cast,
        videos,
        stats,
        reviews,
        myRating,
        lists,
        following,
        isSaving,
        errorKey,
      ];
}

abstract class MovieDetailEvent extends Equatable {
  const MovieDetailEvent();

  @override
  List<Object?> get props => const [];
}

class MovieDetailLoadRequested extends MovieDetailEvent {
  const MovieDetailLoadRequested(
    this.movieId, {
    this.mediaType = MediaType.movie,
  });

  final int movieId;
  final MediaType mediaType;

  @override
  List<Object?> get props => [movieId, mediaType];
}

class MovieDetailRetryRequested extends MovieDetailEvent {
  const MovieDetailRetryRequested(
    this.movieId, {
    this.mediaType = MediaType.movie,
  });

  final int movieId;
  final MediaType mediaType;

  @override
  List<Object?> get props => [movieId, mediaType];
}

class RatingChanged extends MovieDetailEvent {
  const RatingChanged(this.rating);

  final double rating;

  @override
  List<Object?> get props => [rating];
}

class ReviewSubmitted extends MovieDetailEvent {
  const ReviewSubmitted({required this.content});

  final String content;

  @override
  List<Object?> get props => [content];
}

class ReviewDeleted extends MovieDetailEvent {
  const ReviewDeleted(this.reviewId);

  final String reviewId;

  @override
  List<Object?> get props => [reviewId];
}

class ListToggled extends MovieDetailEvent {
  const ListToggled(this.type);

  final WatchListType type;

  @override
  List<Object?> get props => [type];
}

class _ReviewsUpdated extends MovieDetailEvent {
  const _ReviewsUpdated(this.reviews);

  final List<UserReview> reviews;

  @override
  List<Object?> get props => [reviews];
}

class _RatingUpdated extends MovieDetailEvent {
  const _RatingUpdated(this.rating);

  final double? rating;

  @override
  List<Object?> get props => [rating];
}

class _StatsUpdated extends MovieDetailEvent {
  const _StatsUpdated(this.stats);

  final MovieStats? stats;

  @override
  List<Object?> get props => [stats];
}

class _FollowingUpdated extends MovieDetailEvent {
  const _FollowingUpdated(this.uids);

  final Set<String> uids;

  @override
  List<Object?> get props => [uids];
}

class MovieDetailBloc extends Bloc<MovieDetailEvent, MovieDetailState> {
  MovieDetailBloc(this._tmdb, this._users) : super(const MovieDetailState()) {
    on<MovieDetailLoadRequested>(
      (event, emit) => _load(event.movieId, event.mediaType, emit),
    );
    on<MovieDetailRetryRequested>(
      (event, emit) => _load(event.movieId, event.mediaType, emit),
    );
    on<RatingChanged>(_onRatingChanged);
    on<ReviewSubmitted>(_onReviewSubmitted);
    on<ReviewDeleted>(_onReviewDeleted);
    on<ListToggled>(_onListToggled);
    on<_ReviewsUpdated>(
      (event, emit) => emit(state.copyWith(reviews: event.reviews)),
    );
    on<_RatingUpdated>(
      (event, emit) => emit(state.copyWith(myRating: event.rating)),
    );
    on<_StatsUpdated>(
      (event, emit) => emit(state.copyWith(stats: event.stats)),
    );
    on<_FollowingUpdated>(
      (event, emit) => emit(state.copyWith(following: event.uids)),
    );
  }

  final TmdbRepository _tmdb;
  final UserRepository _users;
  final Random _random = Random();

  int? _movieId;
  StreamSubscription<List<UserReview>>? _reviewsSub;
  StreamSubscription<double?>? _ratingSub;
  StreamSubscription<MovieStats?>? _statsSub;
  StreamSubscription<Set<String>>? _followingSub;

  Future<void> _load(
    int id,
    MediaType mediaType,
    Emitter<MovieDetailState> emit,
  ) async {
    _movieId = id;
    await _cancelSubscriptions();
    emit(state.copyWith(
      status: MovieDetailStatus.loading,
      movieId: id,
      mediaType: mediaType,
      errorKey: null,
    ));

    final language = LocalePrefs.tmdbLanguage;
    try {
      final List<Object> results;
      if (mediaType == MediaType.tv) {
        results = await Future.wait([
          _tmdb.getTvDetail(id, language: language),
          _tmdb.getTvCredits(id, language: language),
          _tmdb.getTvVideos(id, language: language),
        ]);
      } else {
        results = await Future.wait([
          _tmdb.getMovieDetail(id, language: language),
          _tmdb.getMovieCredits(id, language: language),
          _tmdb.getMovieVideos(id, language: language),
        ]);
      }
      emit(state.copyWith(
        status: MovieDetailStatus.loaded,
        movie: results[0] as MovieDetail,
        cast: results[1] as List<CastMember>,
        videos: results[2] as List<Video>,
      ));
      _subscribeStats(id, mediaType);
      _subscribeReviews(id, mediaType);
      _subscribeRating(id, mediaType);
      _subscribeFollowing();
      await _loadMembership(id, mediaType, emit);
    } on Object catch (e) {
      emit(state.copyWith(status: MovieDetailStatus.error, errorKey: _errorKey(e)));
    }
  }

  Future<void> _cancelSubscriptions() async {
    await _reviewsSub?.cancel();
    await _ratingSub?.cancel();
    await _statsSub?.cancel();
    await _followingSub?.cancel();
    _reviewsSub = null;
    _ratingSub = null;
    _statsSub = null;
    _followingSub = null;
  }

  void _subscribeReviews(int id, MediaType mediaType) {
    _reviewsSub = _users.movieReviews(mediaType, id).listen(
          (reviews) => add(_ReviewsUpdated(reviews)),
          onError: (_) {},
        );
  }

  void _subscribeRating(int id, MediaType mediaType) {
    _ratingSub = _users.myRating(mediaType, id).listen(
          (rating) => add(_RatingUpdated(rating)),
          onError: (_) {},
        );
  }

  void _subscribeStats(int id, MediaType mediaType) {
    _statsSub = _users.movieStats(mediaType, id).listen(
          (stats) => add(_StatsUpdated(stats)),
          onError: (_) {},
        );
  }

  void _subscribeFollowing() {
    _followingSub = _users.followingUids().listen(
          (uids) => add(_FollowingUpdated(uids)),
          onError: (_) {},
        );
  }

  Future<void> _loadMembership(
      int id, MediaType mediaType, Emitter<MovieDetailState> emit) async {
    try {
      final membership = await _users.listMembership(mediaType, id);
      emit(state.copyWith(lists: membership));
    } on Object {
      // Sin sesión o sin Firebase: listas vacías.
    }
  }

  Future<void> _onRatingChanged(
    RatingChanged event,
    Emitter<MovieDetailState> emit,
  ) async {
    final id = _movieId;
    if (id == null) return;
    emit(state.copyWith(isSaving: true, errorKey: null));
    try {
      await _users.setRating(
        state.mediaType,
        id,
        event.rating,
        movieTitle: state.movie?.title,
        moviePosterPath: state.movie?.posterPath,
      );
      emit(state.copyWith(myRating: event.rating, isSaving: false));
    } on Object catch (e) {
      emit(state.copyWith(isSaving: false, errorKey: _errorKey(e)));
    }
  }

  Future<void> _onReviewSubmitted(
    ReviewSubmitted event,
    Emitter<MovieDetailState> emit,
  ) async {
    final id = _movieId;
    final user = _users.currentUser;
    if (id == null || user == null) return;

    final existing = state.reviews
        .where((r) => r.userId == user.uid)
        .toList();
    if (existing.isNotEmpty) {
      for (final old in existing) {
        await _users.deleteReview(state.mediaType, id, old.id);
      }
    }

    final review = UserReview(
      id: _newId(),
      userId: user.uid,
      userName: user.displayName ?? 'Anónimo',
      movieId: id,
      movieTitle: state.movie?.title,
      moviePosterPath: state.movie?.posterPath,
      rating: 0,
      title: '',
      content: event.content,
      createdAt: DateTime.now(),
      mediaType: state.mediaType,
    );
    emit(state.copyWith(isSaving: true, errorKey: null));
    try {
      await _users.addReview(review);
      emit(state.copyWith(isSaving: false));
    } on Object catch (e) {
      emit(state.copyWith(isSaving: false, errorKey: _errorKey(e)));
    }
  }

  Future<void> _onReviewDeleted(
    ReviewDeleted event,
    Emitter<MovieDetailState> emit,
  ) async {
    final id = _movieId;
    if (id == null) return;
    emit(state.copyWith(
      reviews: state.reviews.where((r) => r.id != event.reviewId).toList(),
    ));
    try {
      await _users.deleteReview(state.mediaType, id, event.reviewId);
    } on Object catch (e) {
      emit(state.copyWith(errorKey: _errorKey(e)));
    }
  }

  Future<void> _onListToggled(
    ListToggled event,
    Emitter<MovieDetailState> emit,
  ) async {
    final movie = state.movie;
    if (movie == null) return;

    final current = Set<WatchListType>.from(state.lists);
    final optimistic = Set<WatchListType>.from(current);
    if (current.contains(event.type)) {
      optimistic.remove(event.type);
    } else {
      optimistic.add(event.type);
    }
    emit(state.copyWith(lists: optimistic, isSaving: true, errorKey: null));

    try {
      if (current.contains(event.type)) {
        await _users.removeFromList(movie.mediaType, event.type, movie.id);
      } else {
        await _users.addToList(
          event.type,
          WatchListItem(
            movieId: movie.id,
            title: movie.title,
            posterPath: movie.posterPath,
            addedAt: DateTime.now(),
            mediaType: movie.mediaType,
          ),
        );
      }
      emit(state.copyWith(isSaving: false));
    } on Object catch (e) {
      emit(state.copyWith(
        lists: current,
        isSaving: false,
        errorKey: _errorKey(e),
      ));
    }
  }

  String _newId() =>
      '${DateTime.now().microsecondsSinceEpoch}_${_random.nextInt(0xFFFFFF).toRadixString(16)}';

  String _errorKey(Object e) {
    if (e.toString().contains('firebase_not_configured')) {
      return 'firebaseNotConfigured';
    }
    if (e.toString().contains('auth_required')) return 'loggedOutPrompt';
    return 'genericError';
  }

  @override
  Future<void> close() {
    _cancelSubscriptions();
    return super.close();
  }
}
