import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';
import '../../domain/repositories/settings_repository.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  SettingsRepositoryImpl(this._prefs);

  final SharedPreferences _prefs;

  @override
  Future<AppSettings> load() async {
    final theme = _themeFromName(_prefs.getString(AppConstants.keyThemeMode));
    final localeCode = _prefs.getString(AppConstants.keyLocale) ?? 'es';
    final notifications =
        _prefs.getBool(AppConstants.keyNotifications) ?? true;
    return AppSettings(
      themeMode: theme,
      locale: Locale(localeCode),
      notificationsEnabled: notifications,
    );
  }

  ThemeMode _themeFromName(String? name) {
    switch (name) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  @override
  Future<void> saveThemeMode(ThemeMode mode) async {
    final name = mode == ThemeMode.dark
        ? 'dark'
        : mode == ThemeMode.light
            ? 'light'
            : 'system';
    await _prefs.setString(AppConstants.keyThemeMode, name);
  }

  @override
  Future<void> saveLocale(Locale locale) async {
    await _prefs.setString(AppConstants.keyLocale, locale.languageCode);
  }

  @override
  Future<void> saveNotifications(bool enabled) async {
    await _prefs.setBool(AppConstants.keyNotifications, enabled);
  }
}
