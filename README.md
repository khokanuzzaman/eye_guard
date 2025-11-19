# EyeGuard – Screen Protector

Warm, eye-friendly overlay with scheduling and reminders built with Flutter + Riverpod.

## Features
- Day/Night/Custom screen filter with extra dimming preview inside the app.
- Night Mode scheduler with start/end times.
- Eye-care reminders (20-20-20 rule, blink reminders) using local notifications.
- Onboarding, theme controls, and start-on-launch toggle with SharedPreferences persistence.

## Run it
1. Install Flutter (latest stable) and run `flutter pub get`.
2. Launch with `flutter run` (Android is required for the full system overlay experience).
3. On Android, grant the “Draw over other apps” permission when prompted so the warm overlay can cover the entire screen. A persistent notification keeps the foreground service alive and lets you quickly turn the filter off.
4. Configure intensity, Day/Night/Custom modes, schedules, and eye-care reminders right from the Home screen. The scheduler uses Android Alarm Manager so Night Mode toggles even if the app is closed.
5. On iOS you’ll see an in-app preview only (Apple does not allow full-screen overlays), but you can still explore the controls and reminders.
