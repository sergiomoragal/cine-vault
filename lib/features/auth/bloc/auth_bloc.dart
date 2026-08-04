import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/app_user.dart';
import '../../../domain/repositories/user_repository.dart';

enum AuthStatus { initial, unauthenticated, authenticated, loading }

class AuthState extends Equatable {
  const AuthState({
    this.status = AuthStatus.initial,
    this.user,
    this.errorKey,
  });

  final AuthStatus status;
  final AppUser? user;
  final String? errorKey;

  bool get isAuthenticated => status == AuthStatus.authenticated;

  AuthState copyWith({AuthStatus? status, AppUser? user, String? errorKey}) =>
      AuthState(
        status: status ?? this.status,
        user: user ?? this.user,
        errorKey: errorKey,
      );

  @override
  List<Object?> get props => [status, user, errorKey];
}

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => const [];
}

class AuthUserChanged extends AuthEvent {
  const AuthUserChanged(this.user);

  final AppUser? user;

  @override
  List<Object?> get props => [user];
}

class AuthLoginRequested extends AuthEvent {
  const AuthLoginRequested({required this.email, required this.password});

  final String email;
  final String password;

  @override
  List<Object?> get props => [email, password];
}

class AuthRegisterRequested extends AuthEvent {
  const AuthRegisterRequested({
    required this.name,
    required this.username,
    required this.email,
    required this.password,
  });

  final String name;
  final String username;
  final String email;
  final String password;

  @override
  List<Object?> get props => [name, username, email, password];
}

class AuthGoogleRequested extends AuthEvent {
  const AuthGoogleRequested();
}

class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested();
}

class AuthErrorCleared extends AuthEvent {
  const AuthErrorCleared();
}

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc(this._repository) : super(const AuthState()) {
    _subscription = _repository.authStateChanges.listen(
      (user) => add(AuthUserChanged(user)),
    );

    on<AuthUserChanged>((event, emit) {
      if (event.user != null) {
        emit(AuthState(status: AuthStatus.authenticated, user: event.user));
      } else {
        emit(const AuthState(status: AuthStatus.unauthenticated));
      }
    });

    on<AuthLoginRequested>((event, emit) async {
      emit(state.copyWith(status: AuthStatus.loading, errorKey: null));
      try {
        final user = await _repository.signInWithEmailAndPassword(
          event.email,
          event.password,
        );
        if (user != null) {
          emit(AuthState(status: AuthStatus.authenticated, user: user));
        }
      } on Object catch (e) {
        emit(AuthState(
          status: AuthStatus.unauthenticated,
          errorKey: _errorKey(e),
        ));
      }
    });

    on<AuthRegisterRequested>((event, emit) async {
      emit(state.copyWith(status: AuthStatus.loading, errorKey: null));
      try {
        final user = await _repository.registerWithEmailAndPassword(
          name: event.name,
          username: event.username,
          email: event.email,
          password: event.password,
        );
        if (user != null) {
          emit(AuthState(status: AuthStatus.authenticated, user: user));
        }
      } on Object catch (e) {
        emit(AuthState(
          status: AuthStatus.unauthenticated,
          errorKey: _errorKey(e),
        ));
      }
    });

    on<AuthGoogleRequested>((event, emit) async {
      emit(state.copyWith(status: AuthStatus.loading, errorKey: null));
      try {
        final user = await _repository.signInWithGoogle();
        if (user != null) {
          emit(AuthState(status: AuthStatus.authenticated, user: user));
        } else {
          emit(state.copyWith(status: AuthStatus.unauthenticated));
        }
      } on Object catch (e) {
        emit(AuthState(
          status: AuthStatus.unauthenticated,
          errorKey: _errorKey(e),
        ));
      }
    });

    on<AuthLogoutRequested>((event, emit) async {
      await _repository.signOut();
      emit(const AuthState(status: AuthStatus.unauthenticated));
    });

    on<AuthErrorCleared>(
      (event, emit) => emit(state.copyWith(errorKey: null)),
    );
  }

  final UserRepository _repository;
  late final StreamSubscription<AppUser?> _subscription;

  String _errorKey(Object error) {
    final message = error is Exception ? error.toString() : '';
    if (message.contains('firebase_not_configured')) {
      return 'firebaseNotConfigured';
    }
    if (message.contains('email-already-in-use')) return 'emailInUse';
    if (message.contains('user-not-found') ||
        message.contains('wrong-password') ||
        message.contains('invalid-credential')) {
      return 'invalidCredentials';
    }
    if (message.contains('weak-password')) return 'weakPassword';
    if (message.contains('invalid-email')) return 'invalidEmail';
    if (message.contains('network-request-failed')) return 'networkError';
    if (message.contains('configuration-not-found') ||
        message.contains('CONFIGURATION_NOT_FOUND')) {
      return 'authNotConfigured';
    }
    return 'genericError';
  }

  @override
  Future<void> close() {
    _subscription.cancel();
    return super.close();
  }
}
