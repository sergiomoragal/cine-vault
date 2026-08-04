/// Configuración global de la app.
///
/// La API key de TMDB se inyecta en compilación para no subir secretos a Git.
/// Escribe tu clave en `env.json` (plantilla en `env.json.example`) y ejecuta:
///   flutter run --dart-define-from-file=env.json
class AppConfig {
  static const String appName = 'CineVault';

  /// Clave de API de TMDB (v3). Vacía si no se pasó por --dart-define.
  static const String tmdbApiKey = String.fromEnvironment('TMDB_API_KEY');

  static const String tmdbBaseUrl = 'https://api.themoviedb.org/3';
  static const String tmdbImageBaseUrl = 'https://image.tmdb.org/t/p';

  /// Topic de FCM al que se suscriben los usuarios para estrenos.
  static const String premieresTopic = 'upcoming_releases';

  /// Indica si Firebase está inicializado (requiere ficheros de configuración).
  static bool firebaseAvailable = false;

  static bool get hasTmdbApiKey => tmdbApiKey.isNotEmpty;

  /// Construye una URL de imagen de TMDB o null si falta la ruta.
  static String? imageUrl(String? path, {String size = 'w500'}) {
    if (path == null || path.isEmpty) return null;
    return '$tmdbImageBaseUrl/$size$path';
  }
}
