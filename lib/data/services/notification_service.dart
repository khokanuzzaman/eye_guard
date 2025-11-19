import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

typedef NotificationActionHandler = Future<void> Function(
    NotificationResponse response);

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();
  static const int _overlayNotificationId = 1;
  static const int _reminderOccurrences = 6;
  static const List<int> _reminderBaseIds = [100, 200];

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;
  NotificationActionHandler? _actionHandler;

  Future<void> ensureInitialized(
      {NotificationActionHandler? actionHandler}) async {
    if (_initialized) return;
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    final settings =
        const InitializationSettings(android: androidInit, iOS: iosInit);
    await _plugin.initialize(
      settings,
      onDidReceiveNotificationResponse: (response) async {
        if (_actionHandler != null) {
          await _actionHandler!(response);
        }
      },
    );
    tzdata.initializeTimeZones();
    _actionHandler = actionHandler;
    _initialized = true;
  }

  Future<void> showOverlayStatusNotification() async {
    await ensureInitialized();
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'eyeguard_overlay',
        'EyeGuard Overlay',
        channelDescription: 'EyeGuard foreground overlay',
        importance: Importance.high,
        priority: Priority.high,
        ongoing: true,
        actions: <AndroidNotificationAction>[
          AndroidNotificationAction(
            'overlay_stop',
            'Turn Off Filter',
            showsUserInterface: true,
            cancelNotification: true,
          ),
        ],
      ),
      iOS: DarwinNotificationDetails(
        interruptionLevel: InterruptionLevel.critical,
      ),
    );
    await _plugin.show(
      _overlayNotificationId,
      'EyeGuard – Screen Protector',
      'EyeGuard is protecting your eyes',
      details,
      payload: 'overlay_running',
    );
  }

  Future<void> cancelOverlayStatusNotification() async {
    await ensureInitialized();
    await _plugin.cancel(_overlayNotificationId);
  }

  Future<void> scheduleReminder({
    required int id,
    required Duration interval,
    required String title,
    required String body,
  }) async {
    await ensureInitialized();
    final now = tz.TZDateTime.now(tz.local);
    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        'eyeguard_reminders',
        'EyeGuard Reminders',
        channelDescription: 'Gentle eye care reminders',
        importance: Importance.defaultImportance,
      ),
      iOS: const DarwinNotificationDetails(),
    );
    for (var i = 1; i <= _reminderOccurrences; i++) {
      final scheduled = now.add(Duration(minutes: interval.inMinutes * i));
      await _plugin.zonedSchedule(
        id + i,
        title,
        body,
        scheduled,
        details,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: null,
      );
    }
  }

  Future<void> cancelAllReminderNotifications() async {
    await ensureInitialized();
    for (final base in _reminderBaseIds) {
      for (var i = 1; i <= _reminderOccurrences; i++) {
        await _plugin.cancel(base + i);
      }
    }
  }
}
