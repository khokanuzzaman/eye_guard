import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_overlay_window/flutter_overlay_window.dart';

import 'core/theme/app_theme.dart';
import 'features/home/domain/eye_protection_mode.dart';

@pragma('vm:entry-point')
void overlayMain() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const _OverlayApp());
}

class _OverlayApp extends StatefulWidget {
  const _OverlayApp();

  @override
  State<_OverlayApp> createState() => _OverlayAppState();
}

class _OverlayAppState extends State<_OverlayApp> {
  late StreamSubscription<dynamic> _subscription;
  Color _color = AppTheme.overlayColorForMode(EyeProtectionMode.night);
  double _intensity = 0.5;
  bool _enabled = true;

  @override
  void initState() {
    super.initState();
    _subscription = FlutterOverlayWindow.overlayListener.listen(_handleEvent);
  }

  void _handleEvent(dynamic event) {
    if (event == null) return;
    try {
      final Map<String, dynamic> data = event is String
          ? Map<String, dynamic>.from(jsonDecode(event) as Map)
          : Map<String, dynamic>.from(event as Map);
      setState(() {
        _enabled = data['enabled'] as bool? ?? _enabled;
        final modeName = data['mode'] as String? ?? EyeProtectionMode.night.name;
        final mode =
            EyeProtectionMode.values.firstWhere((m) => m.name == modeName);
        _color = AppTheme.overlayColorForMode(mode);
        _intensity =
            (data['intensity'] as num?)?.toDouble().clamp(0.0, 1.0) ?? _intensity;
      });
    } catch (_) {
      // Ignore malformed payloads.
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _enabled
        ? _color.withOpacity(_intensity.clamp(0, 1))
        : Colors.transparent;
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.transparent,
        body: IgnorePointer(
          ignoring: true,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            color: color,
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
