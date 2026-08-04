import '../entities/cast.dart';
import '../entities/genre.dart';
import '../entities/movie.dart';
import '../entities/movie_detail.dart';
import '../entities/person.dart';
import '../entities/video.dart';

/// Acceso al catálogo y detalles de TMDB (con caché offline).
abstract class TmdbRepository {
  Future<List<Movie>> getNowPlaying({String? language});
  Future<List<Movie>> getUpcoming({String? language});
  Future<List<Movie>> getPopular({String? language});
  Future<List<Movie>> getTopRated({String? language});
  Future<List<Movie>> getPopularTv({String? language});
  Future<List<Movie>> getAiringTodayTv({String? language});
  Future<List<Movie>> getOnTheAirTv({String? language});
  Future<List<Movie>> getTopRatedTv({String? language});
  Future<List<Genre>> getGenres({String? language});
  Future<List<Genre>> getTvGenres({String? language});
  Future<List<Movie>> discoverByGenre(int genreId, {String? language});
  Future<List<Movie>> discoverByTvGenre(int genreId, {String? language});
  Future<List<Movie>> searchMovies(String query, {String? language});
  Future<List<Movie>> searchAll(String query, {String? language});

  Future<MovieDetail> getMovieDetail(int id, {String? language});
  Future<List<CastMember>> getMovieCredits(int id, {String? language});
  Future<List<Video>> getMovieVideos(int id, {String? language});

  Future<MovieDetail> getTvDetail(int id, {String? language});
  Future<List<CastMember>> getTvCredits(int id, {String? language});
  Future<List<Video>> getTvVideos(int id, {String? language});

  Future<Person> getPerson(int id, {String? language});
  Future<List<Movie>> getPersonCredits(int id, {String? language});
}
