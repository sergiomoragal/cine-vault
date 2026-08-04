# Movie App — Guía de arranque

App Flutter de gestión de películas: catálogo de TMDB, reseñas públicas,
puntuaciones, listas personales, modo offline y notificaciones de estrenos.

Stack: **Flutter + Bloc + Firebase (Auth/Firestore/FCM) + TMDB API**.

---

## 0. Requisitos

- Flutter **stable** (SDK Dart ≥ 3.12). Comprueba con `flutter --version`.
- Android Studio / Xcode para ejecutar en dispositivo o emulador.
- Cuenta en [themoviedb.org](https://www.themoviedb.org) (gratis).
- Cuenta en [console.firebase.google.com](https://console.firebase.google.com) (gratis).

---

## 1. Obtener la API Key de TMDB

1. Regístrate en https://www.themoviedb.org/signup y confirma el email.
2. Entra en **Settings → API** (o https://www.themoviedb.org/settings/api).
3. Pulsa **Request an API Key** → elige **Developer**.
4. Rellena los datos (uso: *Personal/Testing*). Se genera al instante.
5. Copia la clave (formato `xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx`) y pégala en el
   fichero `env.json` (copia de `env.json.example`):

   ```json
   { "TMDB_API_KEY": "TU_CLAVE_DE_TMDB" }
   ```

> La clave se inyecta en tiempo de compilación y **nunca** se sube a Git
> (`env.json` está en `.gitignore`).

---

## 2. Crear el proyecto de Firebase

1. Ve a https://console.firebase.google.com → **Add project** → ponle nombre.
2. **Añade una app Android**:
   - Package name: `com.example.movie_app`
   - Descarga `google-services.json` y colócalo en:
     ```
     android/app/google-services.json
     ```
3. **Añade una app iOS**:
   - Bundle ID: `com.example.movieApp` (compruébalo en `ios/Runner.xcodeproj`)
   - Descarga `GoogleService-Info.plist` y colócalo en:
     ```
     ios/Runner/GoogleService-Info.plist
     ```
4. Activa los servicios en **Build → Authentication / Firestore Database / Cloud Messaging**:
   - **Authentication**: habilita *Email/Password* y *Google*.
   - **Firestore**: crea la base de datos (modo *Production* o *Test* mientras desarrollas).
   - **Cloud Messaging**: activo por defecto.
5. (Opcional, para notificaciones) Activa **Functions** y conecta tu plan Spark/Blaize.

> En iOS las notificaciones push requieren además un **APNs Key** en
> Cloud Messaging → iOS (desde *Apple Developer → Keys*).

---

## 3. Instalar dependencias y ejecutar

```bash
flutter pub get
flutter run --dart-define-from-file=env.json
```

Si no pasas la clave, la app arranca pero muestra errores al cargar el catálogo.

### Modo "catálogo" sin Firebase

Si falta `google-services.json`/`GoogleService-Info.plist`, la app arranca igual
(se muestra el catálogo de TMDB) pero sin inicio de sesión ni sincronización.
Para desarrollo de UI puedes ejecutarla sin los ficheros.

---

## 4. Reglas de seguridad de Firestore

Publica estas reglas (collections → rules) para una primera versión funcional:

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    function signedIn() { return request.auth != null; }
    function owned(uid) { return signedIn() && request.auth.uid == uid; }

    // Regla con wildcard para reseñas: cubre las reseñas de cada película
    // y las consultas de tipo collection group (reseñas de un usuario).
    match /{path=**}/reviews/{reviewId} {
      allow read: if true;
      allow create: if signedIn();
      allow delete: if owned(resource.data.userId);
    }

    match /movies/{movieId} {
      allow read: if true;
      allow create, update: if signedIn();
    }

    // Los usuarios autenticados pueden leer perfiles y listas de otros
    // (para ver reseñas/favoritos desde el perfil); solo el dueño escribe.
    match /users/{uid}/{document=**} {
      allow read: if signedIn();
      allow write: if owned(uid);
    }

    // Seguir usuarios: cada usuario escribe en su propia subcolección
    // "following"; los seguidores se leen con collection group.
    match /users/{uid}/following/{targetUid} {
      allow read: if signedIn();
      allow create, delete: if request.auth != null && request.auth.uid == uid;
    }
  }
}
```

> ⚠️ Para que la búsqueda de usuarios y los perfiles públicos funcionen,
> publica las reglas con `firebase deploy --only firestore:rules`.

> ⚠️ El perfil de usuario consulta reseñas de todas las películas
> (`collectionGroup('reviews')`), que requiere un **índice compuesto** en
> Firestore: campo `userId` (asc) + `createdAt` (desc). La primera vez que
> abras un perfil, Firestore muestra un enlace en el log para crearlo
> automáticamente, o créalo en Console → Firestore → Índices.

---

## 5. Notificaciones de estrenos (Cloud Functions)

```bash
cd functions
npm install
npm run build
# Fija la clave TMDB como variable de entorno
firebase functions:set-env-vars "TMDB_API_KEY=TU_CLAVE"
firebase deploy --only functions
```

La función `notifyUpcomingPremieres` se ejecuta cada 6 horas, consulta
`/movie/upcoming` de TMDB y envía un FCM al topic `upcoming_releases`
(al que los usuarios se suscriben al iniciar sesión).

---

## 6. Scripts útiles

| Comando | Descripción |
| --- | --- |
| `flutter analyze` | Analiza el código estáticamente |
| `flutter test` | Ejecuta los tests unitarios |
| `flutter run --dart-define-from-file=env.json` | Ejecuta en modo debug |
| `flutter build apk --dart-define-from-file=env.json` | Genera el APK de release |

---

## Estructura del proyecto

```
lib/
├── main.dart            # Arranque + Firebase + DI
├── app.dart             # MaterialApp con tema, idioma y blocs globales
├── core/                # Config, tema, l10n, red, errores, DI, router
├── data/                # Datasources (TMDB/Firestore/caché) y repositorios
├── domain/              # Entidades y contratos (interfaces) de repositorios
├── features/            # auth, home, search, movie_detail, actor, lists, settings
└── shared/widgets/      # Widgets reutilizables
functions/               # Cloud Functions (notificaciones de estrenos)
```
