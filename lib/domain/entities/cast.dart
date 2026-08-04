import 'package:equatable/equatable.dart';

import '../../../core/config/app_config.dart';

/// Miembro del reparto (endpoint /movie/{id}/credits).
class CastMember extends Equatable {
  const CastMember({
    required this.id,
    required this.name,
    this.character,
    this.profilePath,
    this.order = 0,
  });

  final int id;
  final String name;
  final String? character;
  final String? profilePath;
  final int order;

  factory CastMember.fromJson(Map<String, dynamic> json) => CastMember(
        id: json['id'] as int,
        name: (json['name'] as String?) ?? '',
        character: json['character'] as String?,
        profilePath: json['profile_path'] as String?,
        order: (json['order'] as num?)?.toInt() ?? 0,
      );

  String? get profileUrl => AppConfig.imageUrl(profilePath, size: 'w185');

  @override
  List<Object?> get props => [id, name, character];
}
