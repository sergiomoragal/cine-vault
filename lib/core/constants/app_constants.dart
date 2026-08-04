/// Constantes globales de la aplicación.
class AppConstants {
  AppConstants._();

  static const Duration searchDebounce = Duration(milliseconds: 400);
  static const int pageSize = 20;
  static const double minRating = 0;
  static const double maxRating = 10;

  static const String settingsBox = 'settings';
  static const String keyThemeMode = 'theme_mode';
  static const String keyLocale = 'locale';
  static const String keyNotifications = 'notifications_enabled';
}
