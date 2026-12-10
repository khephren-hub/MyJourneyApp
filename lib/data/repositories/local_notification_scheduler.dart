/// Abstraction over local OS notification scheduling (100 % offline).
abstract interface class LocalNotificationScheduler {
  /// Requests OS notification permission (Android 13+ `POST_NOTIFICATIONS` /
  /// iOS alert authorization). Must be called ONLY when the user explicitly
  /// enables the daily reminder toggle.
  Future<bool> requestPermission();

  /// Schedules the single daily reminder at [scheduledLocalDateTime] with the
  /// fixed neutral [body] text.
  Future<void> scheduleDailyReminder({
    required DateTime scheduledLocalDateTime,
    required String body,
  });

  /// Cancels the pending daily reminder notification.
  Future<void> cancelDailyReminder();

  /// Cancels all scheduled local notifications (used on GDPR full wipe).
  Future<void> cancelAll();
}

/// Default no-op implementation used in headless tests or unsupported hosts.
final class NoOpLocalNotificationScheduler
    implements LocalNotificationScheduler {
  const NoOpLocalNotificationScheduler();

  @override
  Future<bool> requestPermission() async => true;

  @override
  Future<void> scheduleDailyReminder({
    required DateTime scheduledLocalDateTime,
    required String body,
  }) async {}

  @override
  Future<void> cancelDailyReminder() async {}

  @override
  Future<void> cancelAll() async {}
}
