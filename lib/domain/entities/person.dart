import 'package:equatable/equatable.dart';

import '../../../core/config/app_config.dart';

/// Persona (actor/director) de TMDB.
class Person extends Equatable {
  const Person({
    required this.id,
    required this.name,
    this.biography,
    this.birthday,
    this.deathday,
    this.placeOfBirth,
    this.profilePath,
    this.knownForDepartment,
  });

  final int id;
  final String name;
  final String? biography;
  final String? birthday;
  final String? deathday;
  final String? placeOfBirth;
  final String? profilePath;
  final String? knownForDepartment;

  factory Person.fromJson(Map<String, dynamic> json) => Person(
        id: json['id'] as int,
        name: (json['name'] as String?) ?? '',
        biography: json['biography'] as String?,
        birthday: json['birthday'] as String?,
        deathday: json['deathday'] as String?,
        placeOfBirth: json['place_of_birth'] as String?,
        profilePath: json['profile_path'] as String?,
        knownForDepartment: json['known_for_department'] as String?,
      );

  String? get profileUrl => AppConfig.imageUrl(profilePath, size: 'w400');

  @override
  List<Object?> get props => [id, name];
}
