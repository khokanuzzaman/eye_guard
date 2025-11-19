import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/providers/overlay_permission_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/services/overlay_service.dart';
import '../../../routing/app_router.dart';
import '../../schedule/application/schedule_controller.dart';
import '../../schedule/domain/schedule_model.dart';
import '../application/eye_guard_controller.dart';
import '../domain/eye_guard_state.dart';
import '../domain/eye_protection_mode.dart';
import 'widgets/intensity_slider.dart';
import 'widgets/mode_chip.dart';
import 'widgets/protection_toggle_card.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(eyeGuardControllerProvider);
    final controller = ref.read(eyeGuardControllerProvider.notifier);
    final schedule = ref.watch(scheduleProvider);
    final overlayColor = AppTheme.overlayColorForMode(state.mode);
    final permissionAsync = ref.watch(overlayPermissionProvider);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'EyeGuard',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 2),
            Text(
              'Screen & Eye Protection',
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withOpacity(0.7),
                  ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Platform.isAndroid
            ? permissionAsync.when(
                data: (granted) {
                  if (!granted) {
                    return _OverlayPermissionView(
                      onRequestPermission: () async {
                        final granted =
                            await OverlayService.instance.requestPermission();
                        if (granted) {
                          ref.invalidate(overlayPermissionProvider);
                        }
                      },
                    );
                  }
                  return _HomeContent(
                    state: state,
                    controller: controller,
                    schedule: schedule,
                    overlayColor: overlayColor,
                  );
                },
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
                error: (_, __) => _OverlayPermissionView(
                  errorText: 'Unable to confirm overlay permission status.',
                  onRequestPermission: () async {
                    final granted =
                        await OverlayService.instance.requestPermission();
                    if (granted) {
                      ref.invalidate(overlayPermissionProvider);
                    }
                  },
                ),
              )
            : _HomeContent(
                state: state,
                controller: controller,
                schedule: schedule,
                overlayColor: overlayColor,
                showIosNotice: true,
              ),
      ),
    );
  }
}

class _HomeContent extends StatelessWidget {
  const _HomeContent({
    required this.state,
    required this.controller,
    required this.schedule,
    required this.overlayColor,
    this.showIosNotice = false,
  });

  final EyeGuardState state;
  final EyeGuardController controller;
  final ScheduleModel schedule;
  final Color overlayColor;
  final bool showIosNotice;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showIosNotice)
            const _IosLimitationsCard(),
          if (showIosNotice) const SizedBox(height: 16),
          ProtectionToggleCard(
            enabled: state.enabled,
            mode: state.mode,
            intensity: state.intensity,
            onToggle: (value) => controller.setEnabled(value),
          ),
          const SizedBox(height: 16),
          Text('Modes', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: ModeChip(
                  label: 'Day Mode',
                  selected: state.mode == EyeProtectionMode.day,
                  onTap: () => controller.setMode(EyeProtectionMode.day),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ModeChip(
                  label: 'Night Mode',
                  selected: state.mode == EyeProtectionMode.night,
                  onTap: () => controller.setMode(EyeProtectionMode.night),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ModeChip(
                  label: 'Custom',
                  selected: state.mode == EyeProtectionMode.custom,
                  onTap: () => controller.setMode(EyeProtectionMode.custom),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          IntensitySlider(
            value: state.intensity,
            onChanged: controller.setIntensity,
          ),
          const SizedBox(height: 16),
          _PreviewCard(
            overlayColor: overlayColor,
            intensity: state.intensity,
            enabled: state.enabled,
          ),
          const SizedBox(height: 24),
          _ScheduleHint(schedule: schedule),
          const SizedBox(height: 24),
          _QuickActions(),
          const SizedBox(height: 24),
          const _HelpCard(),
        ],
      ),
    );
  }
}

class _PreviewCard extends StatelessWidget {
  const _PreviewCard({
    required this.overlayColor,
    required this.intensity,
    required this.enabled,
  });

  final Color overlayColor;
  final double intensity;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Preview', style: Theme.of(context).textTheme.titleMedium),
                Text(
                  enabled ? 'Live' : 'Off',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              height: 200,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.backgroundDark, Color(0xFF1F2937)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: Colors.white.withOpacity(0.08),
                ),
              ),
              child: Stack(
                children: [
                  Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.phone_android,
                            size: 48, color: Colors.white),
                        const SizedBox(height: 8),
                        Text(
                          'Your screen with filter',
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: Colors.white,
                                  ),
                        ),
                      ],
                    ),
                  ),
                  if (enabled)
                    Container(
                      decoration: BoxDecoration(
                        color: overlayColor.withOpacity(intensity),
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScheduleHint extends StatelessWidget {
  const _ScheduleHint({required this.schedule});
  final ScheduleModel schedule;

  @override
  Widget build(BuildContext context) {
    final timeText =
        '${schedule.start.format(context)} → ${schedule.end.format(context)}';
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondary.withOpacity(0.12),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(
            Icons.schedule_rounded,
            color: Theme.of(context).colorScheme.secondary,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              schedule.enabled
                  ? 'Night protection is scheduled • $timeText'
                  : 'Schedule is off',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _ActionButton(
          icon: Icons.schedule,
          label: 'Schedule',
          onTap: () => Navigator.of(context).pushNamed(AppRouter.schedule),
        ),
        _ActionButton(
          icon: Icons.notifications_active,
          label: 'Reminders',
          onTap: () => Navigator.of(context).pushNamed(AppRouter.reminders),
        ),
        _ActionButton(
          icon: Icons.settings,
          label: 'Settings',
          onTap: () => Navigator.of(context).pushNamed(AppRouter.settings),
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 14),
          backgroundColor: AppColors.primary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        onPressed: onTap,
        icon: Icon(icon, color: Colors.white),
        label: Text(label, style: AppTextStyles.button),
      ),
    );
  }
}

class _OverlayPermissionView extends StatelessWidget {
  const _OverlayPermissionView({
    required this.onRequestPermission,
    this.errorText,
  });

  final Future<void> Function() onRequestPermission;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Icon(Icons.visibility_outlined,
              size: 64, color: Theme.of(context).colorScheme.secondary),
          const SizedBox(height: 24),
          Text(
            'Allow “Draw over other apps”',
            style: Theme.of(context).textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Text(
            'EyeGuard needs the overlay permission to dim the entire screen. '
            'Tap below to open Android settings and enable “Display over other apps”.',
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          if (errorText != null) ...[
            const SizedBox(height: 12),
            Text(
              errorText!,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: AppColors.warning),
              textAlign: TextAlign.center,
            ),
          ],
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: onRequestPermission,
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: const Text(
              'Allow Screen Overlay',
              style: AppTextStyles.button,
            ),
          ),
        ],
      ),
    );
  }
}

class _IosLimitationsCard extends StatelessWidget {
  const _IosLimitationsCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondary.withOpacity(0.15),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'System overlay isn’t supported on iOS',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(
            'You can still preview warm filters inside EyeGuard, but Apple does not '
            'allow us to dim the entire system. Try the same controls to see how the screen will look.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _HelpCard extends StatelessWidget {
  const _HelpCard();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'What does EyeGuard do?',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'EyeGuard adds a warm, dim overlay above every app to cut blue light. '
              'You can pause it anytime, and we never capture or read your screen content. '
              'Use the toggle above or the notification action to turn it off instantly.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
