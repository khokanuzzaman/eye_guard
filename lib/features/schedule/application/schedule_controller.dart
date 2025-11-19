import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/local/preferences_service.dart';
import '../../../data/services/scheduler_service.dart';
import '../domain/schedule_model.dart';

final scheduleProvider =
    StateNotifierProvider<ScheduleController, ScheduleModel>(
  (ref) => ScheduleController(ref),
);

class ScheduleController extends StateNotifier<ScheduleModel> {
  ScheduleController(this.ref) : super(ScheduleModel.initial()) {
    unawaited(_restore());
  }

  final Ref ref;
  final SchedulerService _scheduler = SchedulerService.instance;

  Future<void> _restore() async {
    final prefs = PreferencesService.instance;
    state = state.copyWith(
      enabled: prefs.getScheduleEnabled(),
      start: TimeOfDay(
        hour: prefs.getScheduleStartHour(),
        minute: prefs.getScheduleStartMinute(),
      ),
      end: TimeOfDay(
        hour: prefs.getScheduleEndHour(),
        minute: prefs.getScheduleEndMinute(),
      ),
    );
    await _scheduler.applySchedule(state);
  }

  Future<void> setEnabled(bool value) async {
    state = state.copyWith(enabled: value);
    await _persist();
  }

  Future<void> setStart(TimeOfDay start) async {
    state = state.copyWith(start: start);
    await _persist();
  }

  Future<void> setEnd(TimeOfDay end) async {
    state = state.copyWith(end: end);
    await _persist();
  }

  Future<void> _persist() async {
    final prefs = PreferencesService.instance;
    prefs.setScheduleEnabled(state.enabled);
    prefs.setScheduleStart(state.start);
    prefs.setScheduleEnd(state.end);
    await _scheduler.applySchedule(state);
  }
}
