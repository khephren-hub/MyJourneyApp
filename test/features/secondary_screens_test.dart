import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myjourney/core/theme/app_theme.dart';
import 'package:myjourney/data/database/app_database.dart';
import 'package:myjourney/data/database/tables.dart';
import 'package:myjourney/data/repositories/player_state_repository.dart';
import 'package:myjourney/features/badges/presentation/pages/badges_page.dart';
import 'package:myjourney/features/badges/presentation/state/badges_controller.dart';
import 'package:myjourney/features/game_rules/domain/models/archetype.dart';
import 'package:myjourney/features/game_rules/domain/models/badge.dart';
import 'package:myjourney/features/game_rules/domain/models/game_rules.dart';
import 'package:myjourney/features/onboarding/presentation/widgets/avatar_2d_preview.dart';
import 'package:myjourney/features/player/presentation/pages/player_page.dart';
import 'package:myjourney/features/player/presentation/state/player_controller.dart';
import 'package:myjourney/features/player/presentation/widgets/full_body_avatar_2d.dart';
import 'package:myjourney/features/quests/presentation/pages/quests_page.dart';
import 'package:myjourney/features/quests/presentation/state/quests_controller.dart';

void main() {
  late GameRules rules;
  late ArchetypeCatalog archetypes;
  late BadgeCatalog badges;
  late AppDatabase db;
  late PlayerStateRepository stateRepo;
  var tick = 0;
  DateTime nextNow() =>
      DateTime.utc(2026, 12, 10, 12, 0).add(Duration(seconds: tick++));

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

  setUp(() async {
    tick = 0;
    db = AppDatabase(NativeDatabase.memory());
    await db.createPlayerProfile(
      archetype: ArchetypeId.athlete,
      avatarLayers: AvatarLayerPresets.defaultConfig,
      now: nextNow(),
    );
    stateRepo = PlayerStateRepository(
      database: db,
      rules: rules,
      archetypes: archetypes,
      badges: badges,
    );
  });

  tearDown(() async {
    await db.close();
  });

  group('Quests screen & controller', () {
    test('filters 90-quest catalog and enforces max 6 active custom quests (Easy/Medium only)', () async {
      final ctrl = QuestsController(
        database: db,
        rules: rules,
        archetypes: archetypes,
        clock: nextNow,
      );
      addTearDown(ctrl.dispose);
      await ctrl.load();

      expect(ctrl.filteredCatalog.length, 90);
      ctrl.setAttributeFilter(AttributeId.sav);
      expect(ctrl.filteredCatalog.length, 15);
      ctrl.setArchetypeFilter(ArchetypeId.athlete);
      expect(ctrl.filteredCatalog.length, 3);

      // Hard difficulty rejected for custom quests.
      final hardErr = await ctrl.createCustomQuest(
        title: 'Quête difficile interdite',
        attribute: AttributeId.vig,
        difficulty: XpDifficulty.hard,
        frequency: QuestCadence.daily,
      );
      expect(hardErr, isNotNull);

      // Create 6 active custom quests (allowed), 7th rejected.
      for (var i = 1; i <= 6; i++) {
        final err = await ctrl.createCustomQuest(
          title: 'Ma quête perso $i',
          attribute: AttributeId.vig,
          difficulty: XpDifficulty.easy,
          frequency: QuestCadence.daily,
        );
        expect(err, isNull);
      }
      expect(ctrl.activeCustomQuestCount, 6);
      expect(ctrl.canCreateCustomQuest, isFalse);

      final seventhErr = await ctrl.createCustomQuest(
        title: 'Septième quête refusée',
        attribute: AttributeId.vig,
        difficulty: XpDifficulty.medium,
        frequency: QuestCadence.weekly,
      );
      expect(seventhErr, isNotNull);
    });

    testWidgets(
      'renders Daily / Weekly / Monthly / Catalog tabs and custom quest dialog',
      (tester) async {
        final ctrl = QuestsController(
          database: db,
          rules: rules,
          archetypes: archetypes,
          clock: nextNow,
        );
        addTearDown(ctrl.dispose);
        await ctrl.load();

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.dark(),
            home: QuestsPage(controller: ctrl),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Quotidiennes'), findsOneWidget);
        expect(find.text('Hebdomadaires'), findsOneWidget);
        expect(find.text('Mensuelles'), findsOneWidget);
        expect(find.text('Catalogue (90)'), findsOneWidget);

        await tester.tap(find.text('Catalogue (90)'));
        await tester.pumpAndSettle();
        expect(find.text('90 quêtes'), findsOneWidget);
      },
    );
  });

  group('Player screen & controller', () {
    test('enforces tier-locked outfits, 3 badge slots, max 1 per sphere & +25 % cap', () async {
      // Unlock 4 badges across 4 different spheres + a 2nd PHY badge.
      for (final id in ['PHY-01', 'PHY-02', 'INT-01', 'DIS-01', 'SOC-01']) {
        await db.appendEvent(
          type: EventTypes.badgeUnlocked,
          entityId: id,
          xpCredited: 0,
          logicalDate: '2026-12-10',
          createdAt: nextNow(),
          idemKey: 'unlock:$id',
        );
      }

      final ctrl = PlayerController(
        database: db,
        playerStateRepository: stateRepo,
        badges: badges,
        clock: nextNow,
      );
      addTearDown(ctrl.dispose);
      await ctrl.load();

      // Rookie can equip Rookie outfit, cannot equip Legend outfit.
      expect(await ctrl.equipOutfit(PlayerController.tierOutfits[1]), isTrue);
      expect(
        await ctrl.equipOutfit(PlayerController.tierOutfits.last),
        isFalse,
      );

      // Equip PHY-01 (+5%), then PHY-02 replaces PHY-01 (max 1 per sphere).
      expect(await ctrl.equipBadge(badges.byId('PHY-01')), isNull);
      expect(await ctrl.equipBadge(badges.byId('PHY-02')), isNull);
      expect(ctrl.equippedBadges.map((b) => b.id), ['PHY-02']);

      // Equip INT-01 (+10%) and DIS-01 (+5%) -> 3 slots full, total +20%.
      expect(await ctrl.equipBadge(badges.byId('INT-01')), isNull);
      expect(await ctrl.equipBadge(badges.byId('DIS-01')), isNull);
      expect(ctrl.equippedBadges.length, 3);
      expect(ctrl.cappedEquippedBonusPercent, 20);

      // 4th distinct sphere rejected while 3 slots are occupied.
      final fullErr = await ctrl.equipBadge(badges.byId('SOC-01'));
      expect(fullErr, isNotNull);
      expect(ctrl.equippedBadges.length, 3);
    });

    testWidgets('renders full-body 2D avatar, 3 badge slots and tier outfits', (
      tester,
    ) async {
      final ctrl = PlayerController(
        database: db,
        playerStateRepository: stateRepo,
        badges: badges,
        clock: nextNow,
      );
      addTearDown(ctrl.dispose);
      await ctrl.load();

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark(),
          home: PlayerPage(controller: ctrl),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(FullBodyAvatar2D), findsOneWidget);
      expect(find.textContaining('Badges équipés (0/3)'), findsOneWidget);
      expect(find.textContaining('max +25 %'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Tenues débloquées par Tier'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Tenues débloquées par Tier'), findsOneWidget);
    });
  });

  group('Badges screen & unlock reveal modal', () {
    testWidgets(
      'renders 5 sphere categories with progress bars and shows reveal modal on new unlock',
      (tester) async {
        final ctrl = BadgesController(
          playerStateRepository: stateRepo,
          badges: badges,
        );
        addTearDown(ctrl.dispose);
        await ctrl.load();

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.dark(),
            home: BadgesPage(controller: ctrl),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('0 / 50'), findsOneWidget);
        expect(find.text('PHY — Physique'), findsOneWidget);
        expect(find.byType(LinearProgressIndicator), findsWidgets);

        // Simulate unlocking PHY-01 (50 PHY pts) and reloading -> reveal modal pops!
        await db.appendEvent(
          type: EventTypes.badgeUnlocked,
          entityId: 'PHY-01',
          xpCredited: 0,
          logicalDate: '2026-12-10',
          createdAt: nextNow(),
          idemKey: 'reveal:PHY-01',
        );
        await ctrl.load();
        await tester.pumpAndSettle();

        expect(find.text('Badge débloqué !'), findsOneWidget);
        expect(find.text('Éveil Corporel'), findsWidgets);
      },
    );
  });
}
