import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/auth/bloc/auth_bloc.dart';
import '../../features/home/bloc/catalog_bloc.dart';
import '../../features/lists/bloc/lists_bloc.dart';
import '../../features/movie_detail/bloc/movie_detail_bloc.dart';
import '../../features/profile/bloc/user_profile_bloc.dart';
import '../../features/profile/bloc/user_search_bloc.dart';
import '../../features/search/bloc/search_bloc.dart';
import '../../features/settings/bloc/settings_bloc.dart';
import '../../features/actor/bloc/actor_bloc.dart';
import '../config/app_config.dart';
import '../services/notification_service.dart';
import '../../data/datasources/local/tmdb_cache.dart';
import '../../data/datasources/remote/firestore_data_source.dart';
import '../../data/datasources/remote/tmdb_data_source.dart';
import '../../data/repositories/settings_repository_impl.dart';
import '../../data/repositories/tmdb_repository_impl.dart';
import '../../data/repositories/user_repository_impl.dart';
import '../../domain/repositories/settings_repository.dart';
import '../../domain/repositories/tmdb_repository.dart';
import '../../domain/repositories/user_repository.dart';

final GetIt sl = GetIt.instance;

Future<void> initDependencies() async {
  final prefs = await SharedPreferences.getInstance();
  sl.registerLazySingleton<SharedPreferences>(() => prefs);

  // Red
  sl.registerLazySingleton<Dio>(() => Dio(
        BaseOptions(
          baseUrl: AppConfig.tmdbBaseUrl,
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 15),
        ),
      ));
  sl.registerLazySingleton<TmdbCache>(() => TmdbCache.instance);

  // Datasources
  sl.registerLazySingleton<TmdbDataSource>(() => TmdbDataSource(
        sl(),
        sl(),
      ));
  sl.registerLazySingleton<FirestoreDataSource>(() => FirestoreDataSource());

  // Repositorios
  sl.registerLazySingleton<TmdbRepository>(() => TmdbRepositoryImpl(sl()));
  sl.registerLazySingleton<UserRepository>(() => UserRepositoryImpl(sl()));
  sl.registerLazySingleton<SettingsRepository>(
      () => SettingsRepositoryImpl(sl()));

  // Servicios
  sl.registerLazySingleton<NotificationService>(() => NotificationService());

  // Blocs de ámbito global
  sl.registerLazySingleton<SettingsBloc>(
      () => SettingsBloc(sl(), sl())..add(SettingsLoadRequested()));
  sl.registerLazySingleton<AuthBloc>(() => AuthBloc(sl()));
  sl.registerLazySingleton<ListsBloc>(() => ListsBloc(sl()));

  // Blocs por pantalla (factory para que cada pantalla tenga su instancia)
  sl.registerFactory<CatalogBloc>(() => CatalogBloc(sl()));
  sl.registerFactory<SearchBloc>(() => SearchBloc(sl()));
  sl.registerFactory<MovieDetailBloc>(() => MovieDetailBloc(sl(), sl()));
  sl.registerFactory<ActorBloc>(() => ActorBloc(sl()));
  sl.registerFactory<UserProfileBloc>(() => UserProfileBloc(sl()));
  sl.registerFactory<UserSearchBloc>(() => UserSearchBloc(sl()));
}
