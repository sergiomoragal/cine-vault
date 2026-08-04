import 'package:equatable/equatable.dart';

import '../../../core/config/app_config.dart';
import 'media_type.dart';

/// Resumen de una película o serie (listados de TMDB).
class Movie extends Equatable {
  const Movie({
    required this.id,
    required this.title,
    this.overview,
    this.posterPath,
    this.backdropPath,
    this.voteAverage = 0,
    this.voteCount = 0,
    this.releaseDate,
    this.genreIds = const [],
    this.mediaType = MediaType.movie,
  });

  final int id;
  final String title;
  final String? overview;
  final String? posterPath;
  final String? backdropPath;
  final double voteAverage;
  final int voteCount;
  final String? releaseDate;
  final List<int> genreIds;
  final MediaType mediaType;

  bool get isTv => mediaType == MediaType.tv;

  factory Movie.fromJson(Map<String, dynamic> json) =>
      Movie._fromJson(json, mediaTypeFromJson(json));

  /// Crea una [Movie] marcada como serie (para listados /tv/*).
  factory Movie.tvFromJson(Map<String, dynamic> json) =>
      Movie._fromJson(json, MediaType.tv);

  static MediaType mediaTypeFromJson(Map<String, dynamic> json) =>
      json['media_type'] == 'tv' ? MediaType.tv : MediaType.movie;

  factory Movie._fromJson(Map<String, dynamic> json, MediaType mediaType) =>
      Movie(
        id: json['id'] as int,
        title: (json['title'] as String?) ?? (json['name'] as String?) ?? '',
        overview: json['overview'] as String?,
        posterPath: json['poster_path'] as String?,
        backdropPath: json['backdrop_path'] as String?,
        voteAverage: (json['vote_average'] as num?)?.toDouble() ?? 0,
        voteCount: (json['vote_count'] as num?)?.toInt() ?? 0,
        releaseDate: json['release_date'] as String?,
        genreIds: ((json['genre_ids'] as List?) ?? const []).cast<int>(),
        mediaType: mediaType,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'overview': overview,
        'poster_path': posterPath,
        'backdrop_path': backdropPath,
        'vote_average': voteAverage,
        'vote_count': voteCount,
        'release_date': releaseDate,
        'genre_ids': genreIds,
        'media_type': mediaType.name,
      };

  String? get posterUrl => AppConfig.imageUrl(posterPath);
  String? get backdropUrl => AppConfig.imageUrl(backdropPath, size: 'original');

  @override
  List<Object?> get props => [id, title, mediaType];
}
