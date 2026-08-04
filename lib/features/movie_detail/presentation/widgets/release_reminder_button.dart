import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/di/injector.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/services/notification_service.dart';

/// Campana en la esquina superior derecha para activar/desactivar la
/// notificación local que avisa 1 día antes del estreno.
class ReleaseReminderButton extends StatefulWidget {
  const ReleaseReminderButton({
    super.key,
    required this.movieId,
    required this.movieTitle,
    required this.releaseDate,
  });

  final int movieId;
  final String movieTitle;
  final DateTime releaseDate;

  @override
  State<ReleaseReminderButton> createState() => _ReleaseReminderButtonState();
}

class _ReleaseReminderButtonState extends State<ReleaseReminderButton> {
  static const _prefsKey = 'release_reminders';
  bool? _active;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final ids = _scheduledIds();
    if (!mounted) return;
    setState(() => _active = ids.contains(widget.movieId.toString()));
  }

  List<String> _scheduledIds() =>
      sl<SharedPreferences>().getStringList(_prefsKey) ?? const [];

  Future<void> _toggle() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final service = sl<NotificationService>();
    final prefs = sl<SharedPreferences>();
    final ids = _scheduledIds().toList();

    if (_active == true) {
      await service.cancelReleaseReminder(widget.movieId);
      ids.remove(widget.movieId.toString());
      await prefs.setStringList(_prefsKey, ids);
      if (!mounted) return;
      setState(() => _active = false);
      messenger.showSnackBar(SnackBar(content: Text(l10n.reminderOff)));
      return;
    }

    try {
      await service.scheduleReleaseReminder(
        movieId: widget.movieId,
        movieTitle: widget.movieTitle,
        body: l10n.premiereTomorrow,
        releaseDate: widget.releaseDate,
      );
      ids.add(widget.movieId.toString());
      await prefs.setStringList(_prefsKey, ids);
      if (!mounted) return;
      setState(() => _active = true);
      messenger.showSnackBar(SnackBar(content: Text(l10n.reminderOn)));
    } on ReminderUnavailableFailure {
      if (!mounted) return;
      messenger.showSnackBar(SnackBar(content: Text(l10n.reminderUnavailable)));
    } catch (_) {
      if (!mounted) return;
      messenger.showSnackBar(SnackBar(content: Text(l10n.genericError)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final active = _active ?? false;
    final color = active ? Colors.amber : Colors.white;
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Material(
        color: Colors.black.withValues(alpha: 0.35),
        shape: const CircleBorder(),
        child: IconButton(
          onPressed: _toggle,
          tooltip: active
              ? context.l10n.reminderOff
              : context.l10n.premiereTomorrow,
          icon: Icon(
            active
                ? Icons.notifications_active_rounded
                : Icons.notifications_none_rounded,
            color: color,
          ),
        ),
      ),
    );
  }
}
