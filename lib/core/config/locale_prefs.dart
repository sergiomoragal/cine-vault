/// Idioma actual (es/en) compartido de forma global y barata.
///
/// Lo actualiza `SettingsBloc` cuando cambia el idioma y lo leen los
/// repositorios para pedir datos localizados a TMDB.
class LocalePrefs {
  static String language = 'es';

  static String get tmdbLanguage => language == 'es' ? 'es-ES' : 'en-US';
}
