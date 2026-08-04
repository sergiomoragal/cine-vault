import 'package:equatable/equatable.dart';

import 'media_type.dart';

/// Tipos de listas personales.
enum WatchListType { favorites, watchlist, watching, watched }

extension WatchListTypeX on WatchListType {
  String get path => name;
}

/// Elemento guardado en una lista personal.
class WatchListItem extends Equatable {
  const WatchListItem({
    required this.movieId,
    required this.title,
    this.posterPath,
    required this.addedAt,
    this.mediaType = MediaType.movie,
  });

  final int movieId;
  final String title;
  final String? posterPath;
  final DateTime addedAt;
  final MediaType mediaType;

  factory WatchListItem.fromMap(int movieId, Map<String, dynamic> map) =>
      WatchListItem(
        movieId: movieId,
        title: (map['title'] as String?) ?? '',
        posterPath: map['posterPath'] as String?,
        addedAt: (map['addedAt'] as Object?) is DateTime
            ? map['addedAt'] as DateTime
            : DateTime.now(),
        mediaType: map['mediaType'] == 'tv'
            ? MediaType.tv
            : MediaType.movie,
      );

  Map<String, dynamic> toMap() => {
        'title': title,
        'posterPath': posterPath,
        'addedAt': addedAt,
        'mediaType': mediaType.name,
      };

  @override
  List<Object?> get props => [movieId, title, mediaType];
}
