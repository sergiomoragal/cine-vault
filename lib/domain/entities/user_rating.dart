import 'package:equatable/equatable.dart';

import 'media_type.dart';

/// Valoración personal de una película o serie (solo puntuación, sin texto).
class UserRating extends Equatable {
  const UserRating({
    required this.movieId,
    required this.rating,
    this.movieTitle,
    this.moviePosterPath,
    this.updatedAt,
    this.mediaType = MediaType.movie,
  });

  final int movieId;
  final double rating;
  final String? movieTitle;
  final String? moviePosterPath;
  final DateTime? updatedAt;
  final MediaType mediaType;

  @override
  List<Object?> get props =>
      [movieId, rating, movieTitle, moviePosterPath, mediaType];
}
