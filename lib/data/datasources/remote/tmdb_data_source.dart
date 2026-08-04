import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../core/config/app_config.dart';
import '../../../core/error/exceptions.dart';
import '../local/tmdb_cache.dart';

/// Cliente HTTP contra la API de TMDB con soporte de caché offline.
class TmdbDataSource {
  TmdbDataSource(this._dio, this._cache);

  final Dio _dio;
  final TmdbCache _cache;

  final Map<String, String> _headers = {
    'Authorization': 'Bearer ${AppConfig.tmdbApiKey}',
    'accept': 'application/json',
  };

  /// GET con caché. Devuelve el JSON de la respuesta.
  Future<Map<String, dynamic>> _get(
    String path, {
    Map<String, dynamic>? query,
    String? language,
    bool useCache = true,
  }) async {
    final cacheKey = _cacheKey(path, query, language);

    try {
      final response = await _dio.get<dynamic>(
        path,
        queryParameters: {
          'language': language ?? 'es-ES',
          ...?query,
        },
        options: Options(headers: _headers),
      );
      final data = response.data;
      final map = _asMap(data);
      if (useCache) {
        await _cache.put(cacheKey, jsonEncode(map));
      }
      return map;
    } on DioException catch (e) {
      final cached = await _safeCacheGet(cacheKey);
      if (cached != null) return cached;
      throw _mapDioException(e);
    } on Exception catch (e) {
      throw NetworkException(e.toString());
    }
  }

  Future<Map<String, dynamic>?> _safeCacheGet(String key) async {
    try {
      final raw = await _cache.get(key);
      if (raw == null) return null;
      return jsonDecode(raw) as Map<String, dynamic>;
    } on Exception {
      return null;
    }
  }

  String _cacheKey(String path, Map<String, dynamic>? query, String? language) {
    final q = query?.entries.map((e) => '${e.key}=${e.value}').join('&') ?? '';
    return '$path?$q&lang=${language ?? 'es-ES'}';
  }

  Map<String, dynamic> _asMap(dynamic data) {
    if (data is Map<String, dynamic>) return data;
    if (data is String) {
      final decoded = jsonDecode(data);
      if (decoded is Map<String, dynamic>) return decoded;
    }
    throw const ServerException('Respuesta inesperada de TMDB');
  }

  Never _mapDioException(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        throw NetworkException(e.toString());
      case DioExceptionType.badResponse:
        throw ServerException(e.toString());
      default:
        throw NetworkException(e.toString());
    }
  }

  // ---- Catálogo ----

  Future<List<Map<String, dynamic>>> _movieList(String path,
      {String? language}) async {
    final data = await _get(path, language: language);
    final results = data['results'] as List? ?? const [];
    return results.whereType<Map<String, dynamic>>().toList();
  }

  Future<List<Map<String, dynamic>>> nowPlaying({String? language}) =>
      _movieList('/movie/now_playing', language: language);

  Future<List<Map<String, dynamic>>> upcoming({String? language}) =>
      _movieList('/movie/upcoming', language: language);

  Future<List<Map<String, dynamic>>> popular({String? language}) =>
      _movieList('/movie/popular', language: language);

  Future<List<Map<String, dynamic>>> topRated({String? language}) =>
      _movieList('/movie/top_rated', language: language);

  Future<List<Map<String, dynamic>>> discoverByGenre(int genreId,
      {String? language}) async {
    final data = await _get(
      '/discover/movie',
      query: {'with_genres': genreId, 'sort_by': 'popularity.desc'},
      language: language,
    );
    return (data['results'] as List? ?? const [])
        .whereType<Map<String, dynamic>>()
        .toList();
  }

  Future<List<Map<String, dynamic>>> discoverTvByGenre(int genreId,
      {String? language}) async {
    final data = await _get(
      '/discover/tv',
      query: {'with_genres': genreId, 'sort_by': 'popularity.desc'},
      language: language,
    );
    return (data['results'] as List? ?? const [])
        .whereType<Map<String, dynamic>>()
        .toList();
  }

  Future<List<Map<String, dynamic>>> search(String query,
      {String? language}) async {
    final data = await _get(
      '/search/movie',
      query: {'query': query},
      language: language,
      useCache: false,
    );
    return (data['results'] as List? ?? const [])
        .whereType<Map<String, dynamic>>()
        .toList();
  }

  /// Búsqueda combinada de películas y series (endpoint /search/multi).
  Future<List<Map<String, dynamic>>> searchAll(String query,
      {String? language}) async {
    final data = await _get(
      '/search/multi',
      query: {'query': query},
      language: language,
      useCache: false,
    );
    return ((data['results'] as List?) ?? const [])
        .whereType<Map<String, dynamic>>()
        .where(
          (item) =>
              item['media_type'] == 'movie' || item['media_type'] == 'tv',
        )
        .toList();
  }

  // ---- Series ----

  Future<List<Map<String, dynamic>>> popularTv({String? language}) =>
      _movieList('/tv/popular', language: language);

  /// Series que emiten episodios hoy (carrusel destacado).
  Future<List<Map<String, dynamic>>> airingTodayTv({String? language}) =>
      _movieList('/tv/airing_today', language: language);

  /// Series con episodios en emisión esta semana ("próximos estrenos").
  Future<List<Map<String, dynamic>>> onTheAirTv({String? language}) =>
      _movieList('/tv/on_the_air', language: language);

  Future<List<Map<String, dynamic>>> topRatedTv({String? language}) =>
      _movieList('/tv/top_rated', language: language);

  Future<Map<String, dynamic>> tvDetail(int id, {String? language}) =>
      _get('/tv/$id', language: language);

  Future<List<Map<String, dynamic>>> tvCredits(int id,
      {String? language}) async {
    final data = await _get('/tv/$id/credits', language: language);
    return (data['cast'] as List? ?? const [])
        .whereType<Map<String, dynamic>>()
        .toList();
  }

  Future<List<Map<String, dynamic>>> tvVideos(int id,
      {String? language}) async {
    final data = await _get('/tv/$id/videos', language: language);
    return (data['results'] as List? ?? const [])
        .whereType<Map<String, dynamic>>()
        .toList();
  }

  Future<List<Map<String, dynamic>>> genres({String? language}) async {
    final data = await _get('/genre/movie/list', language: language);
    return (data['genres'] as List? ?? const [])
        .whereType<Map<String, dynamic>>()
        .toList();
  }

  Future<List<Map<String, dynamic>>> genresTv({String? language}) async {
    final data = await _get('/genre/tv/list', language: language);
    return (data['genres'] as List? ?? const [])
        .whereType<Map<String, dynamic>>()
        .toList();
  }

  // ---- Detalle ----

  Future<Map<String, dynamic>> movieDetail(int id, {String? language}) =>
      _get('/movie/$id', language: language);

  Future<List<Map<String, dynamic>>> credits(int id, {String? language}) async {
    final data = await _get('/movie/$id/credits', language: language);
    return (data['cast'] as List? ?? const [])
        .whereType<Map<String, dynamic>>()
        .toList();
  }

  Future<List<Map<String, dynamic>>> videos(int id, {String? language}) async {
    final data = await _get('/movie/$id/videos', language: language);
    return (data['results'] as List? ?? const [])
        .whereType<Map<String, dynamic>>()
        .toList();
  }

  // ---- Personas ----

  Future<Map<String, dynamic>> person(int id, {String? language}) =>
      _get('/person/$id', language: language);

  Future<List<Map<String, dynamic>>> personCredits(int id,
      {String? language}) async {
    final data = await _get(
      '/person/$id/movie_credits',
      language: language,
    );
    return (data['cast'] as List? ?? const [])
        .whereType<Map<String, dynamic>>()
        .toList();
  }
}
