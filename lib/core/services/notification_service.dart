import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../config/app_config.dart';

/// Notificaciones push de estrenos (FCM) + notificaciones locales en
/// primer plano.
class NotificationService {
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    tz.initializeTimeZones();
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings =
        InitializationSettings(android: android, iOS: DarwinInitializationSettings());
    await _plugin.initialize(settings);
    _initialized = true;
  }

  Future<void> requestPermissions() async {
    final android =
        _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    await android?.requestNotificationsPermission();
    final ios =
        _plugin.resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>();
    await ios?.requestPermissions(alert: true, badge: true, sound: true);
  }

  /// Configura FCM: permisos, suscripción al topic de estrenos y
  /// notificación local al recibir mensajes en primer plano.
  Future<void> initFcm() async {
    if (!AppConfig.firebaseAvailable) return;
    final fcm = FirebaseMessaging.instance;
    await fcm.requestPermission();
    await fcm.subscribeToTopic(AppConfig.premieresTopic);
    FirebaseMessaging.onMessage.listen((message) {
      final notification = message.notification;
      if (notification != null) {
        showPremiere(
          title: notification.title ?? '',
          body: notification.body ?? '',
        );
      }
    });
  }

  Future<void> subscribeToPremieres() async {
    if (!AppConfig.firebaseAvailable) return;
    await FirebaseMessaging.instance
        .subscribeToTopic(AppConfig.premieresTopic);
  }

  Future<void> unsubscribeFromPremieres() async {
    if (!AppConfig.firebaseAvailable) return;
    await FirebaseMessaging.instance
        .unsubscribeFromTopic(AppConfig.premieresTopic);
  }

  Future<void> showPremiere({
    required String title,
    required String body,
  }) async {
    if (!_initialized) return;
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'premieres',
        'Premieres',
        channelDescription: 'Notificaciones de estrenos',
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
    );
    final id = DateTime.now().millisecondsSinceEpoch % 100000;
    await _plugin.show(id, title, body, details);
  }

  /// Programa una notificación local para avisar del estreno, un día antes,
  /// a las 09:00 en la hora local del dispositivo.
  Future<void> scheduleReleaseReminder({
    required int movieId,
    required String movieTitle,
    required String body,
    required DateTime releaseDate,
  }) async {
    if (!_initialized) return;
    final fireTime = _reminderFireTime(releaseDate);
    if (fireTime.isBefore(tz.TZDateTime.now(tz.UTC))) {
      throw const ReminderUnavailableFailure();
    }
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'reminders',
        'Reminders',
        channelDescription: 'Avísame del estreno',
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
    );
    await _plugin.zonedSchedule(
      movieId,
      movieTitle,
      body,
      fireTime,
      details,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  Future<void> cancelReleaseReminder(int movieId) async {
    if (!_initialized) return;
    await _plugin.cancel(movieId);
  }

  tz.TZDateTime _reminderFireTime(DateTime releaseDate) {
    final now = DateTime.now();
    final offset = now.timeZoneOffset;
    final target = DateTime(releaseDate.year, releaseDate.month, releaseDate.day)
        .subtract(const Duration(days: 1))
        .add(const Duration(hours: 9));
    return tz.TZDateTime.from(target.subtract(offset), tz.UTC);
  }
}

class ReminderUnavailableFailure implements Exception {
  const ReminderUnavailableFailure();
}
