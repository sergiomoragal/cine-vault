import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// Ajustes locales del usuario (tema, idioma, notificaciones).
class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.locale = const Locale('es'),
    this.notificationsEnabled = true,
  });

  final ThemeMode themeMode;
  final Locale locale;
  final bool notificationsEnabled;

  AppSettings copyWith({
    ThemeMode? themeMode,
    Locale? locale,
    bool? notificationsEnabled,
  }) =>
      AppSettings(
        themeMode: themeMode ?? this.themeMode,
        locale: locale ?? this.locale,
        notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      );
}

abstract class SettingsRepository {
  Future<AppSettings> load();
  Future<void> saveThemeMode(ThemeMode mode);
  Future<void> saveLocale(Locale locale);
  Future<void> saveNotifications(bool enabled);
}

/// Tema por defecto de la app.
ThemeMode get defaultThemeMode => ThemeMode.system;

const Color kSeedColor = AppTheme.seed;
