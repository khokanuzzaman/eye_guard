import 'package:flutter/material.dart';

class IntensitySlider extends StatelessWidget {
  const IntensitySlider({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final double value;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Filter intensity',
              style: theme.textTheme.titleMedium,
            ),
            Text('${(value * 100).round()}%',
                style: theme.textTheme.bodySmall),
          ],
        ),
        Slider(
          min: 0,
          max: 1,
          value: value.clamp(0.0, 1.0).toDouble(),
          onChanged: onChanged,
          activeColor: theme.colorScheme.secondary,
          inactiveColor: theme.colorScheme.secondary.withOpacity(0.2),
        ),
      ],
    );
  }
}
