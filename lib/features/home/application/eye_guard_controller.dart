import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/local/preferences_service.dart';
import '../../../data/services/notification_service.dart';
import '../../../data/services/overlay_service.dart';
import '../../schedule/application/schedule_controller.dart';
import '../../schedule/domain/schedule_model.dart';
import '../domain/eye_guard_state.dart';
import '../domain/eye_protection_mode.dart';

final eyeGuardControllerProvider =
    StateNotifierProvider<EyeGuardController, EyeGuardState>(
  (ref) => EyeGuardController(ref),
);

class EyeGuardController extends StateNotifier<EyeGuardState> {
  EyeGuardController(this.ref) : super(EyeGuardState.initial()) {
    unawaited(_restore());
    ref.listen<ScheduleModel>(
      scheduleProvider,
      (previous, next) => unawaited(applyScheduleIfNeeded(next)),
    );
  }

  final Ref ref;
  final PreferencesService _prefs = PreferencesService.instance;
  final OverlayService _overlay = OverlayService.instance;
  final NotificationService _notifications = NotificationService.instance;

  Future<void> _restore() async {
    final saved = EyeGuardState.fromPrefs(
      enabled: _prefs.getEyeEnabled(),
      mode: _prefs.getEyeMode(),
      intensity: _prefs.getEyeIntensity(),
    );
    final startOnLaunch = _prefs.getStartOnLaunch();
    state = saved.copyWith(enabled: startOnLaunch ? true : saved.enabled);

    final schedule = ref.read(scheduleProvider);
    await applyScheduleIfNeeded(schedule);

    if (state.enabled && Platform.isAndroid) {
      await _syncOverlay();
    }
  }

  Future<void> setEnabled(bool value) async {
    state = state.copyWith(enabled: value);
    await _persist();
    await _syncOverlay();
  }

  Future<void> setMode(EyeProtectionMode mode) async {
    double updated = state.intensity;
    if (mode == EyeProtectionMode.day) {
      updated = 0.3;
    } else if (mode == EyeProtectionMode.night) {
      updated = 0.6;
    }
    state = state.copyWith(mode: mode, intensity: updated);
    await _persist();
    await _syncOverlay();
  }

  Future<void> setIntensity(double value) async {
    state = state.copyWith(intensity: value.clamp(0.0, 1.0).toDouble());
    await _persist();
    await _syncOverlay();
  }

  Future<void> applyScheduleIfNeeded(ScheduleModel schedule) async {
    if (!schedule.enabled) return;
    final now = TimeOfDay.now();
    if (schedule.isWithinSchedule(now)) {
      state = state.copyWith(
        enabled: true,
        mode: EyeProtectionMode.night,
        intensity:
            state.mode == EyeProtectionMode.night ? state.intensity : 0.65,
      );
      await _persist();
      await _syncOverlay();
    }
  }

  Future<void> _syncOverlay() async {
    if (!Platform.isAndroid) return;
    if (!state.enabled) {
      await _overlay.hideOverlay();
      await _notifications.cancelOverlayStatusNotification();
      return;
    }
    if (!await _overlay.hasPermission()) return;
    final isActive = await _overlay.isOverlayActive();
    if (isActive) {
      await _overlay.updateOverlay(state);
    } else {
      await _overlay.showOverlay(state);
    }
    await _notifications.showOverlayStatusNotification();
  }

  Future<void> _persist() async {
    await _prefs.setEyeEnabled(state.enabled);
    await _prefs.setEyeMode(state.mode);
    await _prefs.setEyeIntensity(state.intensity);
  }
}
