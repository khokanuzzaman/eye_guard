import 'package:flutter/material.dart';

/// Draws a warm overlay above the app content while letting taps pass through.
class ScreenFilterOverlay extends StatelessWidget {
  const ScreenFilterOverlay({
    super.key,
    required this.enabled,
    required this.overlayColor,
    required this.intensity,
    required this.child,
  });

  final bool enabled;
  final Color overlayColor;
  final double intensity;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final clampedIntensity = intensity.clamp(0.0, 1.0).toDouble();
    return Stack(
      children: [
        child,
        if (enabled)
          IgnorePointer(
            ignoring: true,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              color: overlayColor.withOpacity(clampedIntensity),
            ),
          ),
      ],
    );
  }
}
