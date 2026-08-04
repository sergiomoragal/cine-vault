import 'package:equatable/equatable.dart';

/// Perfil público de un usuario (para búsqueda y ver perfiles de otros).
class UserProfile extends Equatable {
  const UserProfile({
    required this.uid,
    this.username,
    this.displayName,
    this.email,
  });

  final String uid;
  final String? username;
  final String? displayName;
  final String? email;

  /// Nombre visible: prioriza el nombre de usuario.
  String get name {
    final u = username?.trim() ?? '';
    if (u.isNotEmpty) return u;
    final d = displayName?.trim() ?? '';
    if (d.isNotEmpty) return d;
    return 'Anónimo';
  }

  String get initials {
    final n = name;
    if (n.isEmpty) return '?';
    final parts = n.split(RegExp(r'\s+'));
    if (parts.length >= 2) return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    return n.substring(0, 1).toUpperCase();
  }

  @override
  List<Object?> get props => [uid, username, displayName, email];
}
