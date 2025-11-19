import 'package:flutter/material.dart';

class ScheduleModel {
  final TimeOfDay start;
  final TimeOfDay end;
  final bool enabled;

  const ScheduleModel({
    required this.start,
    required this.end,
    required this.enabled,
  });

  factory ScheduleModel.initial() => const ScheduleModel(
        start: TimeOfDay(hour: 22, minute: 0),
        end: TimeOfDay(hour: 6, minute: 0),
        enabled: false,
      );

  ScheduleModel copyWith({
    TimeOfDay? start,
    TimeOfDay? end,
    bool? enabled,
  }) {
    return ScheduleModel(
      start: start ?? this.start,
      end: end ?? this.end,
      enabled: enabled ?? this.enabled,
    );
  }

  /// Returns true if [time] is inside the configured schedule window.
  bool isWithinSchedule(TimeOfDay time) {
    final startMinutes = start.hour * 60 + start.minute;
    final endMinutes = end.hour * 60 + end.minute;
    final currentMinutes = time.hour * 60 + time.minute;

    if (startMinutes <= endMinutes) {
      // Same-day window.
      return currentMinutes >= startMinutes && currentMinutes <= endMinutes;
    } else {
      // Overnight window (e.g., 22:00 → 06:00).
      return currentMinutes >= startMinutes || currentMinutes <= endMinutes;
    }
  }

  bool get crossesMidnight {
    final startMinutes = start.hour * 60 + start.minute;
    final endMinutes = end.hour * 60 + end.minute;
    return startMinutes > endMinutes;
  }
}
