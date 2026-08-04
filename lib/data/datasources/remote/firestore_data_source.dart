import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;

import '../../../core/config/app_config.dart';
import '../../../domain/entities/app_user.dart';
import '../../../domain/entities/media_type.dart';
import '../../../domain/entities/user_profile.dart';
import '../../../domain/entities/user_rating.dart';
import '../../../domain/entities/watch_list_item.dart';
import '../../../core/error/failures.dart';

/// Fuente de datos remota: Auth + Firestore.
///
/// Si Firebase no está configurado, los métodos lanzan
/// [FirebaseUnavailableFailure].
class FirestoreDataSource {
  FirebaseFirestore get _db => FirebaseFirestore.instance;
  fb.FirebaseAuth get _auth => fb.FirebaseAuth.instance;

  bool get _ready => AppConfig.firebaseAvailable;

  void _ensureReady() {
    if (!_ready) throw const FirebaseUnavailableFailure();
  }

  // ---- Auth ----

  Stream<AppUser?> authStateChanges() {
    if (!_ready) return const Stream.empty();
    return _auth.authStateChanges().map(_fromUser);
  }

  AppUser? get currentUser => _ready ? _fromUser(_auth.currentUser) : null;

  AppUser? _fromUser(fb.User? user) {
    if (user == null) return null;
    return AppUser(
      uid: user.uid,
      email: user.email,
      displayName: user.displayName,
      photoUrl: user.photoURL,
    );
  }

  Future<AppUser?> signInWithEmailAndPassword(String email, String password) async {
    _ensureReady();
    final cred = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    return _fromUser(cred.user);
  }

  Future<AppUser?> registerWithEmailAndPassword({
    required String name,
    required String username,
    required String email,
    required String password,
  }) async {
    _ensureReady();
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    await cred.user?.updateDisplayName(name);
    await cred.user?.reload();
    await _db.collection('users').doc(cred.user!.uid).set({
      'email': email.trim(),
      'displayName': name,
      'username': username,
      'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    return _fromUser(cred.user);
  }

  Future<AppUser?> signInWithGoogle(String idToken, String accessToken) async {
    _ensureReady();
    final credential = fb.GoogleAuthProvider.credential(
      idToken: idToken,
      accessToken: accessToken,
    );
    final result = await _auth.signInWithCredential(credential);
    await _db.collection('users').doc(result.user!.uid).set({
      'email': result.user?.email,
      'displayName': result.user?.displayName,
      'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    return _fromUser(result.user);
  }

  Future<void> signOut() async {
    _ensureReady();
    await _auth.signOut();
  }

  // ---- Perfil de usuario ----

  UserProfile _profileFromDoc(String uid, Map<String, dynamic> data) =>
      UserProfile(
        uid: uid,
        username: data['username'] as String?,
        displayName: data['displayName'] as String?,
        email: data['email'] as String?,
      );

  Future<UserProfile?> getUserProfile(String uid) async {
    _ensureReady();
    final doc = await _db.collection('users').doc(uid).get();
    if (!doc.exists) return null;
    return _profileFromDoc(uid, doc.data()!);
  }

  /// Búsqueda de usuarios por prefijo de nombre de usuario o de nombre visible.
  Future<List<UserProfile>> searchUsers(String query) async {
    _ensureReady();
    final q = query.trim();
    if (q.isEmpty) return const [];
    final end = '$q\uf8ff';
    final usernameSnap = await _db
        .collection('users')
        .where('username', isGreaterThanOrEqualTo: q)
        .where('username', isLessThanOrEqualTo: end)
        .orderBy('username')
        .limit(20)
        .get();
    final displayNameSnap = await _db
        .collection('users')
        .where('displayName', isGreaterThanOrEqualTo: q)
        .where('displayName', isLessThanOrEqualTo: end)
        .orderBy('displayName')
        .limit(20)
        .get();
    final merged = <String, UserProfile>{};
    for (final doc in [...usernameSnap.docs, ...displayNameSnap.docs]) {
      final profile = _profileFromDoc(doc.id, doc.data());
      merged[doc.id] = profile;
    }
    return merged.values.toList()..sort((a, b) => a.name.compareTo(b.name));
  }

  Future<void> setUsername(String uid, String username) async {
    _ensureReady();
    await _db
        .collection('users')
        .doc(uid)
        .set({'username': username}, SetOptions(merge: true));
    await _auth.currentUser?.updateDisplayName(username);
  }

  // ---- Seguir usuarios ----

  Future<void> follow(
    String me,
    UserProfile target,
    UserProfile meProfile,
  ) async {
    _ensureReady();
    await _db
        .collection('users')
        .doc(me)
        .collection('following')
        .doc(target.uid)
        .set({
          'targetUid': target.uid,
          'targetUsername': target.username,
          'targetDisplayName': target.displayName,
          'followerUid': me,
          'followerUsername': meProfile.username,
          'followerDisplayName': meProfile.displayName,
          'followedAt': FieldValue.serverTimestamp(),
        });
  }

  Future<void> unfollow(String me, String targetUid) async {
    _ensureReady();
    await _db
        .collection('users')
        .doc(me)
        .collection('following')
        .doc(targetUid)
        .delete();
  }

  Stream<Set<String>> followingUids(String uid) {
    _ensureReady();
    return _db
        .collection('users')
        .doc(uid)
        .collection('following')
        .snapshots()
        .map((snap) => snap.docs.map((doc) => doc.id).toSet());
  }

  /// A quién sigue el usuario [uid].
  Stream<List<UserProfile>> followingList(String uid) {
    _ensureReady();
    return _db
        .collection('users')
        .doc(uid)
        .collection('following')
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) {
              final data = doc.data();
              return UserProfile(
                uid: (data['targetUid'] as String?) ?? doc.id,
                username: data['targetUsername'] as String?,
                displayName: data['targetDisplayName'] as String?,
              );
            })
            .toList());
  }

  /// Quién sigue al usuario [uid] (consulta collection group).
  Stream<List<UserProfile>> followersList(String uid) {
    _ensureReady();
    return _db
        .collectionGroup('following')
        .where('targetUid', isEqualTo: uid)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) {
              final data = doc.data();
              return UserProfile(
                uid: (data['followerUid'] as String?) ?? doc.id,
                username: data['followerUsername'] as String?,
                displayName: data['followerDisplayName'] as String?,
              );
            })
            .toList());
  }

  // ---- Reseñas ----

  /// Clave de documento que separa películas de series: películas `123`,
  /// series `tv_123` (evita colisiones de ids entre tipos).
  String _mediaKey(MediaType type, int id) => MediaRef(type, id).key;

  DocumentReference<Map<String, dynamic>> _mediaDoc(
      MediaType type, int id) {
    return _db.collection('movies').doc(_mediaKey(type, id));
  }

  Stream<List<Map<String, dynamic>>> movieReviews(
      MediaType mediaType, int movieId) {
    _ensureReady();
    return _mediaDoc(mediaType, movieId)
        .collection('reviews')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => {'id': doc.id, ...doc.data()})
            .toList());
  }

  Future<void> addReview(String id, Map<String, dynamic> data) async {
    _ensureReady();
    final type = data['mediaType'] == 'tv'
        ? MediaType.tv
        : MediaType.movie;
    await _mediaDoc(type, (data['movieId'] as num).toInt())
        .collection('reviews')
        .doc(id)
        .set(data);
  }

  Future<void> deleteReview(String mediaKey, String reviewId) async {
    _ensureReady();
    await _db
        .collection('movies')
        .doc(mediaKey)
        .collection('reviews')
        .doc(reviewId)
        .delete();
  }

  /// Reseñas de un usuario en todo el catálogo.
  Stream<List<Map<String, dynamic>>> userReviews(String uid) {
    _ensureReady();
    return _db
        .collectionGroup('reviews')
        .where('userId', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => {'id': doc.id, ...doc.data()})
            .toList());
  }

  // ---- Estadísticas de película ----

  Stream<Map<String, dynamic>?> movieStats(
      MediaType mediaType, int movieId) {
    _ensureReady();
    return _mediaDoc(mediaType, movieId)
        .snapshots()
        .map((doc) => doc.exists ? doc.data() : null);
  }

  /// Actualiza total/count de la película o serie según un delta.
  Future<void> updateMovieTotals(
      MediaType mediaType, int movieId, double totalDelta, int countDelta) async {
    _ensureReady();
    await _mediaDoc(mediaType, movieId).set(
      {
        'total': FieldValue.increment(totalDelta),
        'count': FieldValue.increment(countDelta),
      },
      SetOptions(merge: true),
    );
  }

  // ---- Puntuación personal ----

  Stream<double?> myRating(String uid, MediaType mediaType, int movieId) {
    _ensureReady();
    return _db
        .collection('users')
        .doc(uid)
        .collection('ratings')
        .doc(_mediaKey(mediaType, movieId))
        .snapshots()
        .map((doc) => (doc.data()?['rating'] as num?)?.toDouble());
  }

  Future<double?> getRating(
      String uid, MediaType mediaType, int movieId) async {
    _ensureReady();
    final doc = await _db
        .collection('users')
        .doc(uid)
        .collection('ratings')
        .doc(_mediaKey(mediaType, movieId))
        .get();
    return (doc.data()?['rating'] as num?)?.toDouble();
  }

  Future<void> setRating(
    String uid,
    MediaType mediaType,
    int movieId,
    double rating, {
    String? movieTitle,
    String? moviePosterPath,
  }) async {
    _ensureReady();
    await _db
        .collection('users')
        .doc(uid)
        .collection('ratings')
        .doc(_mediaKey(mediaType, movieId))
        .set({
          'rating': rating,
          'movieTitle': movieTitle,
          'moviePosterPath': moviePosterPath,
          'movieId': movieId,
          'mediaType': mediaType.name,
          'updatedAt': FieldValue.serverTimestamp(),
        });
  }

  Future<void> removeRating(String uid, MediaType mediaType, int movieId) async {
    _ensureReady();
    await _db
        .collection('users')
        .doc(uid)
        .collection('ratings')
        .doc(_mediaKey(mediaType, movieId))
        .delete();
  }

  /// Valoraciones de un usuario en todo el catálogo.
  Stream<List<UserRating>> userRatings(String uid) {
    _ensureReady();
    return _db
        .collection('users')
        .doc(uid)
        .collection('ratings')
        .snapshots()
        .map((snap) => snap.docs.map((doc) {
              final data = doc.data();
              final ref = parseMediaKey(doc.id);
              final ts = data['updatedAt'];
              return UserRating(
                movieId: ref.id,
                movieTitle: data['movieTitle'] as String?,
                moviePosterPath: data['moviePosterPath'] as String?,
                rating: (data['rating'] as num?)?.toDouble() ?? 0,
                updatedAt: ts is Timestamp ? ts.toDate() : null,
                mediaType: ref.type,
              );
            }).toList());
  }

  // ---- Listas ----

  Future<Set<String>> listMembership(
      String uid, MediaType mediaType, int movieId) async {
    _ensureReady();
    final key = _mediaKey(mediaType, movieId);
    final results = await Future.wait(WatchListType.values.map((type) async {
      final doc = await _db
          .collection('users')
          .doc(uid)
          .collection('lists')
          .doc(type.name)
          .collection('items')
          .doc(key)
          .get();
      return doc.exists ? type.name : null;
    }));
    return results.whereType<String>().toSet();
  }

  Stream<List<Map<String, dynamic>>> watchList(String uid, WatchListType type) {
    _ensureReady();
    return _db
        .collection('users')
        .doc(uid)
        .collection('lists')
        .doc(type.name)
        .collection('items')
        .orderBy('addedAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => {
                  'id': doc.id,
                  'addedAt': (doc.data()['addedAt'] as Object?) ?? DateTime.now(),
                  ...doc.data(),
                })
            .toList());
  }

  Future<void> addToList(
      String uid, WatchListType type, Map<String, dynamic> data) async {
    _ensureReady();
    final mediaType = data['mediaType'] == 'tv'
        ? MediaType.tv
        : MediaType.movie;
    await _db
        .collection('users')
        .doc(uid)
        .collection('lists')
        .doc(type.name)
        .collection('items')
        .doc(_mediaKey(mediaType, (data['movieId'] as num).toInt()))
        .set(data);
  }

  Future<void> removeFromList(
      String uid, WatchListType type, MediaType mediaType, int movieId) async {
    _ensureReady();
    await _db
        .collection('users')
        .doc(uid)
        .collection('lists')
        .doc(type.name)
        .collection('items')
        .doc(_mediaKey(mediaType, movieId))
        .delete();
  }
}
