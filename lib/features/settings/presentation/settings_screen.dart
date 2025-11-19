import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/overlay_permission_provider.dart';
import '../../../data/services/overlay_service.dart';
import '../application/settings_controller.dart';
import '../domain/settings_model.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(settingsProvider);
    final controller = ref.read(settingsProvider.notifier);
    final overlayPermission = ref.watch(overlayPermissionProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Start protection on app launch'),
            subtitle: const Text('Enable filter automatically when EyeGuard opens.'),
            value: state.startOnLaunch,
            onChanged: controller.setStartOnLaunch,
          ),
          const SizedBox(height: 8),
          Text('Theme', style: Theme.of(context).textTheme.titleMedium),
          ...ThemePreference.values.map(
            (pref) => RadioListTile<ThemePreference>(
              value: pref,
              groupValue: state.themePreference,
              title: Text(pref.label),
              onChanged: (v) {
                if (v != null) controller.setThemePreference(v);
              },
            ),
          ),
          const Divider(height: 32),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Overlay permission'),
            subtitle: overlayPermission.when(
              data: (granted) => Text(
                granted
                    ? 'Allowed • EyeGuard can dim the entire screen.'
                    : 'Not granted • Tap below to open system settings.',
              ),
              loading: () => const Text('Checking permission…'),
              error: (_, __) => const Text('Unable to read permission status.'),
            ),
            trailing: ElevatedButton(
              onPressed: () async {
                final granted = await OverlayService.instance.requestPermission();
                if (granted) {
                  ref.invalidate(overlayPermissionProvider);
                }
              },
              child: const Text('Open'),
            ),
          ),
          const Divider(height: 32),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('About EyeGuard'),
            subtitle: const Text('Version 1.0.0'),
            trailing: const Icon(Icons.info_outline),
            onTap: () => _showAbout(context),
          ),
        ],
      ),
    );
  }

  void _showAbout(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'EyeGuard – Screen Protector',
      applicationVersion: '1.0.0',
      children: const [
        Text(
          'A warm overlay, schedules, and reminders to reduce blue light strain.'
        ),
      ],
    );
  }
}
