import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/schedule_controller.dart';
import '../domain/schedule_model.dart';
import 'widgets/schedule_list_item.dart';

class ScheduleScreen extends ConsumerWidget {
  const ScheduleScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(scheduleProvider);
    final controller = ref.read(scheduleProvider.notifier);

    Future<void> pickStart() async {
      final value = await showTimePicker(
        context: context,
        initialTime: state.start,
      );
      if (value != null) controller.setStart(value);
    }

    Future<void> pickEnd() async {
      final value = await showTimePicker(
        context: context,
        initialTime: state.end,
      );
      if (value != null) controller.setEnd(value);
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Schedule')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Night Mode Schedule',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'EyeGuard will enable the warm filter automatically.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                Switch.adaptive(
                  value: state.enabled,
                  onChanged: controller.setEnabled,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: [
                  ScheduleListItem(
                    label: 'Start time',
                    value: _formatTime(context, state.start),
                    onTap: pickStart,
                  ),
                  const Divider(height: 1),
                  ScheduleListItem(
                    label: 'End time',
                    value: _formatTime(context, state.end),
                    onTap: pickEnd,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            if (state.enabled)
              _ScheduleStatus(state: state)
            else
              Text(
                'Schedule is disabled. Turn it on to automate Night Mode.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            const SizedBox(height: 12),
            Text(
              'EyeGuard will run quiet background alarms so the overlay switches on and off even when the app is closed.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(BuildContext context, TimeOfDay time) =>
      MaterialLocalizations.of(context).formatTimeOfDay(time);
}

class _ScheduleStatus extends StatelessWidget {
  const _ScheduleStatus({required this.state});
  final ScheduleModel state;

  @override
  Widget build(BuildContext context) {
    final now = TimeOfDay.now();
    final isActive = state.isWithinSchedule(now);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondary.withOpacity(0.14),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(
            isActive ? Icons.check_circle : Icons.access_time,
            color: isActive
                ? Colors.greenAccent
                : Theme.of(context).colorScheme.secondary,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              isActive
                  ? 'Night Mode is active right now.'
                  : 'We will switch to Night Mode at ${state.start.format(context)}.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}
