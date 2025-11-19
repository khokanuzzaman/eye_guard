enum EyeProtectionMode { day, night, custom }

extension EyeProtectionModeLabel on EyeProtectionMode {
  String get label {
    switch (this) {
      case EyeProtectionMode.day:
        return 'Day Mode';
      case EyeProtectionMode.night:
        return 'Night Mode';
      case EyeProtectionMode.custom:
        return 'Custom';
    }
  }
}
