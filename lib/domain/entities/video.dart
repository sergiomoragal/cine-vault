import 'package:equatable/equatable.dart';

/// Vídeo (tráiler) asociado a una película.
class Video extends Equatable {
  const Video({required this.key, required this.name, this.site, this.type});

  final String key;
  final String name;
  final String? site;
  final String? type;

  factory Video.fromJson(Map<String, dynamic> json) => Video(
        key: (json['key'] as String?) ?? '',
        name: (json['name'] as String?) ?? '',
        site: json['site'] as String?,
        type: json['type'] as String?,
      );

  bool get isTrailer =>
      (site == 'YouTube') && (type == 'Trailer' || type == 'Teaser');

  @override
  List<Object?> get props => [key];
}
