import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/user_profile.dart';
import '../../../domain/repositories/user_repository.dart';

enum UserSearchStatus { idle, loading, loaded, error }

class UserSearchState extends Equatable {
  const UserSearchState({
    this.status = UserSearchStatus.idle,
    this.query = '',
    this.results = const [],
    this.errorKey,
  });

  final UserSearchStatus status;
  final String query;
  final List<UserProfile> results;
  final String? errorKey;

  UserSearchState copyWith({
    UserSearchStatus? status,
    String? query,
    List<UserProfile>? results,
    String? errorKey,
  }) =>
      UserSearchState(
        status: status ?? this.status,
        query: query ?? this.query,
        results: results ?? this.results,
        errorKey: errorKey,
      );

  @override
  List<Object?> get props => [status, query, results, errorKey];
}

abstract class UserSearchEvent extends Equatable {
  const UserSearchEvent();

  @override
  List<Object?> get props => const [];
}

class UserQueryChanged extends UserSearchEvent {
  const UserQueryChanged(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

class UserQuerySubmit extends UserSearchEvent {
  const UserQuerySubmit(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

class UserSearchCleared extends UserSearchEvent {
  const UserSearchCleared();
}

class UserSearchBloc extends Bloc<UserSearchEvent, UserSearchState> {
  UserSearchBloc(this._repository) : super(const UserSearchState()) {
    on<UserQueryChanged>((event, emit) => _onQueryChanged(event, emit));
    on<UserQuerySubmit>((event, emit) => _onQuerySubmit(event, emit));
    on<UserSearchCleared>((event, emit) => emit(const UserSearchState()));
  }

  final UserRepository _repository;
  Timer? _debounce;

  Future<void> _onQueryChanged(
    UserQueryChanged event,
    Emitter<UserSearchState> emit,
  ) async {
    final query = event.query.trim();
    _debounce?.cancel();
    if (query.isEmpty) {
      emit(const UserSearchState());
      return;
    }
    emit(state.copyWith(status: UserSearchStatus.loading, query: query));
    _debounce = Timer(const Duration(milliseconds: 400), () {
      add(UserQuerySubmit(query));
    });
  }

  Future<void> _onQuerySubmit(
    UserQuerySubmit event,
    Emitter<UserSearchState> emit,
  ) async {
    try {
      final results = await _repository.searchUsers(event.query);
      if (state.query != event.query) return;
      emit(state.copyWith(status: UserSearchStatus.loaded, results: results));
    } on Object catch (e) {
      if (state.query != event.query) return;
      emit(state.copyWith(
        status: UserSearchStatus.error,
        errorKey: _errorKey(e),
      ));
    }
  }

  String _errorKey(Object e) {
    if (e.toString().contains('firebase_not_configured')) {
      return 'firebaseNotConfigured';
    }
    if (e.toString().contains('permission-denied')) {
      return 'rulesNotDeployed';
    }
    return 'genericError';
  }

  @override
  Future<void> close() {
    _debounce?.cancel();
    return super.close();
  }
}
