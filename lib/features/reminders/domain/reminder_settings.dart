import 'package:flutter/material.dart';

@immutable
class ReminderSettings {
  final bool enabled;
  final Duration rule20Interval;
  final Duration blinkInterval;

  const ReminderSettings({
    required this.enabled,
    required this.rule20Interval,
    required this.blinkInterval,
  });

  factory ReminderSettings.initial() => const ReminderSettings(
        enabled: false,
        rule20Interval: Duration.zero,
        blinkInterval: Duration.zero,
      );

  ReminderSettings copyWith({
    bool? enabled,
    Duration? rule20Interval,
    Duration? blinkInterval,
  }) {
    return ReminderSettings(
      enabled: enabled ?? this.enabled,
      rule20Interval: rule20Interval ?? this.rule20Interval,
      blinkInterval: blinkInterval ?? this.blinkInterval,
    );
  }
}
