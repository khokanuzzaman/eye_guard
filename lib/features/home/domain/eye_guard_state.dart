import 'package:flutter/material.dart';

import 'eye_protection_mode.dart';

@immutable
class EyeGuardState {
  final bool enabled;
  final EyeProtectionMode mode;
  final double intensity; // 0-1 overlay strength

  const EyeGuardState({
    required this.enabled,
    required this.mode,
    required this.intensity,
  });

  factory EyeGuardState.initial() => const EyeGuardState(
        enabled: false,
        mode: EyeProtectionMode.day,
        intensity: 0.35,
      );

  EyeGuardState copyWith({
    bool? enabled,
    EyeProtectionMode? mode,
    double? intensity,
  }) {
    return EyeGuardState(
      enabled: enabled ?? this.enabled,
      mode: mode ?? this.mode,
      intensity: intensity ?? this.intensity,
    );
  }

  Map<String, dynamic> toOverlayPayload() => <String, dynamic>{
        'enabled': enabled,
        'mode': mode.name,
        'intensity': intensity,
      };

  static EyeGuardState fromPrefs({
    required bool enabled,
    required EyeProtectionMode mode,
    required double intensity,
  }) {
    return EyeGuardState(
      enabled: enabled,
      mode: mode,
      intensity: intensity,
    );
  }
}
