/// Errores de dominio. Las capas de UI los consumen para mostrar mensajes.
sealed class Failure implements Exception {
  const Failure({this.message});

  final String? message;

  @override
  String toString() => '$runtimeType: ${message ?? 'unknown'}';
}

class ServerFailure extends Failure {
  const ServerFailure({super.message = 'server_error'});
}

class NetworkFailure extends Failure {
  const NetworkFailure({super.message = 'network_error'});
}

class CacheFailure extends Failure {
  const CacheFailure({super.message = 'cache_error'});
}

class AuthFailure extends Failure {
  const AuthFailure({super.message});
}

class FirebaseUnavailableFailure extends Failure {
  const FirebaseUnavailableFailure({super.message = 'firebase_not_configured'});
}
