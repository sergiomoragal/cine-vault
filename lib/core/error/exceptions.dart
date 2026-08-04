/// Excepciones de las capas de datos.
class ServerException implements Exception {
  const ServerException([this.message]);
  final String? message;

  @override
  String toString() => message ?? 'ServerException';
}

class NetworkException implements Exception {
  const NetworkException([this.message]);
  final String? message;

  @override
  String toString() => message ?? 'NetworkException';
}

class CacheException implements Exception {
  const CacheException([this.message]);
  final String? message;

  @override
  String toString() => message ?? 'CacheException';
}

class AuthException implements Exception {
  const AuthException([this.message]);
  final String? message;

  @override
  String toString() => message ?? 'AuthException';
}
