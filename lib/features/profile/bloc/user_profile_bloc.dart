import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/media_type.dart';
import '../../../domain/entities/user_profile.dart';
import '../../../domain/entities/user_rating.dart';
import '../../../domain/entities/user_review.dart';
import '../../../domain/entities/watch_list_item.dart';
import '../../../domain/repositories/user_repository.dart';

enum UserProfileStatus { initial, loading, loaded, error }

class UserProfileState extends Equatable {
  const UserProfileState({
    this.status = UserProfileStatus.initial,
    this.targetUid,
    this.profile,
    this.reviews = const [],
    this.ratings = const [],
    this.favorites = const [],
    this.watchlist = const [],
    this.myFollowing = const {},
    this.followers = const [],
    this.following = const [],
    this.isSaving = false,
    this.errorKey,
  });

  final UserProfileStatus status;
  final String? targetUid;
  final UserProfile? profile;
  final List<UserReview> reviews;
  final List<UserRating> ratings;
  final List<WatchListItem> favorites;
  final List<WatchListItem> watchlist;

  /// Uids de usuarios que sigue el usuario actual.
  final Set<String> myFollowing;
  final List<UserProfile> followers;
  final List<UserProfile> following;
  final bool isSaving;
  final String? errorKey;

  bool get isFollowing => targetUid != null && myFollowing.contains(targetUid);

  UserProfileState copyWith({
    UserProfileStatus? status,
    String? targetUid,
    UserProfile? profile,
    List<UserReview>? reviews,
    List<UserRating>? ratings,
    List<WatchListItem>? favorites,
    List<WatchListItem>? watchlist,
    Set<String>? myFollowing,
    List<UserProfile>? followers,
    List<UserProfile>? following,
    bool? isSaving,
    String? errorKey,
  }) =>
      UserProfileState(
        status: status ?? this.status,
        targetUid: targetUid ?? this.targetUid,
        profile: profile ?? this.profile,
        reviews: reviews ?? this.reviews,
        ratings: ratings ?? this.ratings,
        favorites: favorites ?? this.favorites,
        watchlist: watchlist ?? this.watchlist,
        myFollowing: myFollowing ?? this.myFollowing,
        followers: followers ?? this.followers,
        following: following ?? this.following,
        isSaving: isSaving ?? this.isSaving,
        errorKey: errorKey,
      );

  @override
  List<Object?> get props => [
        status,
        targetUid,
        profile,
        reviews,
        ratings,
        favorites,
        watchlist,
        myFollowing,
        followers,
        following,
        isSaving,
        errorKey,
      ];
}

abstract class UserProfileEvent extends Equatable {
  const UserProfileEvent();

  @override
  List<Object?> get props => const [];
}

class UserProfileLoadRequested extends UserProfileEvent {
  const UserProfileLoadRequested(this.uid);

  final String uid;

  @override
  List<Object?> get props => [uid];
}

class UserFollowToggled extends UserProfileEvent {
  const UserFollowToggled();

  @override
  List<Object?> get props => const [];
}

class UserProfileItemRemoved extends UserProfileEvent {
  const UserProfileItemRemoved({
    required this.movieId,
    this.reviewId,
    this.mediaType = MediaType.movie,
  });

  final int movieId;
  final String? reviewId;
  final MediaType mediaType;

  @override
  List<Object?> get props => [movieId, reviewId, mediaType];
}

class _ProfileUpdated extends UserProfileEvent {
  const _ProfileUpdated(this.profile);

  final UserProfile? profile;

  @override
  List<Object?> get props => [profile];
}

class _ReviewsUpdated extends UserProfileEvent {
  const _ReviewsUpdated(this.reviews);

  final List<UserReview> reviews;

  @override
  List<Object?> get props => [reviews];
}

class _RatingsUpdated extends UserProfileEvent {
  const _RatingsUpdated(this.ratings);

  final List<UserRating> ratings;

  @override
  List<Object?> get props => [ratings];
}

class _FavoritesUpdated extends UserProfileEvent {
  const _FavoritesUpdated(this.items);

  final List<WatchListItem> items;

  @override
  List<Object?> get props => [items];
}

class _WatchlistUpdated extends UserProfileEvent {
  const _WatchlistUpdated(this.items);

  final List<WatchListItem> items;

  @override
  List<Object?> get props => [items];
}

class _MyFollowingUpdated extends UserProfileEvent {
  const _MyFollowingUpdated(this.uids);

  final Set<String> uids;

  @override
  List<Object?> get props => [uids];
}

class _FollowersUpdated extends UserProfileEvent {
  const _FollowersUpdated(this.users);

  final List<UserProfile> users;

  @override
  List<Object?> get props => [users];
}

class _FollowingUpdated extends UserProfileEvent {
  const _FollowingUpdated(this.users);

  final List<UserProfile> users;

  @override
  List<Object?> get props => [users];
}

class UserProfileBloc extends Bloc<UserProfileEvent, UserProfileState> {
  UserProfileBloc(this._users) : super(const UserProfileState()) {
    on<UserProfileLoadRequested>((event, emit) => _load(event.uid, emit));
    on<UserFollowToggled>((event, emit) => _toggleFollow(emit));
    on<UserProfileItemRemoved>(
      (event, emit) => _onItemRemoved(event, emit),
    );
    on<_ProfileUpdated>(
      (event, emit) => emit(state.copyWith(profile: event.profile)),
    );
    on<_ReviewsUpdated>(
      (event, emit) => emit(state.copyWith(reviews: event.reviews)),
    );
    on<_RatingsUpdated>(
      (event, emit) => emit(state.copyWith(ratings: event.ratings)),
    );
    on<_FavoritesUpdated>(
      (event, emit) => emit(state.copyWith(favorites: event.items)),
    );
    on<_WatchlistUpdated>(
      (event, emit) => emit(state.copyWith(watchlist: event.items)),
    );
    on<_MyFollowingUpdated>(
      (event, emit) => emit(state.copyWith(myFollowing: event.uids)),
    );
    on<_FollowersUpdated>(
      (event, emit) => emit(state.copyWith(followers: event.users)),
    );
    on<_FollowingUpdated>(
      (event, emit) => emit(state.copyWith(following: event.users)),
    );
  }

  final UserRepository _users;
  StreamSubscription<List<UserReview>>? _reviewsSub;
  StreamSubscription<List<UserRating>>? _ratingsSub;
  StreamSubscription<List<WatchListItem>>? _favoritesSub;
  StreamSubscription<List<WatchListItem>>? _watchlistSub;
  StreamSubscription<Set<String>>? _followingUidsSub;
  StreamSubscription<List<UserProfile>>? _followersSub;
  StreamSubscription<List<UserProfile>>? _followingSub;

  Future<void> _load(String uid, Emitter<UserProfileState> emit) async {
    await _cancelSubscriptions();
    emit(state.copyWith(
      status: UserProfileStatus.loading,
      targetUid: uid,
      errorKey: null,
    ));
    try {
      final profile = await _users.getUserProfile(uid);
      if (profile == null) {
        emit(state.copyWith(status: UserProfileStatus.error));
        return;
      }
      emit(state.copyWith(status: UserProfileStatus.loaded, profile: profile));
      _listenSafe(
        () => _users.userReviews(uid).listen(
          (items) => add(_ReviewsUpdated(items)),
          onError: (_) {},
        ),
        (sub) => _reviewsSub = sub,
      );
      _listenSafe(
        () => _users.userRatings(uid).listen(
          (items) => add(_RatingsUpdated(items)),
          onError: (_) {},
        ),
        (sub) => _ratingsSub = sub,
      );
      _listenSafe(
        () => _users.userWatchList(uid, WatchListType.favorites).listen(
          (items) => add(_FavoritesUpdated(items)),
          onError: (_) {},
        ),
        (sub) => _favoritesSub = sub,
      );
      _listenSafe(
        () => _users.userWatchList(uid, WatchListType.watchlist).listen(
          (items) => add(_WatchlistUpdated(items)),
          onError: (_) {},
        ),
        (sub) => _watchlistSub = sub,
      );
      _listenSafe(
        () => _users.followingUids().listen(
          (uids) => add(_MyFollowingUpdated(uids)),
          onError: (_) {},
        ),
        (sub) => _followingUidsSub = sub,
      );
      _listenSafe(
        () => _users.followers(uid).listen(
          (users) => add(_FollowersUpdated(users)),
          onError: (_) {},
        ),
        (sub) => _followersSub = sub,
      );
      _listenSafe(
        () => _users.following(uid).listen(
          (users) => add(_FollowingUpdated(users)),
          onError: (_) {},
        ),
        (sub) => _followingSub = sub,
      );
    } on Object catch (e) {
      emit(state.copyWith(
        status: UserProfileStatus.error,
        errorKey: _errorKey(e),
      ));
    }
  }

  Future<void> _toggleFollow(Emitter<UserProfileState> emit) async {
    if (state.isSaving) return;
    emit(state.copyWith(isSaving: true, errorKey: null));
    try {
      if (state.isFollowing) {
        await _users.unfollow(state.targetUid!);
      } else if (state.profile != null) {
        await _users.follow(state.profile!);
      }
      emit(state.copyWith(isSaving: false));
    } on Object catch (e) {
      emit(state.copyWith(isSaving: false, errorKey: _errorKey(e)));
    }
  }

  Future<void> _onItemRemoved(
    UserProfileItemRemoved event,
    Emitter<UserProfileState> emit,
  ) async {
    emit(state.copyWith(
      reviews: state.reviews
          .where(
            (r) =>
                r.mediaType != event.mediaType || r.movieId != event.movieId,
          )
          .toList(),
      ratings: state.ratings
          .where(
            (r) =>
                r.mediaType != event.mediaType || r.movieId != event.movieId,
          )
          .toList(),
    ));
    try {
      final reviewId = event.reviewId;
      if (reviewId != null) {
        await _users.deleteReview(event.mediaType, event.movieId, reviewId);
      }
      await _users.removeRating(event.mediaType, event.movieId);
    } on Object catch (e) {
      emit(state.copyWith(errorKey: _errorKey(e)));
    }
  }

  void _listenSafe<T>(
    StreamSubscription<T> Function() subscribe,
    void Function(StreamSubscription<T>?) store,
  ) {
    try {
      store(subscribe());
    } on Object {
      store(null);
    }
  }

  Future<void> _cancelSubscriptions() async {
    await _reviewsSub?.cancel();
    await _ratingsSub?.cancel();
    await _favoritesSub?.cancel();
    await _watchlistSub?.cancel();
    await _followingUidsSub?.cancel();
    await _followersSub?.cancel();
    await _followingSub?.cancel();
    _reviewsSub = null;
    _ratingsSub = null;
    _favoritesSub = null;
    _watchlistSub = null;
    _followingUidsSub = null;
    _followersSub = null;
    _followingSub = null;
  }

  String _errorKey(Object e) {
    if (e.toString().contains('firebase_not_configured')) {
      return 'firebaseNotConfigured';
    }
    if (e.toString().contains('permission-denied')) {
      return 'rulesNotDeployed';
    }
    return 'genericError';
  }

  @override
  Future<void> close() {
    _cancelSubscriptions();
    return super.close();
  }
}
