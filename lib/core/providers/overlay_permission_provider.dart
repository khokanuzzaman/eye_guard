import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/services/overlay_service.dart';

final overlayPermissionProvider = FutureProvider<bool>((ref) async {
  if (!Platform.isAndroid) return true;
  return OverlayService.instance.hasPermission();
});
