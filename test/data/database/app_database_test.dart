import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:myjourney/data/database/app_database.dart';
import 'package:myjourney/data/database/tables.dart';
import 'package:myjourney/features/game_rules/domain/models/archetype.dart';
import 'package:myjourney/features/game_rules/domain/models/attribute.dart';
import 'package:myjourney/features/game_rules/domain/models/xp_tier.dart';

void main() {
  late AppDatabase db;
  final now = DateTime.utc(2026, 12, 10, 20, 0);

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  group('player_profile (immutable archetype)', () {
    test('creates profile and allows updating 2D avatar layers only', () async {
      await db.createPlayerProfile(
        archetype: ArchetypeId.athlete,
        avatarLayers: const AvatarLayersConfig(
          baseLayer: 'body_01',
          hairLayer: 'hair_short_02',
          outfitLayer: 'kit_runner_01',
        ),
        now: now,
      );

      final initial = await db.getPlayerProfile();
      expect(initial, isNotNull);
      expect(initial!.archetypeId, 'athlete');
      expect(initial.avatarOutfitLayer, 'kit_runner_01');
      expect(initial.avatarAuraLayer, 'none');

      await db.updateAvatarLayers(
        avatarLayers: const AvatarLayersConfig(
          baseLayer: 'body_01',
          hairLayer: 'hair_short_02',
          outfitLayer: 'kit_pro_03',
          auraLayer: 'electric_blue_aura',
        ),
        now: now.add(const Duration(minutes: 5)),
      );

      final updated = await db.getPlayerProfile();
      expect(updated!.archetypeId, 'athlete');
      expect(updated.avatarOutfitLayer, 'kit_pro_03');
      expect(updated.avatarAuraLayer, 'electric_blue_aura');
    });

    test('SQLite trigger blocks any direct UPDATE of archetype_id', () async {
      await db.createPlayerProfile(
        archetype: ArchetypeId.sage,
        avatarLayers: const AvatarLayersConfig(
          baseLayer: 'body_02',
          hairLayer: 'hair_01',
          outfitLayer: 'robe_01',
        ),
        now: now,
      );

      await expectLater(
        db.customStatement(
          "UPDATE player_profile SET archetype_id = 'athlete' WHERE id = 1",
        ),
        throwsA(isA<SqliteException>()),
      );

      final profile = await db.getPlayerProfile();
      expect(profile!.archetypeId, 'sage');
    });
  });

  group('events (append-only, IDs & metrics only)', () {
    test(
      'appends events, enforces unique idem_key and sums logical_date XP',
      () async {
        await db.appendEvent(
          type: EventTypes.questValidated,
          entityId: 'athlete.vig.daily',
          xpCredited: 20,
          logicalDate: '2026-12-10',
          createdAt: now,
          idemKey: 'val:athlete.vig.daily:2026-12-10',
        );
        await db.appendEvent(
          type: EventTypes.questValidated,
          entityId: 'athlete.nut.daily',
          xpCredited: 10,
          logicalDate: '2026-12-10',
          createdAt: now.add(const Duration(minutes: 2)),
          idemKey: 'val:athlete.nut.daily:2026-12-10',
        );

        expect(await db.getTotalXpForLogicalDate('2026-12-10'), 30);

        // Duplicate idem_key is rejected.
        await expectLater(
          db.appendEvent(
            type: EventTypes.questValidated,
            entityId: 'athlete.vig.daily',
            xpCredited: 20,
            logicalDate: '2026-12-10',
            createdAt: now.add(const Duration(minutes: 3)),
            idemKey: 'val:athlete.vig.daily:2026-12-10',
          ),
          throwsA(isA<SqliteException>()),
        );
      },
    );

    test('rejects free text in entityId and negative XP', () async {
      expect(
        () => db.appendEvent(
          type: EventTypes.questValidated,
          entityId: 'Ma note personnelle libre',
          xpCredited: 10,
          logicalDate: '2026-12-10',
          createdAt: now,
          idemKey: 'idem_free_text',
        ),
        throwsArgumentError,
      );

      expect(
        () => db.appendEvent(
          type: EventTypes.questValidated,
          entityId: 'athlete.vig.daily',
          xpCredited: -10,
          logicalDate: '2026-12-10',
          createdAt: now,
          idemKey: 'idem_neg_xp',
        ),
        throwsArgumentError,
      );
    });

    test('SQLite triggers forbid UPDATE and DELETE on events', () async {
      final eventId = await db.appendEvent(
        type: EventTypes.badgeUnlocked,
        entityId: 'PHY-01',
        xpCredited: 0,
        logicalDate: '2026-12-10',
        createdAt: now,
        idemKey: 'badge:PHY-01',
      );

      await expectLater(
        db.customStatement(
          'UPDATE events SET xp_credited = 999 WHERE event_id = $eventId',
        ),
        throwsA(isA<SqliteException>()),
      );
      await expectLater(
        db.customStatement('DELETE FROM events WHERE event_id = $eventId'),
        throwsA(isA<SqliteException>()),
      );

      expect((await db.getAllEvents()).length, 1);
    });
  });

  group('custom_quests', () {
    test('creates, toggles and deletes valid custom quests', () async {
      await db.createCustomQuest(
        customId: 'custom_001',
        title: 'Boire 2L d\'eau',
        attribute: AttributeId.nut,
        difficulty: XpDifficulty.easy,
        frequency: QuestCadence.daily,
        createdAt: now,
      );

      final active = await db.getCustomQuests(activeOnly: true);
      expect(active.length, 1);
      expect(active.first.title, 'Boire 2L d\'eau');

      await db.setCustomQuestActive('custom_001', isActive: false);
      expect(await db.getCustomQuests(activeOnly: true), isEmpty);

      await db.deleteCustomQuest('custom_001');
      expect(await db.getCustomQuests(), isEmpty);
    });

    test('enforces title length (3–60), difficulty (easy/medium) and frequency (daily/weekly)', () async {
      // Title too short / too long.
      expect(
        () => db.createCustomQuest(
          customId: 'c_short',
          title: 'ab',
          attribute: AttributeId.vig,
          difficulty: XpDifficulty.easy,
          frequency: QuestCadence.daily,
          createdAt: now,
        ),
        throwsArgumentError,
      );
      expect(
        () => db.createCustomQuest(
          customId: 'c_long',
          title: 'a' * 61,
          attribute: AttributeId.vig,
          difficulty: XpDifficulty.easy,
          frequency: QuestCadence.daily,
          createdAt: now,
        ),
        throwsArgumentError,
      );

      // Hard / Epic difficulty rejected.
      expect(
        () => db.createCustomQuest(
          customId: 'c_hard',
          title: 'Course longue',
          attribute: AttributeId.vig,
          difficulty: XpDifficulty.hard,
          frequency: QuestCadence.daily,
          createdAt: now,
        ),
        throwsArgumentError,
      );

      // Monthly frequency rejected.
      expect(
        () => db.createCustomQuest(
          customId: 'c_monthly',
          title: 'Défi mensuel perso',
          attribute: AttributeId.str,
          difficulty: XpDifficulty.medium,
          frequency: QuestCadence.monthly,
          createdAt: now,
        ),
        throwsArgumentError,
      );

      // SQLite CHECK constraints also reject bypassing Dart validation.
      await expectLater(
        db.customStatement(
          "INSERT INTO custom_quests (custom_id, title, attribute, difficulty, frequency, is_active, created_at) "
          "VALUES ('raw_bad', 'OK title', 'VIG', 'epic', 'daily', 1, 0)",
        ),
        throwsA(isA<SqliteException>()),
      );
    });
  });

  group('active_quests & daily_suggestions', () {
    test(
      'tracks active quests and daily/monthly suggestions lifecycle',
      () async {
        await db.upsertActiveQuest(
          questId: 'athlete.vig.daily',
          source: QuestSource.native,
          attribute: AttributeId.vig,
          cadence: QuestCadence.daily,
          difficulty: XpDifficulty.medium,
          activatedAt: now,
        );
        expect((await db.getActiveQuests()).length, 1);

        await db.deactivateQuest('athlete.vig.daily');
        expect(await db.getActiveQuests(), isEmpty);

        final dailyId = await db.recordSuggestion(
          logicalDate: '2026-12-10',
          cadence: QuestCadence.daily,
          questId: 'athlete.vig.daily',
          score: 0.60,
          createdAt: now,
        );
        await db.recordSuggestion(
          logicalDate: '2026-12-10',
          cadence: QuestCadence.monthly,
          questId: 'athlete.vig.monthly',
          score: 0.60,
          createdAt: now,
        );

        // Duplicate (logical_date, cadence) is rejected.
        await expectLater(
          db.recordSuggestion(
            logicalDate: '2026-12-10',
            cadence: QuestCadence.daily,
            questId: 'athlete.nut.daily',
            score: 0.40,
            createdAt: now,
          ),
          throwsA(isA<SqliteException>()),
        );

        await db.respondToSuggestion(
          suggestionId: dailyId,
          status: SuggestionStatus.accepted,
          respondedAt: now.add(const Duration(minutes: 1)),
        );

        final rows = await db.getSuggestionsForDate('2026-12-10');
        expect(rows.length, 2);
        final accepted = rows.firstWhere((r) => r.suggestionId == dailyId);
        expect(accepted.status, SuggestionStatus.accepted);
        expect(accepted.respondedAt, isNotNull);
      },
    );
  });
}
