import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../domain/eye_protection_mode.dart';

class ProtectionToggleCard extends StatelessWidget {
  const ProtectionToggleCard({
    super.key,
    required this.enabled,
    required this.mode,
    required this.intensity,
    required this.onToggle,
  });

  final bool enabled;
  final EyeProtectionMode mode;
  final double intensity;
  final ValueChanged<bool> onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        enabled ? Icons.shield_moon : Icons.shield_outlined,
                        color:
                            enabled ? AppColors.success : theme.iconTheme.color,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Screen Filter',
                        style: theme.textTheme.headlineSmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    enabled ? 'Protection Active' : 'Protection Off',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: enabled
                          ? AppColors.success
                          : theme.textTheme.bodySmall?.color,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Mode: ${mode.label} · Intensity: ${(intensity * 100).round()}%',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            Switch.adaptive(
              value: enabled,
              onChanged: onToggle,
              activeColor: AppColors.secondary,
            ),
          ],
        ),
      ),
    );
  }
}
