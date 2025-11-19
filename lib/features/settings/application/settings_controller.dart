import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/local/preferences_service.dart';
import '../domain/settings_model.dart';

final settingsProvider =
    StateNotifierProvider<SettingsController, SettingsModel>(
  (ref) => SettingsController(),
);

class SettingsController extends StateNotifier<SettingsModel> {
  SettingsController() : super(SettingsModel.initial()) {
    _restore();
  }

  Future<void> _restore() async {
    final prefs = PreferencesService.instance;
    state = state.copyWith(
      startOnLaunch: prefs.getStartOnLaunch(),
      themePreference: prefs.getThemePreference(),
    );
  }

  void setStartOnLaunch(bool value) {
    state = state.copyWith(startOnLaunch: value);
    _persist();
  }

  void setThemePreference(ThemePreference preference) {
    state = state.copyWith(themePreference: preference);
    _persist();
  }

  void _persist() {
    final prefs = PreferencesService.instance;
    prefs.setStartOnLaunch(state.startOnLaunch);
    prefs.setThemePreference(state.themePreference);
  }
}
