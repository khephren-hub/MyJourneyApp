import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../repositories/local_notification_scheduler.dart';

/// Offline `flutter_local_notifications` implementation of
/// [LocalNotificationScheduler].
class FlutterLocalNotificationScheduler implements LocalNotificationScheduler {
  FlutterLocalNotificationScheduler({FlutterLocalNotificationsPlugin? plugin})
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static const int dailyReminderNotificationId = 1001;
  static const String _channelId = 'myjourney_daily_reminder';
  static const String _channelName = 'Rappel quotidien';
  static const String _channelDescription =
      'Rappel local quotidien neutre pour les quêtes du jour.';

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  Future<void> _ensureInitialized() async {
    if (_initialized) return;
    tz_data.initializeTimeZones();
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    // Request iOS permissions strictly on explicit user opt-in, NOT on init.
    const darwinInit = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    await _plugin.initialize(
      const InitializationSettings(android: androidInit, iOS: darwinInit),
    );
    _initialized = true;
  }

  @override
  Future<bool> requestPermission() async {
    if (kIsWeb) return false;
    await _ensureInitialized();

    final androidImpl = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (androidImpl != null) {
      final granted = await androidImpl.requestNotificationsPermission();
      return granted ?? true;
    }

    final iosImpl = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    if (iosImpl != null) {
      final granted = await iosImpl.requestPermissions(
        alert: true,
        badge: false,
        sound: true,
      );
      return granted ?? false;
    }

    return true;
  }

  @override
  Future<void> scheduleDailyReminder({
    required DateTime scheduledLocalDateTime,
    required String body,
  }) async {
    if (kIsWeb) return;
    await _ensureInitialized();
    await _plugin.cancel(dailyReminderNotificationId);

    final scheduledTz = tz.TZDateTime.from(scheduledLocalDateTime, tz.local);
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: _channelDescription,
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
      ),
      iOS: DarwinNotificationDetails(),
    );

    await _plugin.zonedSchedule(
      dailyReminderNotificationId,
      'MyJourney',
      body,
      scheduledTz,
      details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  @override
  Future<void> cancelDailyReminder() async {
    if (kIsWeb) return;
    await _ensureInitialized();
    await _plugin.cancel(dailyReminderNotificationId);
  }

  @override
  Future<void> cancelAll() async {
    if (kIsWeb) return;
    await _ensureInitialized();
    await _plugin.cancelAll();
  }
}
