import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/local/preferences_service.dart';
import '../../../data/services/notification_service.dart';
import '../domain/reminder_settings.dart';

final reminderSettingsProvider =
    StateNotifierProvider<RemindersController, ReminderSettings>(
  (ref) => RemindersController(),
);

class RemindersController extends StateNotifier<ReminderSettings> {
  RemindersController() : super(ReminderSettings.initial()) {
    _init();
  }

  final NotificationService _notifications = NotificationService.instance;
  bool _initialized = false;

  Future<void> _init() async {
    await _notifications.ensureInitialized();
    final prefs = PreferencesService.instance;
    state = state.copyWith(
      enabled: prefs.getReminderEnabled(),
      rule20Interval:
          Duration(minutes: prefs.getReminder20IntervalMinutes() ?? 0),
      blinkInterval:
          Duration(minutes: prefs.getReminderBlinkIntervalMinutes() ?? 0),
    );
    _initialized = true;
    await _reschedule();
  }

  Future<void> setEnabled(bool value) async {
    state = state.copyWith(enabled: value);
    await _persist();
    await _reschedule();
  }

  Future<void> setRule20Interval(Duration interval) async {
    state = state.copyWith(rule20Interval: interval);
    await _persist();
    await _reschedule();
  }

  Future<void> setBlinkInterval(Duration interval) async {
    state = state.copyWith(blinkInterval: interval);
    await _persist();
    await _reschedule();
  }

  Future<void> _reschedule() async {
    if (!_initialized) return;
    await _notifications.cancelAllReminderNotifications();
    if (!state.enabled) return;

    if (state.rule20Interval > Duration.zero) {
      await _notifications.scheduleReminder(
        id: 100,
        interval: state.rule20Interval,
        title: '20-20-20 Break',
        body: 'Look away from the screen for 20 seconds.',
      );
    }
    if (state.blinkInterval > Duration.zero) {
      await _notifications.scheduleReminder(
        id: 200,
        interval: state.blinkInterval,
        title: 'Blink Reminder',
        body: 'Give your eyes a quick blink break.',
      );
    }
  }

  Future<void> _persist() async {
    final prefs = PreferencesService.instance;
    prefs.setReminderEnabled(state.enabled);
    prefs.setReminder20IntervalMinutes(state.rule20Interval.inMinutes);
    prefs.setReminderBlinkIntervalMinutes(state.blinkInterval.inMinutes);
  }
}
