import 'package:flutter/material.dart';

enum ThemePreference { system, light, dark }

extension ThemePreferenceX on ThemePreference {
  String get label {
    switch (this) {
      case ThemePreference.system:
        return 'Follow System';
      case ThemePreference.light:
        return 'Light';
      case ThemePreference.dark:
        return 'Dark';
    }
  }

  ThemeMode toThemeMode() {
    switch (this) {
      case ThemePreference.system:
        return ThemeMode.system;
      case ThemePreference.light:
        return ThemeMode.light;
      case ThemePreference.dark:
        return ThemeMode.dark;
    }
  }

  static ThemePreference fromString(String value) {
    switch (value) {
      case 'light':
        return ThemePreference.light;
      case 'dark':
        return ThemePreference.dark;
      case 'system':
      default:
        return ThemePreference.system;
    }
  }

  String toStorageString() {
    switch (this) {
      case ThemePreference.system:
        return 'system';
      case ThemePreference.light:
        return 'light';
      case ThemePreference.dark:
        return 'dark';
    }
  }
}

class SettingsModel {
  final bool startOnLaunch;
  final ThemePreference themePreference;

  const SettingsModel({
    required this.startOnLaunch,
    required this.themePreference,
  });

  factory SettingsModel.initial() => const SettingsModel(
        startOnLaunch: true,
        themePreference: ThemePreference.system,
      );

  SettingsModel copyWith({
    bool? startOnLaunch,
    ThemePreference? themePreference,
  }) {
    return SettingsModel(
      startOnLaunch: startOnLaunch ?? this.startOnLaunch,
      themePreference: themePreference ?? this.themePreference,
    );
  }
}
