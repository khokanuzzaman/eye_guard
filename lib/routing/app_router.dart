import 'package:flutter/material.dart';

import '../features/home/presentation/home_screen.dart';
import '../features/onboarding/presentation/onboarding_screen.dart';
import '../features/reminders/presentation/reminders_screen.dart';
import '../features/schedule/presentation/schedule_screen.dart';
import '../features/settings/presentation/settings_screen.dart';

class AppRouter {
  static const home = '/';
  static const onboarding = '/onboarding';
  static const schedule = '/schedule';
  static const reminders = '/reminders';
  static const settings = '/settings';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case onboarding:
        return MaterialPageRoute(
          builder: (_) => const OnboardingScreen(),
          settings: settings,
        );
      case schedule:
        return MaterialPageRoute(
          builder: (_) => const ScheduleScreen(),
          settings: settings,
        );
      case reminders:
        return MaterialPageRoute(
          builder: (_) => const RemindersScreen(),
          settings: settings,
        );
      case AppRouter.settings:
        return MaterialPageRoute(
          builder: (_) => const SettingsScreen(),
          settings: settings,
        );
      case home:
      default:
        return MaterialPageRoute(
          builder: (_) => const HomeScreen(),
          settings: settings,
        );
    }
  }
}
