import 'package:equatable/equatable.dart';

/// Usuario autenticado de la app.
class AppUser extends Equatable {
  const AppUser({
    required this.uid,
    this.email,
    this.displayName,
    this.photoUrl,
  });

  final String uid;
  final String? email;
  final String? displayName;
  final String? photoUrl;

  String get initials {
    final name = displayName?.trim() ?? '';
    if (name.isNotEmpty) {
      final parts = name.split(RegExp(r'\s+'));
      if (parts.length >= 2) return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
      return name.substring(0, 1).toUpperCase();
    }
    final mail = email ?? '';
    if (mail.isNotEmpty) return mail.substring(0, 1).toUpperCase();
    return '?';
  }

  @override
  List<Object?> get props => [uid, email, displayName];
}
