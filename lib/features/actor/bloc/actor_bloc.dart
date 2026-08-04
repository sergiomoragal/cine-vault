import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/config/locale_prefs.dart';
import '../../../domain/entities/movie.dart';
import '../../../domain/entities/person.dart';
import '../../../domain/repositories/tmdb_repository.dart';

class ActorState extends Equatable {
  const ActorState({
    this.status = ActorStatus.initial,
    this.person,
    this.filmography = const [],
    this.errorKey,
  });

  final ActorStatus status;
  final Person? person;
  final List<Movie> filmography;
  final String? errorKey;

  ActorState copyWith({
    ActorStatus? status,
    Person? person,
    List<Movie>? filmography,
    String? errorKey,
  }) =>
      ActorState(
        status: status ?? this.status,
        person: person ?? this.person,
        filmography: filmography ?? this.filmography,
        errorKey: errorKey,
      );

  @override
  List<Object?> get props => [status, person, filmography, errorKey];
}

enum ActorStatus { initial, loading, loaded, error }

abstract class ActorEvent extends Equatable {
  const ActorEvent();

  @override
  List<Object?> get props => const [];
}

class ActorLoadRequested extends ActorEvent {
  const ActorLoadRequested(this.personId);

  final int personId;

  @override
  List<Object?> get props => [personId];
}

class ActorBloc extends Bloc<ActorEvent, ActorState> {
  ActorBloc(this._repository) : super(const ActorState()) {
    on<ActorLoadRequested>(_onLoad);
  }

  final TmdbRepository _repository;

  Future<void> _onLoad(
    ActorLoadRequested event,
    Emitter<ActorState> emit,
  ) async {
    emit(state.copyWith(status: ActorStatus.loading));
    final language = LocalePrefs.tmdbLanguage;
    try {
      final results = await Future.wait([
        _repository.getPerson(event.personId, language: language),
        _repository.getPersonCredits(event.personId, language: language),
      ]);
      emit(state.copyWith(
        status: ActorStatus.loaded,
        person: results[0] as Person,
        filmography: results[1] as List<Movie>,
      ));
    } on Object {
      emit(state.copyWith(status: ActorStatus.error, errorKey: 'genericError'));
    }
  }
}
