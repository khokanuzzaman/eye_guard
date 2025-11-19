import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/reminders_controller.dart';

class RemindersScreen extends ConsumerWidget {
  const RemindersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(reminderSettingsProvider);
    final controller = ref.read(reminderSettingsProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Eye-care Reminders')),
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
                        'Enable Reminders',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Gentle nudges to rest your eyes.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                Switch.adaptive(
                  value: state.enabled,
                  onChanged: (value) {
                    controller.setEnabled(value);
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),
            Card(
              child: Column(
                children: [
                  ListTile(
                    title: const Text('20-20-20 Rule'),
                    subtitle: const Text(
                        'Every 20 minutes, look 20 feet away for 20 seconds.'),
                    trailing: _IntervalDropdown(
                      value: state.rule20Interval,
                      onChanged: (d) {
                        controller.setRule20Interval(d);
                      },
                    ),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    title: const Text('Blink Reminder'),
                    subtitle: const Text('Keep your eyes moist by blinking.'),
                    trailing: _IntervalDropdown(
                      value: state.blinkInterval,
                      onChanged: (d) {
                        controller.setBlinkInterval(d);
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Notifications can be turned off anytime from here or system settings.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _IntervalDropdown extends StatelessWidget {
  const _IntervalDropdown({
    required this.value,
    required this.onChanged,
  });

  final Duration value;
  final ValueChanged<Duration> onChanged;

  @override
  Widget build(BuildContext context) {
    final items = <Duration>[
      Duration.zero,
      const Duration(minutes: 20),
      const Duration(minutes: 40),
      const Duration(minutes: 60),
    ];
    return DropdownButton<Duration>(
      value: value.inMinutes == 0 ? Duration.zero : value,
      onChanged: (v) {
        if (v != null) onChanged(v);
      },
      items: items
          .map(
            (d) => DropdownMenuItem<Duration>(
              value: d,
              child: Text(_labelFor(d)),
            ),
          )
          .toList(),
    );
  }

  String _labelFor(Duration d) {
    if (d == Duration.zero) return 'Off';
    return 'Every ${d.inMinutes} min';
  }
}
