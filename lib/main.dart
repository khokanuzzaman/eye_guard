import 'dart:async';
import 'dart:io';

import 'package:android_alarm_manager_plus/android_alarm_manager_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/screen_filter_overlay.dart';
import 'data/local/preferences_service.dart';
import 'data/services/notification_service.dart';
import 'data/services/overlay_service.dart';
import 'features/home/application/eye_guard_controller.dart';
import 'features/reminders/application/reminders_controller.dart';
import 'features/settings/domain/settings_model.dart';
import 'features/settings/application/settings_controller.dart';
import 'routing/app_router.dart';
import 'overlay_entrypoint.dart' as overlay_entry;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await PreferencesService.instance.init();
  await AndroidAlarmManager.initialize();
  await OverlayService.instance.initOverlay();
  await NotificationService.instance.ensureInitialized(
    actionHandler: (response) async {
      if (response.actionId == 'overlay_stop') {
        await OverlayService.instance.hideOverlay();
        await PreferencesService.instance.setEyeEnabled(false);
        await NotificationService.instance.cancelOverlayStatusNotification();
      }
    },
  );
  runApp(const ProviderScope(child: EyeGuardApp()));
}

@pragma('vm:entry-point')
void overlayMain() {
  overlay_entry.overlayMain();
}

class EyeGuardApp extends ConsumerStatefulWidget {
  const EyeGuardApp({super.key});

  @override
  ConsumerState<EyeGuardApp> createState() => _EyeGuardAppState();
}

class _EyeGuardAppState extends ConsumerState<EyeGuardApp> {
  bool _loadingPrefs = true;
  bool _showOnboarding = false;

  @override
  void initState() {
    super.initState();
    unawaited(_bootstrap());
  }

  Future<void> _bootstrap() async {
    // Restore onboarding flag early.
    final seen = PreferencesService.instance.getHasSeenOnboarding();
    setState(() {
      _showOnboarding = !seen;
      _loadingPrefs = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loadingPrefs) {
      return const MaterialApp(
        home: Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    final settings = ref.watch(settingsProvider);
    // Force reminder provider to initialize on start.
    final _ = ref.watch(reminderSettingsProvider);
    final homeState = ref.watch(eyeGuardControllerProvider);
    final overlayColor = AppTheme.overlayColorForMode(homeState.mode);

    return MaterialApp(
      title: 'EyeGuard – Screen Protector',
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: settings.themePreference.toThemeMode(),
      debugShowCheckedModeBanner: false,
      initialRoute: _showOnboarding ? AppRouter.onboarding : AppRouter.home,
      onGenerateRoute: AppRouter.onGenerateRoute,
      builder: (context, child) {
        // Stack the warm overlay above every screen inside the app only.
        final showPreview = !Platform.isAndroid && homeState.enabled;
        return ScreenFilterOverlay(
          enabled: showPreview,
          overlayColor: overlayColor,
          intensity: homeState.intensity,
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}
