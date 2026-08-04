import 'package:equatable/equatable.dart';

import 'media_type.dart';

/// Reseña pública de una película o serie escrita por un usuario.
class UserReview extends Equatable {
  const UserReview({
    required this.id,
    required this.userId,
    required this.userName,
    required this.movieId,
    this.movieTitle,
    this.moviePosterPath,
    required this.rating,
    required this.title,
    required this.content,
    required this.createdAt,
    this.mediaType = MediaType.movie,
  });

  final String id;
  final String userId;
  final String userName;
  final int movieId;
  final String? movieTitle;
  final String? moviePosterPath;
  final double rating;
  final String title;
  final String content;
  final DateTime createdAt;
  final MediaType mediaType;

  factory UserReview.fromMap(String id, Map<String, dynamic> map) => UserReview(
        id: id,
        userId: (map['userId'] as String?) ?? '',
        userName: (map['userName'] as String?) ?? 'Anónimo',
        movieId: (map['movieId'] as num?)?.toInt() ?? 0,
        movieTitle: map['movieTitle'] as String?,
        moviePosterPath: map['moviePosterPath'] as String?,
        rating: (map['rating'] as num?)?.toDouble() ?? 0,
        title: (map['title'] as String?) ?? '',
        content: (map['content'] as String?) ?? '',
        createdAt: (map['createdAt'] as Object?) is DateTime
            ? map['createdAt'] as DateTime
            : DateTime.now(),
        mediaType: _parseMediaType(map['mediaType']),
      );

  Map<String, dynamic> toMap() => {
        'userId': userId,
        'userName': userName,
        'movieId': movieId,
        'movieTitle': movieTitle,
        'moviePosterPath': moviePosterPath,
        'rating': rating,
        'title': title,
        'content': content,
        'createdAt': createdAt,
        'mediaType': mediaType.name,
      };

  UserReview copyWith({
    String? id,
    String? userId,
    String? userName,
    int? movieId,
    String? movieTitle,
    String? moviePosterPath,
    double? rating,
    String? title,
    String? content,
    DateTime? createdAt,
    MediaType? mediaType,
  }) =>
      UserReview(
        id: id ?? this.id,
        userId: userId ?? this.userId,
        userName: userName ?? this.userName,
        movieId: movieId ?? this.movieId,
        movieTitle: movieTitle ?? this.movieTitle,
        moviePosterPath: moviePosterPath ?? this.moviePosterPath,
        rating: rating ?? this.rating,
        title: title ?? this.title,
        content: content ?? this.content,
        createdAt: createdAt ?? this.createdAt,
        mediaType: mediaType ?? this.mediaType,
      );

  @override
  List<Object?> get props => [id, content, rating];
}

MediaType _parseMediaType(Object? value) =>
    value == 'tv' ? MediaType.tv : MediaType.movie;
