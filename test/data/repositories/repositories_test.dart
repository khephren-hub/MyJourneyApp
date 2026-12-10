import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:myjourney/data/database/app_database.dart';
import 'package:myjourney/data/database/tables.dart';
import 'package:myjourney/data/repositories/data_portability_repository.dart';
import 'package:myjourney/data/repositories/local_notification_scheduler.dart';
import 'package:myjourney/data/repositories/player_state_repository.dart';
import 'package:myjourney/features/game_rules/domain/models/archetype.dart';
import 'package:myjourney/features/game_rules/domain/models/badge.dart';
import 'package:myjourney/features/game_rules/domain/models/game_rules.dart';

final class _SpyNotificationScheduler implements LocalNotificationScheduler {
  int cancelAllCalls = 0;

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
  Future<void> cancelAll() async {
    cancelAllCalls++;
  }
}

void main() {
  late GameRules rules;
  late ArchetypeCatalog archetypes;
  late BadgeCatalog badges;
  late AppDatabase db;
  late PlayerStateRepository stateRepo;
  late _SpyNotificationScheduler notifications;
  late DataPortabilityRepository portabilityRepo;

  final now = DateTime.utc(2026, 12, 10, 20, 0);

  setUpAll(() {
    rules = GameRules.fromJsonString(
      File('assets/config/rules.json').readAsStringSync(),
    );
    archetypes = ArchetypeCatalog.fromJsonString(
      File('assets/config/archetypes.json').readAsStringSync(),
    );
    badges = BadgeCatalog.fromJsonString(
      File('assets/config/badges.json').readAsStringSync(),
    );
  });

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    notifications = _SpyNotificationScheduler();
    stateRepo = PlayerStateRepository(
      database: db,
      rules: rules,
      archetypes: archetypes,
      badges: badges,
    );
    portabilityRepo = DataPortabilityRepository(
      database: db,
      playerStateRepository: stateRepo,
      notificationScheduler: notifications,
    );
  });

  tearDown(() async {
    await db.close();
  });

  Future<void> seedSamplePlayer() async {
    await db.createPlayerProfile(
      archetype: ArchetypeId.athlete,
      avatarLayers: const AvatarLayersConfig(
        baseLayer: 'body_01',
        hairLayer: 'hair_01',
        outfitLayer: 'kit_01',
      ),
      now: now,
    );
    await db.createCustomQuest(
      customId: 'custom_001',
      title: 'Faire 10 pompes au réveil',
      attribute: AttributeId.vig,
      difficulty: XpDifficulty.easy,
      frequency: QuestCadence.daily,
      createdAt: now,
    );
    await db.upsertActiveQuest(
      questId: 'custom_001',
      source: QuestSource.custom,
      attribute: AttributeId.vig,
      cadence: QuestCadence.daily,
      difficulty: XpDifficulty.easy,
      activatedAt: now,
    );
    await db.recordSuggestion(
      logicalDate: '2026-12-10',
      cadence: QuestCadence.daily,
      questId: 'athlete.vig.daily',
      score: 0.60,
      createdAt: now,
    );

    // 1) Native VIG weekly (hard = 40 base XP) -> Athlete PHY 1.00 => +40 PHY pts.
    await db.appendEvent(
      type: EventTypes.questValidated,
      entityId: 'athlete.vig.weekly',
      xpCredited: 40,
      logicalDate: '2026-12-09',
      createdAt: now,
      idemKey: 'val:athlete.vig.weekly:2026-12-09',
    );
    // 2) Custom VIG daily (easy = 10 base XP) -> Athlete PHY 1.00 => +10 PHY pts (total 50 -> PHY-01!).
    await db.appendEvent(
      type: EventTypes.questValidated,
      entityId: 'custom_001',
      xpCredited: 10,
      logicalDate: '2026-12-10',
      createdAt: now.add(const Duration(minutes: 15)),
      idemKey: 'val:custom_001:2026-12-10',
    );
    // 3) Native REC weekly (hard = 40 base XP) -> PHY 20×1.00=20, MEN 20×0.60=12.
    await db.appendEvent(
      type: EventTypes.questValidated,
      entityId: 'athlete.rec.weekly',
      xpCredited: 40,
      logicalDate: '2026-12-10',
      createdAt: now.add(const Duration(minutes: 20)),
      idemKey: 'val:athlete.rec.weekly:2026-12-10',
    );
    // 4) Native SAV daily (easy = 10 base XP) -> INT 10×0.60=6.
    await db.appendEvent(
      type: EventTypes.questValidated,
      entityId: 'athlete.sav.daily',
      xpCredited: 10,
      logicalDate: '2026-12-10',
      createdAt: now.add(const Duration(minutes: 25)),
      idemKey: 'val:athlete.sav.daily:2026-12-10',
    );
    await db.appendEvent(
      type: EventTypes.badgeEquipped,
      entityId: 'PHY-01',
      xpCredited: 0,
      logicalDate: '2026-12-10',
      createdAt: now.add(const Duration(minutes: 26)),
      idemKey: 'equip:PHY-01',
    );
  }

  group('PlayerStateRepository (event replay)', () {
    test('reports onboarding required before profile creation', () async {
      expect(await stateRepo.isOnboardingRequired(), isTrue);
      expect(await stateRepo.replayPlayerState(), isNull);
    });

    test('replays events deterministically to compute XP, levels, OVR and unlocked badges', () async {
      await seedSamplePlayer();

      expect(await stateRepo.isOnboardingRequired(), isFalse);

      final state = await stateRepo.replayPlayerState();
      expect(state, isNotNull);
      expect(state!.archetype.id, ArchetypeId.athlete);
      expect(state.totalQuestsValidated, 4);
      expect(state.activeDaysCount, 2);
      expect(state.replayedEventCount, 5);

      // Replayed XP per attribute.
      expect(state.xpByAttribute[AttributeId.vig], 50);
      expect(state.xpByAttribute[AttributeId.rec], 40);
      expect(state.xpByAttribute[AttributeId.sav], 10);
      expect(state.xpByAttribute[AttributeId.nut], 0);

      // Replayed Affinity Circle sphere points.
      expect(state.badgeSpherePoints[BadgeSphere.phy], 70.0); // 40 + 10 + 20
      expect(state.badgeSpherePoints[BadgeSphere.men], 12.0); // 20 × 0.60
      expect(state.badgeSpherePoints[BadgeSphere.intellect], 6.0); // 10 × 0.60
      expect(state.badgeSpherePoints[BadgeSphere.dis], 0.0);
      expect(state.badgeSpherePoints[BadgeSphere.soc], 0.0);

      // PHY-01 (50 pts) is unlocked automatically by replay.
      expect(state.unlockedBadges.map((b) => b.id), ['PHY-01']);
      expect(state.equippedBadgeIds, {'PHY-01'});
      expect(state.progression.ovr, greaterThan(0));

      // Second replay produces identical derived progression.
      final secondReplay = await stateRepo.replayPlayerState();
      expect(secondReplay!.progression, state.progression);
      expect(secondReplay.xpByAttribute, state.xpByAttribute);
      expect(secondReplay.badgeSpherePoints, state.badgeSpherePoints);
    });
  });

  group('DataPortabilityRepository (GDPR export & wipe)', () {
    test('exportDataToJson includes profile, replayed state, events, custom quests and suggestions', () async {
      await seedSamplePlayer();

      final rawJson = await portabilityRepo.exportDataToJson(exportedAt: now);
      final decoded = jsonDecode(rawJson) as Map<String, dynamic>;

      expect(decoded['schemaVersion'], 1);
      expect(decoded['exportedAt'], '2026-12-10T20:00:00.000Z');
      expect((decoded['playerProfile'] as Map)['archetypeId'], 'athlete');
      expect((decoded['replayedState'] as Map)['unlockedBadges'], ['PHY-01']);
      expect((decoded['events'] as List).length, 5);
      expect((decoded['customQuests'] as List).length, 1);
      expect(
        ((decoded['customQuests'] as List).first as Map)['title'],
        'Faire 10 pompes au réveil',
      );
      expect((decoded['activeQuests'] as List).length, 1);
      expect((decoded['dailySuggestions'] as List).length, 1);
    });

    test('wipeAllData clears all tables, removes custom quest titles, cancels notifications and restores triggers', () async {
      await seedSamplePlayer();

      await portabilityRepo.wipeAllData();

      // Local notifications cancelled.
      expect(notifications.cancelAllCalls, 1);

      // App returned to clean onboarding state.
      expect(await stateRepo.isOnboardingRequired(), isTrue);
      expect(await stateRepo.replayPlayerState(), isNull);

      // Every table is empty (including free-text titles in custom_quests).
      expect(await db.getPlayerProfile(), isNull);
      expect(await db.getAllEvents(), isEmpty);
      expect(await db.getCustomQuests(), isEmpty);
      expect(await db.getAllTrackedQuests(), isEmpty);
      expect(await db.getAllSuggestions(), isEmpty);

      // Append-only triggers on `events` are still active after wipe.
      final id = await db.appendEvent(
        type: EventTypes.avatarCreated,
        entityId: 'student',
        xpCredited: 0,
        logicalDate: '2026-12-11',
        createdAt: now.add(const Duration(days: 1)),
        idemKey: 'avatar:student:fresh',
      );
      await expectLater(
        db.customStatement('DELETE FROM events WHERE event_id = $id'),
        throwsA(isA<SqliteException>()),
      );
    });
  });
}
