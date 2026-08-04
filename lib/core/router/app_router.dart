import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/actor/presentation/actor_screen.dart';
import '../../features/auth/bloc/auth_bloc.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/register_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/lists/presentation/lists_screen.dart';
import '../../features/movie_detail/presentation/movie_detail_screen.dart';
import '../../features/profile/presentation/my_profile_screen.dart';
import '../../features/profile/presentation/user_profile_screen.dart';
import '../../features/profile/presentation/user_search_screen.dart';
import '../../features/search/presentation/genre_screen.dart';
import '../../features/search/presentation/search_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/shell/main_shell.dart';
import '../../features/splash/splash_screen.dart';
import '../../domain/entities/media_type.dart';
import '../di/injector.dart';

final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

/// Notifica a GoRouter cuando cambia el estado de autenticación para que
/// reevalúe el redirect (p. ej. al cerrar sesión, volver a /login).
class _AuthListenable extends ChangeNotifier {
  _AuthListenable() {
    _subscription = sl<AuthBloc>().stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

final _authListenable = _AuthListenable();

GoRouter createRouter() {
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    refreshListenable: _authListenable,
    initialLocation: '/splash',
    redirect: (context, state) {
      final auth = sl<AuthBloc>().state;
      final loggedIn = auth.isAuthenticated;
      final path = state.matchedLocation;
      const authRoutes = {'/splash', '/login', '/register'};
      final atAuth = authRoutes.contains(path);

      if (auth.status == AuthStatus.initial) {
        return path == '/splash' ? null : '/splash';
      }
      if (!loggedIn && !atAuth) return '/login';
      if (loggedIn && atAuth) return '/shell/home';
      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            MainShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/shell/home',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/shell/lists',
                builder: (context, state) => const ListsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/shell/profile',
                builder: (context, state) => const MyProfileScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/settings',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: '/search',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const SearchScreen(),
      ),
      GoRoute(
        path: '/user-search',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const UserSearchScreen(),
      ),
      GoRoute(
        path: '/user/:uid',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => UserProfileScreen(
          uid: state.pathParameters['uid']!,
        ),
      ),
      GoRoute(
        path: '/movie/:id',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => MovieDetailScreen(
          movieId: int.parse(state.pathParameters['id']!),
          mediaType: MediaType.movie,
        ),
      ),
      GoRoute(
        path: '/tv/:id',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => MovieDetailScreen(
          movieId: int.parse(state.pathParameters['id']!),
          mediaType: MediaType.tv,
        ),
      ),
      GoRoute(
        path: '/actor/:id',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => ActorScreen(
          personId: int.parse(state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/genre/:id',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => GenreScreen(
          genreId: int.parse(state.pathParameters['id']!),
          genreName: state.extra as String?,
        ),
      ),
      GoRoute(
        path: '/genre/tv/:id',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => GenreScreen(
          genreId: int.parse(state.pathParameters['id']!),
          genreName: state.extra as String?,
          mediaType: MediaType.tv,
        ),
      ),
    ],
  );
}
