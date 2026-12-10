import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myjourney/core/theme/app_theme.dart';
import 'package:myjourney/data/database/app_database.dart';
import 'package:myjourney/data/database/tables.dart';
import 'package:myjourney/data/repositories/player_state_repository.dart';
import 'package:myjourney/features/game_rules/domain/models/archetype.dart';
import 'package:myjourney/features/game_rules/domain/models/badge.dart';
import 'package:myjourney/features/game_rules/domain/models/game_rules.dart';
import 'package:myjourney/features/home/presentation/pages/home_page.dart';
import 'package:myjourney/features/home/presentation/state/home_controller.dart';
import 'package:myjourney/features/onboarding/presentation/widgets/avatar_2d_preview.dart';

void main() {
  late GameRules rules;
  late ArchetypeCatalog archetypes;
  late BadgeCatalog badges;
  late AppDatabase db;
  late HomeController controller;
  final fixedNow = DateTime.utc(2026, 12, 10, 12, 0);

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
    db = AppDatabase(NativeDatabase.memory());
    await db.createPlayerProfile(
      archetype: ArchetypeId.athlete,
      avatarLayers: AvatarLayerPresets.defaultConfig,
      now: fixedNow,
    );
    final stateRepo = PlayerStateRepository(
      database: db,
      rules: rules,
      archetypes: archetypes,
      badges: badges,
    );
    controller = HomeController(
      database: db,
      playerStateRepository: stateRepo,
      rules: rules,
      archetypes: archetypes,
      badges: badges,
      clock: () => fixedNow,
    );
  });

  tearDown(() async {
    controller.dispose();
    await db.close();
  });

  Widget wrapHome() => MaterialApp(
    theme: AppTheme.dark(),
    home: HomePage(controller: controller),
  );

  testWidgets(
    'renders player card, build suggestions, empty daily state, 6 attributes and next badge',
    (tester) async {
      await controller.load();
      await tester.pumpWidget(wrapHome());
      await tester.pumpAndSettle();

      // 1. Player card: 2D portrait, archetype, OVR, Tier.
      expect(find.byType(Avatar2DPreview), findsOneWidget);
      expect(find.text('Athlète'), findsOneWidget);
      expect(find.text('Rookie'), findsOneWidget);
      expect(find.text('OVR'), findsOneWidget);

      // 2. Build suggestions: daily + monthly with 1-click Accept.
      expect(find.text('Suggestions du Build'), findsOneWidget);
      expect(find.text('Accepter'), findsNWidgets(2));

      // 3. Empty daily quests state.
      expect(
        find.textContaining('Aucune quête quotidienne active'),
        findsOneWidget,
      );

      // 4. Compact 6-attribute grid.
      await tester.scrollUntilVisible(
        find.text('Attributs'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      for (final code in ['VIG', 'NUT', 'REC', 'SAV', 'STR', 'SER']) {
        expect(find.text(code), findsOneWidget);
      }

      // 5. Next badge progress card.
      await tester.scrollUntilVisible(
        find.text('Prochain badge'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Prochain badge'), findsOneWidget);
      expect(find.textContaining('PHY-01'), findsOneWidget);
    },
  );

  testWidgets(
    '1-click suggestion accept + 1-tap daily quest validation shows +XP Victory Green',
    (tester) async {
      await controller.load();
      await tester.pumpWidget(wrapHome());
      await tester.pumpAndSettle();

      // Accept the daily build suggestion in 1 click.
      await tester.tap(find.text('Accepter').first);
      await tester.pumpAndSettle();

      expect(controller.activeDailyQuests.length, 1);
      expect(find.text('Valider'), findsOneWidget);

      // Validate immediately in 1 tap.
      await tester.scrollUntilVisible(
        find.text('Valider'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Valider'));
      await tester.pumpAndSettle();

      // Micro-animation +20 XP shown, daily XP updated, next badge progressed.
      expect(find.text('+20 XP'), findsOneWidget);
      expect(controller.xpEarnedToday, 20);
      expect(controller.nextBadge!.badge.id, 'PHY-01');
      expect(controller.nextBadge!.currentPoints, 20.0);
    },
  );

  testWidgets('displays encouraging banner when 150 XP daily cap is reached', (
    tester,
  ) async {
    await db.appendEvent(
      type: EventTypes.questValidated,
      entityId: 'athlete.vig.monthly',
      xpCredited: 150,
      logicalDate: '2026-12-10',
      createdAt: fixedNow,
      idemKey: 'cap_reached_today',
    );
    await controller.load();
    await tester.pumpWidget(wrapHome());
    await tester.pumpAndSettle();

    expect(controller.isDailyCapReached, isTrue);
    expect(
      find.textContaining('Plafond quotidien atteint (150 / 150 XP)'),
      findsOneWidget,
    );
  });
}
