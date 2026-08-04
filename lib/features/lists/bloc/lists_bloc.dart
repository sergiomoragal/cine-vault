import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/app_user.dart';
import '../../../domain/entities/media_type.dart';
import '../../../domain/entities/watch_list_item.dart';
import '../../../domain/repositories/user_repository.dart';

class ListsState extends Equatable {
  const ListsState({
    this.status = ListsStatus.initial,
    this.favorites = const [],
    this.watchlist = const [],
    this.watching = const [],
    this.watched = const [],
    this.errorKey,
  });

  final ListsStatus status;
  final List<WatchListItem> favorites;
  final List<WatchListItem> watchlist;
  final List<WatchListItem> watching;
  final List<WatchListItem> watched;
  final String? errorKey;

  List<WatchListItem> itemsFor(WatchListType type) {
    switch (type) {
      case WatchListType.favorites:
        return favorites;
      case WatchListType.watchlist:
        return watchlist;
      case WatchListType.watching:
        return watching;
      case WatchListType.watched:
        return watched;
    }
  }

  ListsState copyWith({
    ListsStatus? status,
    List<WatchListItem>? favorites,
    List<WatchListItem>? watchlist,
    List<WatchListItem>? watching,
    List<WatchListItem>? watched,
    String? errorKey,
  }) =>
      ListsState(
        status: status ?? this.status,
        favorites: favorites ?? this.favorites,
        watchlist: watchlist ?? this.watchlist,
        watching: watching ?? this.watching,
        watched: watched ?? this.watched,
        errorKey: errorKey,
      );

  @override
  List<Object?> get props => [
        status,
        favorites,
        watchlist,
        watching,
        watched,
        errorKey,
      ];
}

enum ListsStatus { initial, loading, loaded }

abstract class ListsEvent extends Equatable {
  const ListsEvent();

  @override
  List<Object?> get props => const [];
}

class ListsLoadRequested extends ListsEvent {
  const ListsLoadRequested();
}

class ListsItemRemoved extends ListsEvent {
  const ListsItemRemoved(
    this.type,
    this.movieId, {
    this.mediaType = MediaType.movie,
  });

  final WatchListType type;
  final int movieId;
  final MediaType mediaType;

  @override
  List<Object?> get props => [type, movieId, mediaType];
}

class _ListUpdated extends ListsEvent {
  const _ListUpdated(this.type, this.items);

  final WatchListType type;
  final List<WatchListItem> items;

  @override
  List<Object?> get props => [type, items];
}

class ListsBloc extends Bloc<ListsEvent, ListsState> {
  ListsBloc(this._repository) : super(const ListsState()) {
    on<ListsLoadRequested>(_onLoad);
    on<ListsItemRemoved>(_onRemove);
    on<_ListUpdated>(
      (event, emit) => emit(_withList(event.type, event.items)),
    );
    _authSub = _repository.authStateChanges.listen((_) {
      add(const ListsLoadRequested());
    });
  }

  final UserRepository _repository;
  late final StreamSubscription<AppUser?> _authSub;

  final Map<WatchListType, StreamSubscription<List<WatchListItem>>> _subs = {};

  Future<void> _onLoad(
    ListsLoadRequested event,
    Emitter<ListsState> emit,
  ) async {
    emit(state.copyWith(status: ListsStatus.loading));
    await _cancelSubs();
    for (final type in WatchListType.values) {
      _subs[type] = _repository.watchList(type).listen(
            (items) => add(_ListUpdated(type, items)),
            onError: (_) {},
          );
    }
    emit(state.copyWith(status: ListsStatus.loaded));
  }

  ListsState _withList(WatchListType type, List<WatchListItem> items) {
    switch (type) {
      case WatchListType.favorites:
        return state.copyWith(favorites: items);
      case WatchListType.watchlist:
        return state.copyWith(watchlist: items);
      case WatchListType.watching:
        return state.copyWith(watching: items);
      case WatchListType.watched:
        return state.copyWith(watched: items);
    }
  }

  Future<void> _onRemove(
    ListsItemRemoved event,
    Emitter<ListsState> emit,
  ) async {
    final current = state.itemsFor(event.type)
        .where(
          (item) =>
              item.mediaType != event.mediaType ||
              item.movieId != event.movieId,
        )
        .toList();
    emit(_withList(event.type, current));
    try {
      await _repository.removeFromList(
        event.mediaType,
        event.type,
        event.movieId,
      );
    } on Object {
      add(const ListsLoadRequested());
    }
  }

  Future<void> _cancelSubs() async {
    for (final sub in _subs.values) {
      await sub.cancel();
    }
    _subs.clear();
  }

  @override
  Future<void> close() {
    _authSub.cancel();
    _cancelSubs();
    return super.close();
  }
}
