import 'package:equatable/equatable.dart';

/// Estadísticas agregadas de una película calculadas con los votos de usuarios.
class MovieStats extends Equatable {
  const MovieStats({this.averageRating = 0, this.ratingsCount = 0});

  final double averageRating;
  final int ratingsCount;

  bool get hasRatings => ratingsCount > 0;

  @override
  List<Object?> get props => [averageRating, ratingsCount];
}
