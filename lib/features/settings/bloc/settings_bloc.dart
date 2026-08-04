import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/config/locale_prefs.dart';
import '../../../core/services/notification_service.dart';
import '../../../domain/repositories/settings_repository.dart';

class SettingsState extends Equatable {
  const SettingsState({
    this.isLoading = true,
    this.themeMode = ThemeMode.system,
    this.locale = const Locale('es'),
    this.notificationsEnabled = true,
  });

  final bool isLoading;
  final ThemeMode themeMode;
  final Locale locale;
  final bool notificationsEnabled;

  SettingsState copyWith({
    bool? isLoading,
    ThemeMode? themeMode,
    Locale? locale,
    bool? notificationsEnabled,
  }) =>
      SettingsState(
        isLoading: isLoading ?? this.isLoading,
        themeMode: themeMode ?? this.themeMode,
        locale: locale ?? this.locale,
        notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      );

  @override
  List<Object?> get props =>
      [isLoading, themeMode, locale, notificationsEnabled];
}

abstract class SettingsEvent extends Equatable {
  const SettingsEvent();

  @override
  List<Object?> get props => const [];
}

class SettingsLoadRequested extends SettingsEvent {
  const SettingsLoadRequested();
}

class ThemeModeChanged extends SettingsEvent {
  const ThemeModeChanged(this.themeMode);

  final ThemeMode themeMode;

  @override
  List<Object?> get props => [themeMode];
}

class LocaleChanged extends SettingsEvent {
  const LocaleChanged(this.locale);

  final Locale locale;

  @override
  List<Object?> get props => [locale];
}

class NotificationsChanged extends SettingsEvent {
  const NotificationsChanged(this.enabled);

  final bool enabled;

  @override
  List<Object?> get props => [enabled];
}

class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  SettingsBloc(this._repository, this._notifications)
      : super(const SettingsState()) {
    on<SettingsLoadRequested>(_onLoad);
    on<ThemeModeChanged>(_onThemeChanged);
    on<LocaleChanged>(_onLocaleChanged);
    on<NotificationsChanged>(_onNotificationsChanged);
  }

  final SettingsRepository _repository;
  final NotificationService _notifications;

  Future<void> _onLoad(
    SettingsLoadRequested event,
    Emitter<SettingsState> emit,
  ) async {
    final settings = await _repository.load();
    LocalePrefs.language = settings.locale.languageCode;
    emit(SettingsState(
      isLoading: false,
      themeMode: settings.themeMode,
      locale: settings.locale,
      notificationsEnabled: settings.notificationsEnabled,
    ));
    if (settings.notificationsEnabled) {
      await _notifications.subscribeToPremieres();
    } else {
      await _notifications.unsubscribeFromPremieres();
    }
  }

  Future<void> _onThemeChanged(
    ThemeModeChanged event,
    Emitter<SettingsState> emit,
  ) async {
    emit(state.copyWith(themeMode: event.themeMode));
    await _repository.saveThemeMode(event.themeMode);
  }

  Future<void> _onLocaleChanged(
    LocaleChanged event,
    Emitter<SettingsState> emit,
  ) async {
    LocalePrefs.language = event.locale.languageCode;
    emit(state.copyWith(locale: event.locale));
    await _repository.saveLocale(event.locale);
  }

  Future<void> _onNotificationsChanged(
    NotificationsChanged event,
    Emitter<SettingsState> emit,
  ) async {
    emit(state.copyWith(notificationsEnabled: event.enabled));
    await _repository.saveNotifications(event.enabled);
    if (event.enabled) {
      await _notifications.subscribeToPremieres();
    } else {
      await _notifications.unsubscribeFromPremieres();
    }
  }
}
