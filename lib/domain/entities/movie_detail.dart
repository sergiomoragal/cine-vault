import 'media_type.dart';
import 'movie.dart';

/// Detalle completo de una película o serie (endpoints /movie/{id} y /tv/{id}).
class MovieDetail extends Movie {
  const MovieDetail({
    required super.id,
    required super.title,
    super.overview,
    super.posterPath,
    super.backdropPath,
    super.voteAverage,
    super.voteCount,
    super.releaseDate,
    super.genreIds,
    super.mediaType = MediaType.movie,
    this.genres = const [],
    this.runtime = 0,
    this.status,
    this.tagline,
    this.homepage,
    this.budget = 0,
    this.revenue = 0,
    this.numberOfSeasons = 0,
  });

  final List<GenreName> genres;
  final int runtime;
  final String? status;
  final String? tagline;
  final String? homepage;
  final int budget;
  final int revenue;

  /// Solo relevante para series.
  final int numberOfSeasons;

  factory MovieDetail.fromJson(Map<String, dynamic> json) {
    final genres = _parseGenres(json);
    return MovieDetail(
      id: json['id'] as int,
      title: (json['title'] as String?) ?? '',
      mediaType: Movie.mediaTypeFromJson(json),
      overview: json['overview'] as String?,
      posterPath: json['poster_path'] as String?,
      backdropPath: json['backdrop_path'] as String?,
      voteAverage: (json['vote_average'] as num?)?.toDouble() ?? 0,
      voteCount: (json['vote_count'] as num?)?.toInt() ?? 0,
      releaseDate: json['release_date'] as String?,
      genreIds: genres.map((g) => g.id).toList(),
      genres: genres,
      runtime: (json['runtime'] as num?)?.toInt() ?? 0,
      status: json['status'] as String?,
      tagline: json['tagline'] as String?,
      homepage: json['homepage'] as String?,
      budget: (json['budget'] as num?)?.toInt() ?? 0,
      revenue: (json['revenue'] as num?)?.toInt() ?? 0,
    );
  }

  /// Detalle de una serie (endpoint /tv/{id}).
  factory MovieDetail.tvFromJson(Map<String, dynamic> json) {
    final genres = _parseGenres(json);
    final runtimes = (json['episode_run_time'] as List?) ?? const [];
    return MovieDetail(
      id: json['id'] as int,
      title: (json['name'] as String?) ?? '',
      mediaType: MediaType.tv,
      overview: json['overview'] as String?,
      posterPath: json['poster_path'] as String?,
      backdropPath: json['backdrop_path'] as String?,
      voteAverage: (json['vote_average'] as num?)?.toDouble() ?? 0,
      voteCount: (json['vote_count'] as num?)?.toInt() ?? 0,
      releaseDate: json['first_air_date'] as String?,
      genreIds: genres.map((g) => g.id).toList(),
      genres: genres,
      runtime: runtimes.whereType<num>().isEmpty
          ? 0
          : runtimes.whereType<num>().first.toInt(),
      status: json['status'] as String?,
      tagline: json['tagline'] as String?,
      homepage: json['homepage'] as String?,
      numberOfSeasons: (json['number_of_seasons'] as num?)?.toInt() ?? 0,
    );
  }

  static List<GenreName> _parseGenres(Map<String, dynamic> json) =>
      ((json['genres'] as List?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(GenreName.fromJson)
          .toList();
}

class GenreName {
  const GenreName({required this.id, required this.name});

  final int id;
  final String name;

  factory GenreName.fromJson(Map<String, dynamic> json) => GenreName(
        id: json['id'] as int,
        name: (json['name'] as String?) ?? '',
      );
}
