import 'package:cloud_firestore/cloud_firestore.dart' as fs;
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:google_sign_in/google_sign_in.dart';

import '../../core/error/failures.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/entities/media_type.dart';
import '../../domain/entities/movie_stats.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/entities/user_rating.dart';
import '../../domain/entities/user_review.dart';
import '../../domain/entities/watch_list_item.dart';
import '../../domain/repositories/user_repository.dart';
import '../datasources/remote/firestore_data_source.dart';

class UserRepositoryImpl implements UserRepository {
  UserRepositoryImpl(this._dataSource);

  final FirestoreDataSource _dataSource;

  Failure _map(Object e) {
    if (e is Failure) return e;
    if (e is fb.FirebaseAuthException) {
      return AuthFailure(message: '${e.code} ${e.message ?? ''}');
    }
    if (e is fs.FirebaseException) {
      return ServerFailure(message: e.code);
    }
    return const ServerFailure();
  }

  String get _uid {
    final user = _dataSource.currentUser;
    if (user == null) {
      throw const AuthFailure(message: 'auth_required');
    }
    return user.uid;
  }

  // ---- Auth ----

  @override
  Stream<AppUser?> get authStateChanges => _dataSource.authStateChanges();

  @override
  AppUser? get currentUser => _dataSource.currentUser;

  @override
  Future<AppUser?> signInWithEmailAndPassword(String email, String password) async {
    try {
      return await _dataSource.signInWithEmailAndPassword(email, password);
    } catch (e) {
      throw _map(e);
    }
  }

  @override
  Future<AppUser?> registerWithEmailAndPassword({
    required String name,
    required String username,
    required String email,
    required String password,
  }) async {
    try {
      return await _dataSource.registerWithEmailAndPassword(
        name: name,
        username: username,
        email: email,
        password: password,
      );
    } catch (e) {
      throw _map(e);
    }
  }

  @override
  Future<AppUser?> signInWithGoogle() async {
    try {
      final google = GoogleSignIn();
      final account = await google.signIn();
      if (account == null) return null;
      final auth = await account.authentication;
      return await _dataSource.signInWithGoogle(
        auth.idToken!,
        auth.accessToken!,
      );
    } on Failure {
      rethrow;
    } catch (e) {
      throw _map(e);
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await GoogleSignIn().signOut();
      await _dataSource.signOut();
    } catch (e) {
      throw _map(e);
    }
  }

  // ---- Reseñas / estadísticas ----

  @override
  Future<UserProfile?> getUserProfile(String uid) async {
    try {
      return await _dataSource.getUserProfile(uid);
    } catch (e) {
      throw _map(e);
    }
  }

  @override
  Future<List<UserProfile>> searchUsers(String query) async {
    try {
      return await _dataSource.searchUsers(query);
    } catch (e) {
      throw _map(e);
    }
  }

  @override
  Future<void> setUsername(String username) async {
    try {
      final uid = _uid;
      await _dataSource.setUsername(uid, username.trim());
    } catch (e) {
      throw _map(e);
    }
  }

  // ---- Seguir usuarios ----

  @override
  Future<void> follow(UserProfile target) async {
    try {
      final me = currentUser;
      if (me == null) throw const AuthFailure(message: 'auth_required');
      final meProfile = await _dataSource.getUserProfile(me.uid) ??
          UserProfile(uid: me.uid, displayName: me.displayName);
      await _dataSource.follow(me.uid, target, meProfile);
    } catch (e) {
      throw _map(e);
    }
  }

  @override
  Future<void> unfollow(String targetUid) async {
    try {
      final me = currentUser;
      if (me == null) throw const AuthFailure(message: 'auth_required');
      await _dataSource.unfollow(me.uid, targetUid);
    } catch (e) {
      throw _map(e);
    }
  }

  @override
  Stream<Set<String>> followingUids() {
    if (currentUser == null) return Stream.value(const {});
    return _dataSource.followingUids(currentUser!.uid);
  }

  @override
  Stream<List<UserProfile>> following(String uid) =>
      _dataSource.followingList(uid);

  @override
  Stream<List<UserProfile>> followers(String uid) =>
      _dataSource.followersList(uid);

  @override
  Stream<MovieStats?> movieStats(MediaType mediaType, int movieId) =>
      _dataSource
          .movieStats(mediaType, movieId)
          .map((data) {
            if (data == null) return null;
            final total = (data['total'] as num?)?.toDouble() ?? 0;
            final count = (data['count'] as num?)?.toInt() ?? 0;
            return MovieStats(
              averageRating: count == 0 ? 0 : total / count,
              ratingsCount: count,
            );
          });

  @override
  Stream<List<UserReview>> movieReviews(
          MediaType mediaType, int movieId) =>
      _dataSource
          .movieReviews(mediaType, movieId)
          .map((items) => items
              .map((item) => UserReview.fromMap(
                    item['id'] as String,
                    Map<String, dynamic>.from(item),
                  ))
              .toList());

  @override
  Stream<List<UserReview>> userReviews(String uid) => _dataSource
      .userReviews(uid)
      .map((items) => items
          .map((item) => UserReview.fromMap(
                item['id'] as String,
                Map<String, dynamic>.from(item),
              ))
          .toList());

  @override
  Future<void> addReview(UserReview review) async {
    try {
      await _dataSource.addReview(review.id, review.toMap());
      // Actualiza estadísticas del contenido (best-effort).
      await _safeUpdateTotals(review.mediaType, review.movieId, review.rating, 1);
    } catch (e) {
      throw _map(e);
    }
  }

  @override
  Future<void> deleteReview(
      MediaType mediaType, int movieId, String reviewId) async {
    try {
      await _dataSource.deleteReview(
        MediaRef(mediaType, movieId).key,
        reviewId,
      );
    } catch (e) {
      throw _map(e);
    }
  }

  Future<void> _safeUpdateTotals(
      MediaType mediaType, int movieId, double rating, int count) async {
    try {
      await _dataSource.updateMovieTotals(mediaType, movieId, rating, count);
    } on Exception {
      // Offline o sin permisos: se sincronizará después con Cloud Functions.
    }
  }

  // ---- Puntuación ----

  @override
  Stream<double?> myRating(MediaType mediaType, int movieId) {
    if (currentUser == null) return Stream.value(null);
    return _dataSource.myRating(currentUser!.uid, mediaType, movieId);
  }

  @override
  Future<void> setRating(
    MediaType mediaType,
    int movieId,
    double rating, {
    String? movieTitle,
    String? moviePosterPath,
  }) async {
    try {
      final uid = _uid;
      final oldRating = await _dataSource.getRating(uid, mediaType, movieId);
      await _dataSource.setRating(
        uid,
        mediaType,
        movieId,
        rating,
        movieTitle: movieTitle,
        moviePosterPath: moviePosterPath,
      );
      final countDelta = oldRating == null ? 1 : 0;
      final totalDelta = rating - (oldRating ?? 0);
      await _safeUpdateTotals(mediaType, movieId, totalDelta, countDelta);
    } catch (e) {
      throw _map(e);
    }
  }

  @override
  Stream<List<UserRating>> userRatings(String uid) {
    if (uid.isEmpty) return Stream.value(const []);
    return _dataSource.userRatings(uid);
  }

  @override
  Future<void> removeRating(MediaType mediaType, int movieId) async {
    try {
      final uid = _uid;
      final oldRating = await _dataSource.getRating(uid, mediaType, movieId);
      await _dataSource.removeRating(uid, mediaType, movieId);
      if (oldRating != null) {
        await _safeUpdateTotals(mediaType, movieId, -oldRating, -1);
      }
    } catch (e) {
      throw _map(e);
    }
  }

  // ---- Listas ----

  @override
  Future<Set<WatchListType>> listMembership(
      MediaType mediaType, int movieId) async {
    if (currentUser == null) return {};
    try {
      final raw =
          await _dataSource.listMembership(currentUser!.uid, mediaType, movieId);
      return raw.map((name) => WatchListType.values.byName(name)).toSet();
    } catch (e) {
      throw _map(e);
    }
  }

  @override
  Stream<List<WatchListItem>> watchList(WatchListType type) {
    if (currentUser == null) return Stream.value(const []);
    return userWatchList(currentUser!.uid, type);
  }

  @override
  Stream<List<WatchListItem>> userWatchList(String uid, WatchListType type) {
    return _dataSource
        .watchList(uid, type)
        .map((items) => items
            .map((item) {
              final ref = parseMediaKey(item['id'].toString());
              return WatchListItem.fromMap(
                ref.id,
                Map<String, dynamic>.from(item)
                  ..['mediaType'] = ref.type.name,
              );
            })
            .toList());
  }

  @override
  Future<void> addToList(WatchListType type, WatchListItem item) async {
    try {
      await _dataSource.addToList(_uid, type, {
        'movieId': item.movieId,
        'title': item.title,
        'posterPath': item.posterPath,
        'addedAt': item.addedAt,
        'mediaType': item.mediaType.name,
      });
    } catch (e) {
      throw _map(e);
    }
  }

  @override
  Future<void> removeFromList(
      MediaType mediaType, WatchListType type, int movieId) async {
    try {
      await _dataSource.removeFromList(_uid, type, mediaType, movieId);
    } catch (e) {
      throw _map(e);
    }
  }
}
