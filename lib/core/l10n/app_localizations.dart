import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Localización manual (sin codegen) con soporte en/es.
///
/// Uso: `context.l10n.someKey`.
class AppLocalizations {
  AppLocalizations(this.locale);

  final Locale locale;

  static const Locale enLocale = Locale('en');
  static const Locale esLocale = Locale('es');
  static const List<Locale> supportedLocales = [enLocale, esLocale];

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static AppLocalizations of(BuildContext context) =>
      Localizations.of<AppLocalizations>(context, AppLocalizations)!;

  static const _catalog = <String, Map<String, String>>{
    // ---- Común ----
    'appTitle': {'en': 'CineVault', 'es': 'CineVault'},
    'retry': {'en': 'Retry', 'es': 'Reintentar'},
    'seeAll': {'en': 'See all', 'es': 'Ver todo'},
    'cancel': {'en': 'Cancel', 'es': 'Cancelar'},
    'save': {'en': 'Save', 'es': 'Guardar'},
    'delete': {'en': 'Delete', 'es': 'Eliminar'},
    'deleteReviewConfirm': {
      'en': 'Delete this review?',
      'es': '¿Eliminar esta reseña?',
    },
    'close': {'en': 'Close', 'es': 'Cerrar'},
    'loading': {'en': 'Loading…', 'es': 'Cargando…'},
    'genericError': {'en': 'Something went wrong.', 'es': 'Algo salió mal.'},
    'offlineTitle': {'en': 'You are offline', 'es': 'Sin conexión'},
    'offlineMessage': {
      'en': 'Showing cached content.',
      'es': 'Mostrando contenido guardado.',
    },
    'serverError': {
      'en': 'The server returned an error.',
      'es': 'El servidor devolvió un error.',
    },
    'networkError': {
      'en': 'Check your internet connection.',
      'es': 'Comprueba tu conexión a internet.',
    },
    'firebaseNotConfigured': {
      'en': 'Firebase is not configured. Follow SETUP.md to enable sync.',
      'es': 'Firebase no está configurado. Sigue SETUP.md para activar la sincronización.',
    },
    'rulesNotDeployed': {
      'en': 'Firestore rules are not published yet. Run "firebase deploy --only firestore" (see SETUP.md).',
      'es': 'Las reglas de Firestore no están publicadas todavía. Ejecuta "firebase deploy --only firestore" (ver SETUP.md).',
    },

    // ---- Auth ----
    'welcomeBack': {'en': 'Welcome back', 'es': 'Bienvenido de nuevo'},
    'createAccountTitle': {'en': 'Create account', 'es': 'Crear cuenta'},
    'appTagline': {
      'en': 'Your personal cinema companion.',
      'es': 'Tu compañero de cine personal.',
    },
    'email': {'en': 'Email', 'es': 'Correo electrónico'},
    'password': {'en': 'Password', 'es': 'Contraseña'},
    'name': {'en': 'Name', 'es': 'Nombre'},
    'nameHint': {'en': 'How should we call you?', 'es': '¿Cómo te llamamos?'},
    'username': {'en': 'Username', 'es': 'Nombre de usuario'},
    'usernameHint': {
      'en': 'A unique name to find you',
      'es': 'Un nombre único para encontrarte',
    },
    'usernameRequired': {
      'en': 'Enter your username.',
      'es': 'Introduce tu nombre de usuario.',
    },
    'login': {'en': 'Sign in', 'es': 'Iniciar sesión'},
    'register': {'en': 'Register', 'es': 'Registrarse'},
    'signInWithGoogle': {
      'en': 'Continue with Google',
      'es': 'Continuar con Google',
    },
    'noAccount': {'en': "Don't have an account?", 'es': '¿No tienes cuenta?'},
    'hasAccount': {'en': 'Already have an account?', 'es': '¿Ya tienes cuenta?'},
    'createOne': {'en': 'Create one', 'es': 'Créala'},
    'signInHere': {'en': 'Sign in', 'es': 'Inicia sesión'},
    'logout': {'en': 'Log out', 'es': 'Cerrar sesión'},
    'logoutConfirmTitle': {'en': 'Log out?', 'es': '¿Cerrar sesión?'},
    'logoutConfirmMessage': {
      'en': 'Your lists will remain saved in your account.',
      'es': 'Tus listas se mantendrán guardadas en tu cuenta.',
    },
    'invalidEmail': {'en': 'Enter a valid email.', 'es': 'Introduce un email válido.'},
    'authNotConfigured': {
      'en': 'Sign-in is not enabled. Enable Email/Password in Firebase Console → Authentication → Sign-in method.',
      'es': 'El inicio de sesión no está activado. Activa Email/Password en Firebase Console → Authentication → Sign-in method.',
    },
    'passwordTooShort': {
      'en': 'Password must be at least 6 characters.',
      'es': 'La contraseña debe tener al menos 6 caracteres.',
    },
    'nameRequired': {'en': 'Enter your name.', 'es': 'Introduce tu nombre.'},
    'emailInUse': {
      'en': 'That email is already registered.',
      'es': 'Ese correo ya está registrado.',
    },
    'invalidCredentials': {
      'en': 'Incorrect email or password.',
      'es': 'Correo o contraseña incorrectos.',
    },
    'weakPassword': {
      'en': 'Password is too weak.',
      'es': 'La contraseña es demasiado débil.',
    },

    // ---- Tabs ----
    'exploreTab': {'en': 'Explore', 'es': 'Explorar'},
    'searchTab': {'en': 'Search', 'es': 'Buscar'},
    'listsTab': {'en': 'My lists', 'es': 'Mis listas'},
    'settingsTab': {'en': 'Settings', 'es': 'Ajustes'},

    // ---- Home ----
    'helloUser': {'en': 'Hi', 'es': 'Hola'},
    'nowPlaying': {'en': 'Now playing', 'es': 'En cartelera'},
    'upcoming': {'en': 'Upcoming releases', 'es': 'Próximos estrenos'},
    'popular': {'en': 'Popular', 'es': 'Populares'},
    'topRated': {'en': 'Top rated', 'es': 'Mejor valoradas'},
    'moviesTab': {'en': 'Movies', 'es': 'Películas'},
    'seriesTab': {'en': 'Series', 'es': 'Series'},
    'airingToday': {'en': 'On the air', 'es': 'En emisión'},
    'currentSeries': {'en': 'Currently airing', 'es': 'Series de actualidad'},
    'seasonsCount': {'en': '{count} seasons', 'es': '{count} temporadas'},
    'browseByGenre': {'en': 'Browse by genre', 'es': 'Explorar por género'},

    // ---- Search ----
    'searchHint': {
      'en': 'Search movies, actors…',
      'es': 'Busca películas, actores…',
    },
    'noResults': {'en': 'No results found.', 'es': 'No se encontraron resultados.'},
    'searchUsers': {'en': 'Search users', 'es': 'Buscar usuarios'},
    'searchUsersHint': {
      'en': 'Find a user by username…',
      'es': 'Busca a un usuario por su nombre de usuario…',
    },
    'searchUsersPrompt': {
      'en': 'Search by username to view their profile.',
      'es': 'Busca por nombre de usuario para ver su perfil.',
    },
    'editUsername': {
      'en': 'Change username',
      'es': 'Cambiar nombre de usuario',
    },
    'usernameSaved': {
      'en': 'Username updated.',
      'es': 'Nombre de usuario actualizado.',
    },
    'follow': {'en': 'Follow', 'es': 'Seguir'},
    'unfollow': {'en': 'Following', 'es': 'Siguiendo'},
    'followers': {'en': 'Followers', 'es': 'Seguidores'},
    'following': {'en': 'Following', 'es': 'Siguiendo'},
    'noFollowers': {
      'en': 'No followers yet.',
      'es': 'Aún no tiene seguidores.',
    },
    'noFollowing': {
      'en': 'Not following anyone yet.',
      'es': 'Aún no sigue a nadie.',
    },
    'searchSuggest': {
      'en': 'Search for a movie or tap a genre.',
      'es': 'Busca una película o toca un género.',
    },

    // ---- Movie detail ----
    'overview': {'en': 'Overview', 'es': 'Sinopsis'},
    'cast': {'en': 'Cast', 'es': 'Reparto'},
    'trailer': {'en': 'Play trailer', 'es': 'Ver tráiler'},
    'reviews': {'en': 'Reviews', 'es': 'Reseñas'},
    'noReviewsYet': {
      'en': 'No reviews yet. Be the first!',
      'es': 'Aún no hay reseñas. ¡Sé el primero!',
    },
    'yourRating': {'en': 'Your rating', 'es': 'Tu puntuación'},
    'tapToRate': {'en': 'Tap to rate', 'es': 'Toca para puntuar'},
    'tmdbScore': {'en': 'TMDB score', 'es': 'Puntuación TMDB'},
    'ratingsCount': {
      'en': '{count} ratings',
      'es': '{count} puntuaciones',
    },
    'releaseDate': {'en': 'Release', 'es': 'Estreno'},
    'runtime': {'en': 'Duration', 'es': 'Duración'},
    'addToFavorites': {'en': 'Favorites', 'es': 'Favoritos'},
    'addToWatchlist': {'en': 'Watchlist', 'es': 'Ver más tarde'},
    'markAsWatched': {'en': 'Watched', 'es': 'Vistas'},
    'inFavorites': {'en': 'In favorites', 'es': 'En favoritos'},
    'inWatchlist': {'en': 'In watchlist', 'es': 'En ver más tarde'},
    'inWatched': {'en': 'Watched', 'es': 'Vista'},
    'addToWatching': {'en': 'Watching', 'es': 'Viendo'},
    'inWatching': {'en': 'Watching', 'es': 'Viendo'},
    'writeReview': {'en': 'Write a review', 'es': 'Escribir reseña'},
    'reviewTitle': {'en': 'Title', 'es': 'Título'},
    'reviewContent': {'en': 'Your review…', 'es': 'Tu reseña…'},
    'reviewRating': {'en': 'Your rating', 'es': 'Tu valoración'},
    'postReview': {'en': 'Publish', 'es': 'Publicar'},
    'loggedOutPrompt': {
      'en': 'Sign in to rate and review.',
      'es': 'Inicia sesión para puntuar y reseñar.',
    },
    'fillReviewFields': {
      'en': 'Write a comment to publish.',
      'es': 'Escribe un comentario para publicar.',
    },
    'reviewsFor': {'en': 'Reviews', 'es': 'Reseñas'},

    // ---- Recordatorio de estreno ----
    'premiereTomorrow': {'en': 'Premiere tomorrow', 'es': 'Estrena mañana'},
    'reminderOn': {
      'en': 'We will remind you 1 day before the premiere.',
      'es': 'Te avisaremos 1 día antes del estreno.',
    },
    'reminderOff': {
      'en': 'Premiere reminder cancelled.',
      'es': 'Aviso de estreno cancelado.',
    },
    'reminderUnavailable': {
      'en': 'This movie is already in theaters.',
      'es': 'Esta película ya se ha estrenado.',
    },

    // ---- Lists ----
    'favorites': {'en': 'Favorites', 'es': 'Favoritos'},
    'watchlist': {'en': 'Watchlist', 'es': 'Ver más tarde'},
    'watching': {'en': 'Watching', 'es': 'Viendo'},
    'watched': {'en': 'Watched', 'es': 'Vistas'},
    'emptyFavorites': {
      'en': 'No favorites yet.\nTap the heart on any movie.',
      'es': 'Aún no hay favoritos.\nToca el corazón en cualquier película.',
    },
    'emptyWatchlist': {
      'en': 'Your watchlist is empty.\nSave movies to watch later.',
      'es': 'Tu lista está vacía.\nGuarda películas para ver más tarde.',
    },
    'emptyWatching': {
      'en': 'Nothing being watched yet.\nAdd series or movies you are currently watching.',
      'es': 'Aún no estás viendo nada.\nAñade series o películas que estás viendo ahora.',
    },
    'emptyWatched': {
      'en': 'Nothing watched yet.\nMark movies as seen.',
      'es': 'Aún no has visto nada.\nMarca películas como vistas.',
    },
    'needLogin': {
      'en': 'Sign in to keep your lists synced.',
      'es': 'Inicia sesión para mantener tus listas sincronizadas.',
    },

    // ---- Settings ----
    'settings': {'en': 'Settings', 'es': 'Ajustes'},
    'appearance': {'en': 'Appearance', 'es': 'Apariencia'},
    'theme': {'en': 'Theme', 'es': 'Tema'},
    'systemTheme': {'en': 'System', 'es': 'Sistema'},
    'lightMode': {'en': 'Light', 'es': 'Claro'},
    'darkMode': {'en': 'Dark', 'es': 'Oscuro'},
    'language': {'en': 'Language', 'es': 'Idioma'},
    'spanish': {'en': 'Spanish', 'es': 'Español'},
    'english': {'en': 'English', 'es': 'Inglés'},
    'notifications': {'en': 'Notifications', 'es': 'Notificaciones'},
    'notificationsDesc': {
      'en': 'Get notified about upcoming premieres.',
      'es': 'Recibe avisos de próximos estrenos.',
    },
    'profile': {'en': 'Profile', 'es': 'Perfil'},
    'account': {'en': 'Account', 'es': 'Cuenta'},
    'memberSince': {'en': 'Member since', 'es': 'Miembro desde'},

    // ---- Actor ----
    'biography': {'en': 'Biography', 'es': 'Biografía'},
    'filmography': {'en': 'Filmography', 'es': 'Filmografía'},
    'born': {'en': 'Born', 'es': 'Nacimiento'},
    'placeOfBirth': {'en': 'Birth place', 'es': 'Lugar de nacimiento'},
    'noBio': {'en': 'No biography available.', 'es': 'No hay biografía disponible.'},
    'department': {'en': 'Department', 'es': 'Departamento'},

    // ---- Notificaciones ----
    'premiereChannel': {'en': 'Premieres', 'es': 'Estrenos'},
    'premiereChannelDesc': {
      'en': 'Notifications about upcoming movie releases.',
      'es': 'Avisos sobre próximos estrenos de cine.',
    },
  };

  String t(String key) {
    final byLocale = _catalog[key];
    if (byLocale == null) return key;
    return byLocale[locale.languageCode] ?? byLocale['en'] ?? key;
  }

  // Conveniencia: mensajes con interpolación.
  String ratingsCountText(int count) =>
      t('ratingsCount').replaceFirst('{count}', count.toString());

  String seasonsCountText(int count) =>
      t('seasonsCount').replaceFirst('{count}', count.toString());

  String helloUserText(String name) => '${t('helloUser')}, $name';

  // ---- Getters ----
  String get appTitle => t('appTitle');
  String get retry => t('retry');
  String get seeAll => t('seeAll');
  String get cancel => t('cancel');
  String get save => t('save');
  String get delete => t('delete');
  String get deleteReviewConfirm => t('deleteReviewConfirm');
  String get close => t('close');
  String get loading => t('loading');
  String get genericError => t('genericError');
  String get offlineTitle => t('offlineTitle');
  String get offlineMessage => t('offlineMessage');
  String get serverError => t('serverError');
  String get networkError => t('networkError');
  String get firebaseNotConfigured => t('firebaseNotConfigured');
  String get rulesNotDeployed => t('rulesNotDeployed');
  String get welcomeBack => t('welcomeBack');
  String get createAccountTitle => t('createAccountTitle');
  String get appTagline => t('appTagline');
  String get email => t('email');
  String get password => t('password');
  String get name => t('name');
  String get nameHint => t('nameHint');
  String get username => t('username');
  String get usernameHint => t('usernameHint');
  String get usernameRequired => t('usernameRequired');
  String get login => t('login');
  String get register => t('register');
  String get signInWithGoogle => t('signInWithGoogle');
  String get noAccount => t('noAccount');
  String get hasAccount => t('hasAccount');
  String get createOne => t('createOne');
  String get signInHere => t('signInHere');
  String get logout => t('logout');
  String get logoutConfirmTitle => t('logoutConfirmTitle');
  String get logoutConfirmMessage => t('logoutConfirmMessage');
  String get invalidEmail => t('invalidEmail');
  String get authNotConfigured => t('authNotConfigured');
  String get passwordTooShort => t('passwordTooShort');
  String get nameRequired => t('nameRequired');
  String get exploreTab => t('exploreTab');
  String get searchTab => t('searchTab');
  String get listsTab => t('listsTab');
  String get settingsTab => t('settingsTab');
  String get nowPlaying => t('nowPlaying');
  String get upcoming => t('upcoming');
  String get popular => t('popular');
  String get topRated => t('topRated');
  String get moviesTab => t('moviesTab');
  String get seriesTab => t('seriesTab');
  String get airingToday => t('airingToday');
  String get currentSeries => t('currentSeries');
  String get browseByGenre => t('browseByGenre');
  String get searchHint => t('searchHint');
  String get noResults => t('noResults');
  String get searchUsers => t('searchUsers');
  String get searchUsersHint => t('searchUsersHint');
  String get searchUsersPrompt => t('searchUsersPrompt');
  String get editUsername => t('editUsername');
  String get usernameSaved => t('usernameSaved');
  String get follow => t('follow');
  String get unfollow => t('unfollow');
  String get followers => t('followers');
  String get following => t('following');
  String get noFollowers => t('noFollowers');
  String get noFollowing => t('noFollowing');
  String get searchSuggest => t('searchSuggest');
  String get overview => t('overview');
  String get cast => t('cast');
  String get trailer => t('trailer');
  String get reviews => t('reviews');
  String get noReviewsYet => t('noReviewsYet');
  String get yourRating => t('yourRating');
  String get tapToRate => t('tapToRate');
  String get tmdbScore => t('tmdbScore');
  String get releaseDate => t('releaseDate');
  String get runtime => t('runtime');
  String get addToFavorites => t('addToFavorites');
  String get addToWatchlist => t('addToWatchlist');
  String get markAsWatched => t('markAsWatched');
  String get inFavorites => t('inFavorites');
  String get inWatchlist => t('inWatchlist');
  String get inWatched => t('inWatched');
  String get addToWatching => t('addToWatching');
  String get inWatching => t('inWatching');
  String get writeReview => t('writeReview');
  String get reviewTitle => t('reviewTitle');
  String get reviewContent => t('reviewContent');
  String get reviewRating => t('reviewRating');
  String get postReview => t('postReview');
  String get loggedOutPrompt => t('loggedOutPrompt');
  String get fillReviewFields => t('fillReviewFields');
  String get premiereTomorrow => t('premiereTomorrow');
  String get reminderOn => t('reminderOn');
  String get reminderOff => t('reminderOff');
  String get reminderUnavailable => t('reminderUnavailable');
  String get favorites => t('favorites');
  String get watchlist => t('watchlist');
  String get watching => t('watching');
  String get watched => t('watched');
  String get emptyFavorites => t('emptyFavorites');
  String get emptyWatchlist => t('emptyWatchlist');
  String get emptyWatching => t('emptyWatching');
  String get emptyWatched => t('emptyWatched');
  String get needLogin => t('needLogin');
  String get settings => t('settings');
  String get appearance => t('appearance');
  String get theme => t('theme');
  String get systemTheme => t('systemTheme');
  String get lightMode => t('lightMode');
  String get darkMode => t('darkMode');
  String get language => t('language');
  String get spanish => t('spanish');
  String get english => t('english');
  String get notifications => t('notifications');
  String get notificationsDesc => t('notificationsDesc');
  String get profile => t('profile');
  String get account => t('account');
  String get memberSince => t('memberSince');
  String get biography => t('biography');
  String get filmography => t('filmography');
  String get born => t('born');
  String get placeOfBirth => t('placeOfBirth');
  String get noBio => t('noBio');
  String get department => t('department');
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      AppLocalizations.supportedLocales.any(
          (l) => l.languageCode == locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) =>
      SynchronousFuture<AppLocalizations>(AppLocalizations(locale));

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

/// Extensión para acceder a `AppLocalizations` desde cualquier contexto.
extension L10nX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
