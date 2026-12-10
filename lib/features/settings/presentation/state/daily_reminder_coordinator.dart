import 'package:flutter/foundation.dart';

import '../../../../data/database/app_database.dart';
import '../../../../data/database/tables.dart';
import '../../../../data/repositories/local_notification_scheduler.dart';
import '../../../game_rules/domain/models/archetype.dart';

/// Coordinates the single neutral daily reminder notification.
///
/// Rules:
/// - Disabled by default, default time `19:00`, fixed neutral text:
///   `« Tes quêtes du jour sont prêtes. »`.
/// - Requests OS permission ONLY when the user toggles it ON.
/// - On every daily quest validation: if 0 active daily quests remain for
///   today, immediately cancels today's reminder and reschedules for tomorrow.
/// - If a new daily quest is added before today's reminder time, reschedules
///   for today.
class DailyReminderCoordinator extends ChangeNotifier {
  DailyReminderCoordinator({
    required this.database,
    required this.scheduler,
    DateTime Function()? clock,
    bool? isWebOverride,
  }) : _clock = clock ?? DateTime.now,
       _isWeb = isWebOverride ?? kIsWeb;

  static const int defaultHour = 19;
  static const int defaultMinute = 0;
  static const String fixedNeutralBody = 'Tes quêtes du jour sont prêtes.';
  static const String webUnsupportedMessage =
      'Les rappels quotidiens automatiques sont disponibles uniquement sur la '
      'version mobile installée (Android / iOS).';

  final AppDatabase database;
  final LocalNotificationScheduler scheduler;
  final DateTime Function() _clock;
  final bool _isWeb;

  bool get isSupportedOnPlatform => !_isWeb;

  bool _enabled = false;
  bool get enabled => _enabled;

  int _hour = defaultHour;
  int get hour => _hour;

  int _minute = defaultMinute;
  int get minute => _minute;

  DateTime? _scheduledAt;
  DateTime? get scheduledAt => _scheduledAt;

  String get formattedTime =>
      '${_hour.toString().padLeft(2, '0')}:${_minute.toString().padLeft(2, '0')}';

  /// Toggles the daily reminder. Requests OS permission ONLY when enabling.
  Future<bool> setEnabled(bool value) async {
    if (_isWeb) return false;
    if (!value) {
      _enabled = false;
      _scheduledAt = null;
      await scheduler.cancelDailyReminder();
      notifyListeners();
      return false;
    }

    final granted = await scheduler.requestPermission();
    if (!granted) {
      _enabled = false;
      _scheduledAt = null;
      notifyListeners();
      return false;
    }

    _enabled = true;
    await reconcile();
    return true;
  }

  /// Updates the reminder time and reschedules immediately if enabled.
  Future<void> setTime({required int hour, required int minute}) async {
    _hour = hour.clamp(0, 23);
    _minute = minute.clamp(0, 59);
    if (_enabled) {
      await reconcile();
    } else {
      notifyListeners();
    }
  }

  /// Reconciles the scheduled reminder with today's remaining active daily
  /// quests (called after every daily quest validation or activation).
  Future<void> reconcile() async {
    if (_isWeb || !_enabled) return;

    final now = _clock();
    final todayStr = _formatDate(now.toUtc());

    final activeQuests = await database.getActiveQuests();
    final activeDailyIds = activeQuests
        .where((q) => q.cadence == QuestCadence.daily.code)
        .map((q) => q.questId)
        .toSet();

    final todayEvents = await database.getEventsForLogicalDate(todayStr);
    final validatedTodayIds = todayEvents
        .where((e) => e.type == EventTypes.questValidated)
        .map((e) => e.entityId)
        .toSet();

    final remainingCount = activeDailyIds
        .where((id) => !validatedTodayIds.contains(id))
        .length;

    final todayTarget = DateTime(now.year, now.month, now.day, _hour, _minute);
    final tomorrowTarget = todayTarget.add(const Duration(days: 1));

    if (remainingCount == 0) {
      // All active daily quests for today are done: cancel today & schedule tomorrow.
      await scheduler.cancelDailyReminder();
      await scheduler.scheduleDailyReminder(
        scheduledLocalDateTime: tomorrowTarget,
        body: fixedNeutralBody,
      );
      _scheduledAt = tomorrowTarget;
    } else if (now.isBefore(todayTarget)) {
      // At least 1 daily quest remains and reminder time hasn't passed today.
      await scheduler.scheduleDailyReminder(
        scheduledLocalDateTime: todayTarget,
        body: fixedNeutralBody,
      );
      _scheduledAt = todayTarget;
    } else {
      await scheduler.scheduleDailyReminder(
        scheduledLocalDateTime: tomorrowTarget,
        body: fixedNeutralBody,
      );
      _scheduledAt = tomorrowTarget;
    }
    notifyListeners();
  }

  /// Resets reminder state when all local data is wiped.
  void resetOnWipe() {
    _enabled = false;
    _hour = defaultHour;
    _minute = defaultMinute;
    _scheduledAt = null;
    notifyListeners();
  }

  static String _formatDate(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
}
