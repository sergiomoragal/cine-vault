import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import 'core/config/app_config.dart';
import 'core/di/injector.dart';
import 'core/router/app_router.dart';
import 'core/services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Firebase requiere los ficheros google-services.json / GoogleService-Info.plist.
  // Si faltan, la app funciona en modo "catálogo" sin sincronización.
  try {
    await Firebase.initializeApp();
    AppConfig.firebaseAvailable = true;
  } on Exception {
    AppConfig.firebaseAvailable = false;
  }

  await initDependencies();

  final notifications = sl<NotificationService>();
  await notifications.init();
  await notifications.requestPermissions();
  await notifications.initFcm();

  runApp(MovieApp(router: createRouter()));
}
