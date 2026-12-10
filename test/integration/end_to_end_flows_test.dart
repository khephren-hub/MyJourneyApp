import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myjourney/data/database/app_database.dart';
import 'package:myjourney/data/database/tables.dart';
import 'package:myjourney/data/repositories/local_notification_scheduler.dart';
import 'package:myjourney/features/game_rules/domain/models/archetype.dart';
import 'package:myjourney/features/game_rules/domain/models/badge.dart';
import 'package:myjourney/features/game_rules/domain/models/game_rules.dart';
import 'package:myjourney/features/home/presentation/pages/home_page.dart';
import 'package:myjourney/features/onboarding/presentation/pages/onboarding_flow_page.dart';
import 'package:myjourney/features/onboarding/presentation/widgets/avatar_2d_preview.dart';
import 'package:myjourney/features/settings/presentation/state/daily_reminder_coordinator.dart';
import 'package:myjourney/main.dart';

final class _RecordingNotificationScheduler
    implements LocalNotificationScheduler {
  int permissionRequests = 0;
  int cancelDailyCalls = 0;
  int cancelAllCalls = 0;
  final List<({DateTime at, String body})> scheduled = [];

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    return true;
  }

  @override
  Future<void> scheduleDailyReminder({
    required DateTime scheduledLocalDateTime,
    required String body,
  }) async {
    scheduled.add((at: scheduledLocalDateTime, body: body));
  }

  @override
  Future<void> cancelDailyReminder() async {
    cancelDailyCalls++;
  }

  @override
  Future<void> cancelAll() async {
    cancelAllCalls++;
  }
}

/// Registers the 4 end-to-end integration test scenarios.
///
/// Executed both on-device via `integration_test/app_integration_test.dart`
/// and on the host VM via `test/integration/end_to_end_flows_test.dart`.
void registerEndToEndFlows() {
  late GameRules rules;
  late ArchetypeCatalog archetypes;
  late BadgeCatalog badges;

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

  testWidgets(
    '1. Full flow: onboarding -> archetype -> quest validation -> XP gain & OVR update',
    (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final scheduler = _RecordingNotificationScheduler();
      final fixedNow = DateTime(2026, 12, 10, 10, 0);

      await tester.pumpWidget(
        MyJourneyApp(
          database: db,
          gameRules: rules,
          archetypeCatalog: archetypes,
          badgeCatalog: badges,
          notificationScheduler: scheduler,
          clock: () => fixedNow,
        ),
      );
      await tester.pumpAndSettle();

      // Permission must NOT be requested before the user enables the toggle.
      expect(scheduler.permissionRequests, 0);

      // Step 1 -> Step 3 (direct archetype choice).
      await tester.tap(find.text('Choisir directement mon archétype'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Athlète'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Confirmer Athlète'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Confirmer Athlète'));
      await tester.pumpAndSettle();

      // Step 4: select the first daily quest (VIG, medium = 20 XP) & finish.
      final vigDaily = archetypes
          .byId(ArchetypeId.athlete)
          .questFor(AttributeId.vig, QuestCadence.daily);
      await tester.scrollUntilVisible(
        find.text(vigDaily.title),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text(vigDaily.title));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Créer mon avatar et commencer'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Créer mon avatar et commencer'));
      await tester.pumpAndSettle();

      // Now on HomePage with 0 / 150 XP.
      expect(find.byType(HomePage), findsOneWidget);
      expect(find.text('0 / 150 XP'), findsOneWidget);

      // Validate the daily quest immediately in 1 tap.
      await tester.drag(find.byType(ListView), const Offset(0, -250));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Valider'));
      await tester.pumpAndSettle();

      // +20 XP credited and OVR updated (> 0).
      expect(find.text('+20 XP'), findsOneWidget);
      expect(find.text('20 / 150 XP'), findsOneWidget);
      expect(await db.getTotalXpForLogicalDate('2026-12-10'), 20);
    },
  );

  testWidgets('2. Blocks double validation and enforces the 150 XP daily cap', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final fixedNow = DateTime.utc(2026, 12, 10, 10, 0);

    await db.createPlayerProfile(
      archetype: ArchetypeId.athlete,
      avatarLayers: AvatarLayerPresets.defaultConfig,
      now: fixedNow,
    );
    // Pre-credit 140 XP today (10 XP remaining before the 150 XP cap).
    await db.appendEvent(
      type: EventTypes.questValidated,
      entityId: 'athlete.vig.monthly',
      xpCredited: 140,
      logicalDate: '2026-12-10',
      createdAt: fixedNow,
      idemKey: 'seed:140',
    );
    final vigDaily = archetypes
        .byId(ArchetypeId.athlete)
        .questFor(AttributeId.vig, QuestCadence.daily);
    await db.upsertActiveQuest(
      questId: vigDaily.id,
      source: QuestSource.native,
      attribute: vigDaily.attribute,
      cadence: vigDaily.cadence,
      difficulty: vigDaily.difficulty, // 20 base XP -> clamped to 10 XP!
      activatedAt: fixedNow,
    );

    await tester.pumpWidget(
      MyJourneyApp(
        database: db,
        gameRules: rules,
        archetypeCatalog: archetypes,
        badgeCatalog: badges,
        clock: () => fixedNow,
      ),
    );
    await tester.pumpAndSettle();

    await tester.drag(find.byType(ListView), const Offset(0, -250));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Valider'));
    await tester.pumpAndSettle();

    // Clamped to +10 XP (150 / 150 XP) and button removed (no double validation).
    expect(find.text('+10 XP'), findsOneWidget);
    expect(find.text('150 / 150 XP'), findsOneWidget);
    expect(find.text('Valider'), findsNothing);
    expect(
      find.textContaining('Plafond quotidien atteint (150 / 150 XP)'),
      findsOneWidget,
    );
    expect(await db.getTotalXpForLogicalDate('2026-12-10'), 150);

    // Direct duplicate event with same idem_key is also blocked at SQLite level.
    await expectLater(
      db.appendEvent(
        type: EventTypes.questValidated,
        entityId: vigDaily.id,
        xpCredited: 10,
        logicalDate: '2026-12-10',
        createdAt: fixedNow,
        idemKey: 'val:${vigDaily.id}:2026-12-10',
      ),
      throwsA(isA<SqliteException>()),
    );
  });

  testWidgets(
    '3. Automatically cancels today reminder when last daily quest is validated, '
    'and reschedules for today if a new daily quest is added before 19:00',
    (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final scheduler = _RecordingNotificationScheduler();
      final fixedNow = DateTime(2026, 12, 10, 10, 0); // 10:00 < 19:00

      await db.createPlayerProfile(
        archetype: ArchetypeId.athlete,
        avatarLayers: AvatarLayerPresets.defaultConfig,
        now: fixedNow,
      );
      final vigDaily = archetypes
          .byId(ArchetypeId.athlete)
          .questFor(AttributeId.vig, QuestCadence.daily);
      await db.upsertActiveQuest(
        questId: vigDaily.id,
        source: QuestSource.native,
        attribute: vigDaily.attribute,
        cadence: vigDaily.cadence,
        difficulty: vigDaily.difficulty,
        activatedAt: fixedNow,
      );

      await tester.pumpWidget(
        MyJourneyApp(
          database: db,
          gameRules: rules,
          archetypeCatalog: archetypes,
          badgeCatalog: badges,
          notificationScheduler: scheduler,
          clock: () => fixedNow,
        ),
      );
      await tester.pumpAndSettle();

      // Open Settings and enable « Rappel quotidien ».
      await tester.tap(find.byTooltip('Paramètres'));
      await tester.pumpAndSettle();

      expect(scheduler.permissionRequests, 0);
      await tester.tap(find.text('Rappel quotidien'));
      await tester.pumpAndSettle();

      expect(scheduler.permissionRequests, 1);
      expect(scheduler.scheduled.last.at, DateTime(2026, 12, 10, 19, 0));
      expect(
        scheduler.scheduled.last.body,
        DailyReminderCoordinator.fixedNeutralBody,
      );

      // Return to Home and validate the sole remaining daily quest.
      await tester.pageBack();
      await tester.pumpAndSettle();

      await tester.drag(find.byType(ListView), const Offset(0, -250));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Valider'));
      await tester.pumpAndSettle();

      // Today's reminder cancelled immediately and rescheduled for tomorrow 19:00.
      expect(scheduler.cancelDailyCalls, greaterThanOrEqualTo(1));
      expect(scheduler.scheduled.last.at, DateTime(2026, 12, 11, 19, 0));

      // Accept a new daily suggestion before 19:00 -> rescheduled for today 19:00!
      await tester.drag(find.byType(ListView), const Offset(0, 250));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Accepter').first);
      await tester.pumpAndSettle();

      expect(scheduler.scheduled.last.at, DateTime(2026, 12, 10, 19, 0));
    },
  );

  testWidgets(
    '4. Full GDPR wipe removes all custom_quests titles, cancels notifications and returns to onboarding',
    (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final scheduler = _RecordingNotificationScheduler();
      final fixedNow = DateTime.utc(2026, 12, 10, 10, 0);

      await db.createPlayerProfile(
        archetype: ArchetypeId.sage,
        avatarLayers: AvatarLayerPresets.defaultConfig,
        now: fixedNow,
      );
      await db.createCustomQuest(
        customId: 'custom_secret_01',
        title: 'Titre personnel confidentiel',
        attribute: AttributeId.ser,
        difficulty: XpDifficulty.easy,
        frequency: QuestCadence.daily,
        createdAt: fixedNow,
      );

      await tester.pumpWidget(
        MyJourneyApp(
          database: db,
          gameRules: rules,
          archetypeCatalog: archetypes,
          badgeCatalog: badges,
          notificationScheduler: scheduler,
          clock: () => fixedNow,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(HomePage), findsOneWidget);

      // Open Settings -> wipe all data.
      await tester.tap(find.byTooltip('Paramètres'));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Effacer toutes mes données'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Effacer toutes mes données'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Effacer définitivement'));
      await tester.pumpAndSettle();

      // Verify full GDPR erasure and return to onboarding.
      expect(scheduler.cancelAllCalls, 1);
      expect(await db.getCustomQuests(), isEmpty);
      expect(await db.getAllEvents(), isEmpty);
      expect(await db.getPlayerProfile(), isNull);
      expect(find.byType(OnboardingFlowPage), findsOneWidget);
    },
  );
}

void main() {
  registerEndToEndFlows();
}
