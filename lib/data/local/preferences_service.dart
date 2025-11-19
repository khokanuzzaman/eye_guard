import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/home/domain/eye_protection_mode.dart';
import '../../features/settings/domain/settings_model.dart';

class PreferencesService {
  PreferencesService._();

  static final PreferencesService instance = PreferencesService._();
  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  SharedPreferences get _ensure {
    final prefs = _prefs;
    if (prefs == null) {
      throw StateError('Preferences not initialized');
    }
    return prefs;
  }

  // Eye protection
  bool getEyeEnabled() => _ensure.getBool(_Keys.eyeEnabled) ?? false;

  Future<void> setEyeEnabled(bool value) =>
      _ensure.setBool(_Keys.eyeEnabled, value);

  EyeProtectionMode getEyeMode() {
    final stored = _ensure.getString(_Keys.eyeMode);
    switch (stored) {
      case 'night':
        return EyeProtectionMode.night;
      case 'custom':
        return EyeProtectionMode.custom;
      case 'day':
      default:
        return EyeProtectionMode.day;
    }
  }

  Future<void> setEyeMode(EyeProtectionMode mode) =>
      _ensure.setString(_Keys.eyeMode, mode.name);

  double getEyeIntensity() =>
      _ensure.getDouble(_Keys.eyeIntensity) ?? 0.35;

  Future<void> setEyeIntensity(double value) =>
      _ensure.setDouble(_Keys.eyeIntensity, value);

  // Schedule
  bool getScheduleEnabled() =>
      _ensure.getBool(_Keys.scheduleEnabled) ?? false;

  Future<void> setScheduleEnabled(bool value) =>
      _ensure.setBool(_Keys.scheduleEnabled, value);

  int getScheduleStartHour() =>
      _ensure.getInt(_Keys.scheduleStartHour) ?? 22;

  int getScheduleStartMinute() =>
      _ensure.getInt(_Keys.scheduleStartMinute) ?? 0;

  int getScheduleEndHour() => _ensure.getInt(_Keys.scheduleEndHour) ?? 6;

  int getScheduleEndMinute() =>
      _ensure.getInt(_Keys.scheduleEndMinute) ?? 0;

  Future<void> setScheduleStart(TimeOfDay time) async {
    await _ensure.setInt(_Keys.scheduleStartHour, time.hour);
    await _ensure.setInt(_Keys.scheduleStartMinute, time.minute);
  }

  Future<void> setScheduleEnd(TimeOfDay time) async {
    await _ensure.setInt(_Keys.scheduleEndHour, time.hour);
    await _ensure.setInt(_Keys.scheduleEndMinute, time.minute);
  }

  // Reminders
  bool getReminderEnabled() =>
      _ensure.getBool(_Keys.reminderEnabled) ?? false;

  Future<void> setReminderEnabled(bool value) =>
      _ensure.setBool(_Keys.reminderEnabled, value);

  int? getReminder20IntervalMinutes() =>
      _ensure.getInt(_Keys.reminder20IntervalMinutes);

  Future<void> setReminder20IntervalMinutes(int minutes) =>
      _ensure.setInt(_Keys.reminder20IntervalMinutes, minutes);

  int? getReminderBlinkIntervalMinutes() =>
      _ensure.getInt(_Keys.reminderBlinkIntervalMinutes);

  Future<void> setReminderBlinkIntervalMinutes(int minutes) =>
      _ensure.setInt(_Keys.reminderBlinkIntervalMinutes, minutes);

  // Theme & settings
  bool getStartOnLaunch() => _ensure.getBool(_Keys.startOnLaunch) ?? true;

  Future<void> setStartOnLaunch(bool value) =>
      _ensure.setBool(_Keys.startOnLaunch, value);

  ThemePreference getThemePreference() {
    final stored = _ensure.getString(_Keys.themeMode) ?? 'system';
    return ThemePreferenceX.fromString(stored);
  }

  Future<void> setThemePreference(ThemePreference preference) =>
      _ensure.setString(_Keys.themeMode, preference.toStorageString());

  // Onboarding
  bool getHasSeenOnboarding() =>
      _ensure.getBool(_Keys.hasSeenOnboarding) ?? false;

  Future<void> setHasSeenOnboarding(bool value) =>
      _ensure.setBool(_Keys.hasSeenOnboarding, value);
}

class _Keys {
  static const eyeEnabled = 'eye_enabled';
  static const eyeMode = 'eye_mode';
  static const eyeIntensity = 'eye_intensity';
  static const scheduleEnabled = 'schedule_enabled';
  static const scheduleStartHour = 'schedule_start_hour';
  static const scheduleStartMinute = 'schedule_start_minute';
  static const scheduleEndHour = 'schedule_end_hour';
  static const scheduleEndMinute = 'schedule_end_minute';
  static const reminderEnabled = 'reminder_enabled';
  static const reminder20IntervalMinutes = 'reminder_20_interval_minutes';
  static const reminderBlinkIntervalMinutes =
      'reminder_blink_interval_minutes';
  static const themeMode = 'theme_mode';
  static const startOnLaunch = 'start_on_launch';
  static const hasSeenOnboarding = 'has_seen_onboarding';
}
