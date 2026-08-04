import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movie_app/core/l10n/app_localizations.dart';
import 'package:movie_app/domain/entities/media_type.dart';
import 'package:movie_app/domain/entities/movie.dart';
import 'package:movie_app/domain/entities/movie_detail.dart';

void main() {
  group('AppLocalizations', () {
    test('soporta español e inglés', () {
      final es = AppLocalizations(const Locale('es'));
      final en = AppLocalizations(const Locale('en'));

      expect(es.t('retry'), 'Reintentar');
      expect(en.t('retry'), 'Retry');
      expect(es.exploreTab, 'Explorar');
      expect(en.exploreTab, 'Explore');
    });

    test('devuelve la clave si no existe', () {
      final es = AppLocalizations(const Locale('es'));
      expect(es.t('claveInexistente'), 'claveInexistente');
    });

    test('interpola contadores', () {
      final es = AppLocalizations(const Locale('es'));
      expect(es.ratingsCountText(120), '120 puntuaciones');
    });
  });

  group('Movie.fromJson', () {
    test('parsea campos básicos', () {
      final movie = Movie.fromJson({
        'id': 1,
        'title': 'Dune: Part Two',
        'overview': 'Una sinopsis',
        'poster_path': '/abc.jpg',
        'vote_average': 8.5,
        'vote_count': 1000,
        'release_date': '2024-03-01',
        'genre_ids': [12, 18],
      });

      expect(movie.id, 1);
      expect(movie.title, 'Dune: Part Two');
      expect(movie.voteAverage, 8.5);
      expect(movie.genreIds, [12, 18]);
      expect(movie.posterUrl, isNotNull);
      expect(movie.posterUrl, contains('/abc.jpg'));
    });

    test('maneja valores ausentes', () {
      final movie = Movie.fromJson({'id': 2, 'name': 'Sin título'});
      expect(movie.title, 'Sin título');
      expect(movie.voteAverage, 0);
      expect(movie.overview, isNull);
    });
  });

  group('MovieDetail.fromJson', () {
    test('parsea géneros y duración', () {
      final detail = MovieDetail.fromJson({
        'id': 3,
        'title': 'Oppenheimer',
        'genres': [
          {'id': 18, 'name': 'Drama'},
          {'id': 36, 'name': 'History'},
        ],
        'runtime': 180,
        'status': 'Released',
        'tagline': 'The world will never be the same.',
      });

      expect(detail.genres.length, 2);
      expect(detail.runtime, 180);
      expect(detail.tagline, isNotEmpty);
    });
  });

  group('Series', () {
    test('tvFromJson parsea campos de TV y mediaType', () {
      final show = Movie.tvFromJson({
        'id': 1399,
        'name': 'Game of Thrones',
        'first_air_date': '2011-04-17',
        'vote_average': 8.4,
      });

      expect(show.title, 'Game of Thrones');
      expect(show.mediaType, MediaType.tv);
      expect(show.isTv, isTrue);
    });

    test('searchAll mezcla películas y series por media_type', () {
      final movie = Movie.fromJson({
        'id': 1,
        'media_type': 'movie',
        'title': 'Dune',
      });
      final tv = Movie.fromJson({
        'id': 2,
        'media_type': 'tv',
        'name': 'The Bear',
      });

      expect(movie.mediaType, MediaType.movie);
      expect(tv.mediaType, MediaType.tv);
    });

    test('MovieDetail.tvFromJson parsea temporadas', () {
      final detail = MovieDetail.tvFromJson({
        'id': 94997,
        'name': 'House of the Dragon',
        'number_of_seasons': 2,
        'episode_run_time': [54],
        'first_air_date': '2022-08-21',
      });

      expect(detail.title, 'House of the Dragon');
      expect(detail.numberOfSeasons, 2);
      expect(detail.runtime, 54);
      expect(detail.mediaType, MediaType.tv);
    });

    test('MediaRef separa claves de Firestore por tipo', () {
      const movie = MediaRef(MediaType.movie, 42);
      const tv = MediaRef(MediaType.tv, 42);

      expect(movie.key, '42');
      expect(tv.key, 'tv_42');
      expect(parseMediaKey('42').type, MediaType.movie);
      expect(parseMediaKey('tv_42').type, MediaType.tv);
      expect(parseMediaKey('tv_42').id, 42);
    });
  });
}
