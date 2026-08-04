import '../entities/app_user.dart';
import '../entities/media_type.dart';
import '../entities/movie_stats.dart';
import '../entities/user_profile.dart';
import '../entities/user_rating.dart';
import '../entities/user_review.dart';
import '../entities/watch_list_item.dart';

/// Autenticación + datos de usuario en Firebase.
abstract class UserRepository {
  // ---- Auth ----
  Stream<AppUser?> get authStateChanges;
  AppUser? get currentUser;
  Future<AppUser?> signInWithEmailAndPassword(String email, String password);
  Future<AppUser?> registerWithEmailAndPassword({
    required String name,
    required String username,
    required String email,
    required String password,
  });
  Future<AppUser?> signInWithGoogle();
  Future<void> signOut();

  // ---- Perfil ----
  Future<UserProfile?> getUserProfile(String uid);
  Future<List<UserProfile>> searchUsers(String query);
  Future<void> setUsername(String username);

  // ---- Seguir usuarios ----
  Future<void> follow(UserProfile target);
  Future<void> unfollow(String targetUid);
  Stream<Set<String>> followingUids();
  Stream<List<UserProfile>> following(String uid);
  Stream<List<UserProfile>> followers(String uid);

  // ---- Reseñas / estadísticas ----
  Stream<MovieStats?> movieStats(MediaType mediaType, int movieId);
  Stream<List<UserReview>> movieReviews(MediaType mediaType, int movieId);
  Stream<List<UserReview>> userReviews(String uid);
  Future<void> addReview(UserReview review);
  Future<void> deleteReview(
      MediaType mediaType, int movieId, String reviewId);

  // ---- Puntuación ----
  Stream<double?> myRating(MediaType mediaType, int movieId);
  Stream<List<UserRating>> userRatings(String uid);
  Future<void> setRating(
    MediaType mediaType,
    int movieId,
    double rating, {
    String? movieTitle,
    String? moviePosterPath,
  });
  Future<void> removeRating(MediaType mediaType, int movieId);

  // ---- Listas ----
  Future<Set<WatchListType>> listMembership(MediaType mediaType, int movieId);
  Stream<List<WatchListItem>> watchList(WatchListType type);
  Stream<List<WatchListItem>> userWatchList(String uid, WatchListType type);
  Future<void> addToList(WatchListType type, WatchListItem item);
  Future<void> removeFromList(
      MediaType mediaType, WatchListType type, int movieId);
}
