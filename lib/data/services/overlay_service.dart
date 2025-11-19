import 'dart:convert';
import 'dart:io';

import 'package:flutter_overlay_window/flutter_overlay_window.dart';

import '../../features/home/domain/eye_guard_state.dart';

class OverlayService {
  OverlayService._();

  static final OverlayService instance = OverlayService._();

  Future<void> initOverlay() async {
    if (!Platform.isAndroid) return;
    // Warm up listeners so the plugin is ready when showOverlay is invoked.
    FlutterOverlayWindow.overlayListener.listen((_) {});
  }

  Future<bool> hasPermission() async {
    if (!Platform.isAndroid) return false;
    return FlutterOverlayWindow.isPermissionGranted();
  }

  Future<bool> requestPermission() async {
    if (!Platform.isAndroid) {
      return false;
    }
    final granted = await FlutterOverlayWindow.requestPermission();
    return granted ?? false;
  }

  Future<void> showOverlay(EyeGuardState state) async {
    if (!Platform.isAndroid) return;
    if (!await hasPermission()) return;
    final isActive = await FlutterOverlayWindow.isActive();
    if (!isActive) {
      await FlutterOverlayWindow.showOverlay(
        enableDrag: false,
        overlayTitle: 'EyeGuard is protecting your eyes',
        overlayContent: 'Tap to manage from the EyeGuard app',
        flag: OverlayFlag.clickThrough,
        visibility: NotificationVisibility.visibilityPublic,
        alignment: OverlayAlignment.center,
        height: WindowSize.fullCover,
        width: WindowSize.matchParent,
      );
    }
    await updateOverlay(state.copyWith(enabled: true));
  }

  Future<void> updateOverlay(EyeGuardState state) async {
    if (!Platform.isAndroid) return;
    if (!await FlutterOverlayWindow.isActive()) return;
    final payload = jsonEncode(state.toOverlayPayload());
    await FlutterOverlayWindow.shareData(payload);
  }

  Future<void> hideOverlay() async {
    if (!Platform.isAndroid) return;
    if (await FlutterOverlayWindow.isActive()) {
      await FlutterOverlayWindow.closeOverlay();
    }
  }

  Future<bool> isOverlayActive() async {
    if (!Platform.isAndroid) return false;
    return FlutterOverlayWindow.isActive();
  }
}
