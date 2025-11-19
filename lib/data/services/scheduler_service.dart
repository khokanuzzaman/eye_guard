import 'dart:io';
import 'dart:ui';

import 'package:android_alarm_manager_plus/android_alarm_manager_plus.dart';
import 'package:flutter/material.dart';

import '../../features/home/domain/eye_guard_state.dart';
import '../../features/home/domain/eye_protection_mode.dart';
import '../../features/schedule/domain/schedule_model.dart';
import '../local/preferences_service.dart';
import 'notification_service.dart';
import 'overlay_service.dart';

const int _startAlarmId = 41001;
const int _endAlarmId = 41002;

class SchedulerService {
  SchedulerService._();

  static final SchedulerService instance = SchedulerService._();

  Future<void> applySchedule(ScheduleModel model) async {
    if (!Platform.isAndroid) return;
    await cancel();
    if (!model.enabled) return;

    final startAt = _nextStart(model);
    final endAt = _nextEnd(model);
    await AndroidAlarmManager.periodic(
      const Duration(days: 1),
      _startAlarmId,
      _handleStartAlarm,
      startAt: startAt,
      exact: true,
      wakeup: true,
      rescheduleOnReboot: true,
    );
    await AndroidAlarmManager.periodic(
      const Duration(days: 1),
      _endAlarmId,
      _handleEndAlarm,
      startAt: endAt,
      exact: true,
      wakeup: true,
      rescheduleOnReboot: true,
    );
  }

  Future<void> cancel() async {
    if (!Platform.isAndroid) return;
    await AndroidAlarmManager.cancel(_startAlarmId);
    await AndroidAlarmManager.cancel(_endAlarmId);
  }

  DateTime _nextStart(ScheduleModel model) {
    final now = DateTime.now();
    var candidate = DateTime(
      now.year,
      now.month,
      now.day,
      model.start.hour,
      model.start.minute,
    );
    if (candidate.isBefore(now)) {
      candidate = candidate.add(const Duration(days: 1));
    }
    return candidate;
  }

  DateTime _nextEnd(ScheduleModel model) {
    final now = DateTime.now();
    var candidate = DateTime(
      now.year,
      now.month,
      now.day,
      model.end.hour,
      model.end.minute,
    );
    if (model.crossesMidnight) {
      if (!candidate.isAfter(now)) {
        candidate = candidate.add(const Duration(days: 1));
      }
      return candidate;
    }
    if (candidate.isBefore(now)) {
      candidate = candidate.add(const Duration(days: 1));
    }
    return candidate;
  }
}

@pragma('vm:entry-point')
Future<void> _handleStartAlarm(int id) async {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();
  await PreferencesService.instance.init();
  final prefs = PreferencesService.instance;
  final previousIntensity = prefs.getEyeIntensity();
  final state = EyeGuardState(
    enabled: true,
    mode: EyeProtectionMode.night,
    intensity: previousIntensity >= 0.5 ? previousIntensity : 0.6,
  );
  await prefs.setEyeEnabled(true);
  await prefs.setEyeMode(EyeProtectionMode.night);
  await prefs.setEyeIntensity(state.intensity);
  await OverlayService.instance.showOverlay(state);
  await NotificationService.instance.ensureInitialized();
  await NotificationService.instance.showOverlayStatusNotification();
}

@pragma('vm:entry-point')
Future<void> _handleEndAlarm(int id) async {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();
  await PreferencesService.instance.init();
  final prefs = PreferencesService.instance;
  await prefs.setEyeEnabled(false);
  await OverlayService.instance.hideOverlay();
  await NotificationService.instance.ensureInitialized();
  await NotificationService.instance.cancelOverlayStatusNotification();
}
