import '../../core/error/failures.dart';
import '../../domain/entities/cast.dart';
import '../../domain/entities/genre.dart';
import '../../domain/entities/movie.dart';
import '../../domain/entities/movie_detail.dart';
import '../../domain/entities/person.dart';
import '../../domain/entities/video.dart';
import '../../domain/repositories/tmdb_repository.dart';
import '../datasources/remote/tmdb_data_source.dart';

class TmdbRepositoryImpl implements TmdbRepository {
  TmdbRepositoryImpl(this._dataSource);

  final TmdbDataSource _dataSource;

  Failure _map(Object e) {
    if (e is Failure) return e;
    if (e is Exception) return NetworkFailure(message: e.toString());
    return const ServerFailure();
  }

  List<Movie> _movies(List<Map<String, dynamic>> items) =>
      items.map(Movie.fromJson).toList();

  @override
  Future<List<Movie>> getNowPlaying({String? language}) async {
    try {
      return _movies(await _dataSource.nowPlaying(language: language));
    } catch (e) {
      throw _map(e);
    }
  }

  @override
  Future<List<Movie>> getUpcoming({String? language}) async {
    try {
      return _movies(await _dataSource.upcoming(language: language));
    } catch (e) {
      throw _map(e);
    }
  }

  @override
  Future<List<Movie>> getPopular({String? language}) async {
    try {
      return _movies(await _dataSource.popular(language: language));
    } catch (e) {
      throw _map(e);
    }
  }

  @override
  Future<List<Movie>> getTopRated({String? language}) async {
    try {
      return _movies(await _dataSource.topRated(language: language));
    } catch (e) {
      throw _map(e);
    }
  }

  @override
  Future<List<Genre>> getGenres({String? language}) async {
    try {
      final items = await _dataSource.genres(language: language);
      return items.map(Genre.fromJson).toList();
    } catch (e) {
      throw _map(e);
    }
  }

  @override
  Future<List<Genre>> getTvGenres({String? language}) async {
    try {
      final items = await _dataSource.genresTv(language: language);
      return items.map(Genre.fromJson).toList();
    } catch (e) {
      throw _map(e);
    }
  }

  @override
  Future<List<Movie>> discoverByGenre(int genreId, {String? language}) async {
    try {
      final items = await _dataSource.discoverByGenre(genreId, language: language);
      return _movies(items);
    } catch (e) {
      throw _map(e);
    }
  }

  @override
  Future<List<Movie>> discoverByTvGenre(int genreId,
      {String? language}) async {
    try {
      final items = await _dataSource.discoverTvByGenre(
        genreId,
        language: language,
      );
      return items.map(Movie.tvFromJson).toList();
    } catch (e) {
      throw _map(e);
    }
  }

  @override
  Future<List<Movie>> searchMovies(String query, {String? language}) async {
    try {
      final items = await _dataSource.search(query, language: language);
      return _movies(items);
    } catch (e) {
      throw _map(e);
    }
  }

  @override
  Future<List<Movie>> searchAll(String query, {String? language}) async {
    try {
      final items = await _dataSource.searchAll(query, language: language);
      return _movies(items);
    } catch (e) {
      throw _map(e);
    }
  }

  @override
  Future<List<Movie>> getPopularTv({String? language}) async {
    try {
      final items = await _dataSource.popularTv(language: language);
      return items.map(Movie.tvFromJson).toList();
    } catch (e) {
      throw _map(e);
    }
  }

  @override
  Future<List<Movie>> getAiringTodayTv({String? language}) async {
    try {
      final items = await _dataSource.airingTodayTv(language: language);
      return items.map(Movie.tvFromJson).toList();
    } catch (e) {
      throw _map(e);
    }
  }

  @override
  Future<List<Movie>> getOnTheAirTv({String? language}) async {
    try {
      final items = await _dataSource.onTheAirTv(language: language);
      return items.map(Movie.tvFromJson).toList();
    } catch (e) {
      throw _map(e);
    }
  }

  @override
  Future<List<Movie>> getTopRatedTv({String? language}) async {
    try {
      final items = await _dataSource.topRatedTv(language: language);
      return items.map(Movie.tvFromJson).toList();
    } catch (e) {
      throw _map(e);
    }
  }

  @override
  Future<MovieDetail> getTvDetail(int id, {String? language}) async {
    try {
      final data = await _dataSource.tvDetail(id, language: language);
      return MovieDetail.tvFromJson(data);
    } catch (e) {
      throw _map(e);
    }
  }

  @override
  Future<List<CastMember>> getTvCredits(int id, {String? language}) async {
    try {
      final items = await _dataSource.tvCredits(id, language: language);
      return items.map(CastMember.fromJson).toList()
        ..sort((a, b) => a.order.compareTo(b.order));
    } catch (e) {
      throw _map(e);
    }
  }

  @override
  Future<List<Video>> getTvVideos(int id, {String? language}) async {
    try {
      final items = await _dataSource.tvVideos(id, language: language);
      return items.map(Video.fromJson).toList();
    } catch (e) {
      throw _map(e);
    }
  }

  @override
  Future<MovieDetail> getMovieDetail(int id, {String? language}) async {
    try {
      final data = await _dataSource.movieDetail(id, language: language);
      return MovieDetail.fromJson(data);
    } catch (e) {
      throw _map(e);
    }
  }

  @override
  Future<List<CastMember>> getMovieCredits(int id, {String? language}) async {
    try {
      final items = await _dataSource.credits(id, language: language);
      return items.map(CastMember.fromJson).toList()
        ..sort((a, b) => a.order.compareTo(b.order));
    } catch (e) {
      throw _map(e);
    }
  }

  @override
  Future<List<Video>> getMovieVideos(int id, {String? language}) async {
    try {
      final items = await _dataSource.videos(id, language: language);
      return items.map(Video.fromJson).toList();
    } catch (e) {
      throw _map(e);
    }
  }

  @override
  Future<Person> getPerson(int id, {String? language}) async {
    try {
      final data = await _dataSource.person(id, language: language);
      return Person.fromJson(data);
    } catch (e) {
      throw _map(e);
    }
  }

  @override
  Future<List<Movie>> getPersonCredits(int id, {String? language}) async {
    try {
      final items = await _dataSource.personCredits(id, language: language);
      return _movies(items);
    } catch (e) {
      throw _map(e);
    }
  }
}
