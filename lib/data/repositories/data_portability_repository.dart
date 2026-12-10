import 'dart:convert';

import '../database/app_database.dart';
import 'local_notification_scheduler.dart';
import 'player_state_repository.dart';

/// Handles GDPR data portability (`exportDataToJson`) and full local erasure
/// (`wipeAllData`), 100 % offline.
class DataPortabilityRepository {
  DataPortabilityRepository({
    required this.database,
    required this.playerStateRepository,
    this.notificationScheduler = const NoOpLocalNotificationScheduler(),
  });

  static const int exportSchemaVersion = 1;

  final AppDatabase database;
  final PlayerStateRepository playerStateRepository;
  final LocalNotificationScheduler notificationScheduler;

  /// Exports all local user data (profile, replayed progression, append-only
  /// events, custom quests, active quests, and suggestions) as a formatted
  /// JSON string for GDPR portability.
  Future<String> exportDataToJson({DateTime? exportedAt}) async {
    final profile = await database.getPlayerProfile();
    final state = await playerStateRepository.replayPlayerState();
    final events = await database.getAllEvents();
    final customQuests = await database.getCustomQuests();
    final trackedQuests = await database.getAllTrackedQuests();
    final suggestions = await database.getAllSuggestions();

    final payload = <String, Object?>{
      'schemaVersion': exportSchemaVersion,
      'exportedAt': (exportedAt ?? DateTime.now()).toUtc().toIso8601String(),
      'playerProfile': profile == null
          ? null
          : {
              'archetypeId': profile.archetypeId,
              'avatarLayers': {
                'base': profile.avatarBaseLayer,
                'hair': profile.avatarHairLayer,
                'outfit': profile.avatarOutfitLayer,
                'accessory': profile.avatarAccessoryLayer,
                'aura': profile.avatarAuraLayer,
                'background': profile.avatarBackgroundLayer,
              },
              'createdAt': profile.createdAt.toUtc().toIso8601String(),
              'updatedAt': profile.updatedAt.toUtc().toIso8601String(),
            },
      'replayedState': state == null
          ? null
          : {
              'ovr': state.progression.ovr,
              'ovrTier': state.progression.ovrTier.id.code,
              'totalQuestsValidated': state.totalQuestsValidated,
              'activeDaysCount': state.activeDaysCount,
              'xpByAttribute': {
                for (final e in state.xpByAttribute.entries)
                  e.key.code: e.value,
              },
              'levelsByAttribute': {
                for (final e in state.progression.attributes.entries)
                  e.key.code: e.value.level,
              },
              'badgeSpherePoints': {
                for (final e in state.badgeSpherePoints.entries)
                  e.key.code: e.value,
              },
              'unlockedBadges': state.unlockedBadges
                  .map((b) => b.id)
                  .toList(growable: false),
              'equippedBadges': state.equippedBadgeIds.toList(growable: false),
            },
      'events': [
        for (final e in events)
          {
            'eventId': e.eventId,
            'type': e.type,
            'entityId': e.entityId,
            'xpCredited': e.xpCredited,
            'logicalDate': e.logicalDate,
            'createdAt': e.createdAt.toUtc().toIso8601String(),
            'idemKey': e.idemKey,
          },
      ],
      'customQuests': [
        for (final q in customQuests)
          {
            'customId': q.customId,
            'title': q.title,
            'attribute': q.attribute,
            'difficulty': q.difficulty,
            'frequency': q.frequency,
            'isActive': q.isActive,
            'createdAt': q.createdAt.toUtc().toIso8601String(),
          },
      ],
      'activeQuests': [
        for (final q in trackedQuests)
          {
            'questId': q.questId,
            'source': q.source,
            'attribute': q.attribute,
            'cadence': q.cadence,
            'difficulty': q.difficulty,
            'serFocus': q.serFocus,
            'isActive': q.isActive,
            'activatedAt': q.activatedAt.toUtc().toIso8601String(),
          },
      ],
      'dailySuggestions': [
        for (final s in suggestions)
          {
            'suggestionId': s.suggestionId,
            'logicalDate': s.logicalDate,
            'cadence': s.cadence,
            'questId': s.questId,
            'score': s.score,
            'status': s.status,
            'createdAt': s.createdAt.toUtc().toIso8601String(),
            'respondedAt': s.respondedAt?.toUtc().toIso8601String(),
          },
      ],
    };

    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  /// Wipes every local table (including free-text titles in `custom_quests`
  /// and the `events` log) and cancels all scheduled local notifications,
  /// returning the application to a clean onboarding state.
  Future<void> wipeAllData() async {
    await database.wipeAllTables();
    await notificationScheduler.cancelAll();
  }
}
