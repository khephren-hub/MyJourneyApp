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
import 'package:myjourney/features/onboarding/presentation/widgets/avatar_2d_preview.dart';
import 'package:myjourney/features/progress/presentation/pages/progress_page.dart';
import 'package:myjourney/features/progress/presentation/state/progress_controller.dart';
import 'package:myjourney/features/progress/presentation/widgets/simple_line_chart.dart';

void main() {
  late GameRules rules;
  late ArchetypeCatalog archetypes;
  late BadgeCatalog badges;
  late AppDatabase db;
  late ProgressController controller;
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
    controller = ProgressController(
      database: db,
      playerStateRepository: stateRepo,
      rules: rules,
      archetypes: archetypes,
      clock: () => fixedNow,
    );
  });

  tearDown(() async {
    controller.dispose();
    await db.close();
  });

  test('computes monotonic XP/OVR series, filterable timeline and neutral weekly summary', () async {
    // Non-consecutive active days (gap on Dec 8 & Dec 9 — zero punishment).
    await db.appendEvent(
      type: EventTypes.questValidated,
      entityId: 'athlete.vig.weekly',
      xpCredited: 40,
      logicalDate: '2026-12-07',
      createdAt: DateTime.utc(2026, 12, 7, 10),
      idemKey: 'p1',
    );
    await db.appendEvent(
      type: EventTypes.questValidated,
      entityId: 'athlete.sav.daily',
      xpCredited: 10,
      logicalDate: '2026-12-10',
      createdAt: DateTime.utc(2026, 12, 10, 10),
      idemKey: 'p2',
    );

    await controller.load();

    // Cumulative XP & OVR series are monotonic non-decreasing.
    expect(controller.series.length, 2);
    expect(controller.series[0].cumulativeXp, 40);
    expect(controller.series[1].cumulativeXp, 50);
    expect(
      controller.series[1].ovr,
      greaterThanOrEqualTo(controller.series[0].ovr),
    );

    // 6-attribute distribution.
    expect(controller.xpByAttribute[AttributeId.vig], 40);
    expect(controller.xpByAttribute[AttributeId.sav], 10);
    expect(controller.totalXp, 50);

    // Filterable timeline (newest first).
    expect(controller.filteredValidations.length, 2);
    expect(controller.filteredValidations.first.attribute, AttributeId.sav);
    controller.setAttributeFilter(AttributeId.vig);
    expect(controller.filteredValidations.length, 1);
    expect(controller.filteredValidations.first.attribute, AttributeId.vig);

    // Weekly summary: cumulative active days = 2, rate = round(2/7 * 100) = 29%,
    // strictly neutral/constructive wording (no broken streak / negative words).
    final summary = controller.weeklySummary;
    expect(summary.cumulativeActiveDays, 2);
    expect(summary.activeDaysThisWeek, 2);
    expect(summary.xpThisWeek, 50);
    expect(summary.completionRatePercent, 29);

    final forbiddenNegative = RegExp(
      r'bris|cass|perdu|échec|retard|pénalit|manqu|série',
      caseSensitive: false,
    );
    expect(forbiddenNegative.hasMatch(summary.constructiveMessage), isFalse);
  });

  testWidgets(
    'renders weekly summary, 2 line charts, 6-attribute breakdown and timeline filter',
    (tester) async {
      await db.appendEvent(
        type: EventTypes.questValidated,
        entityId: 'athlete.vig.daily',
        xpCredited: 20,
        logicalDate: '2026-12-10',
        createdAt: fixedNow,
        idemKey: 'w1',
      );
      await controller.load();

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark(),
          home: ProgressPage(controller: controller),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Bilan hebdomadaire'), findsOneWidget);
      expect(find.text('Jours actifs cumulés'), findsOneWidget);
      expect(find.text('Taux de réalisation'), findsOneWidget);
      expect(find.text('XP cumulés'), findsOneWidget);
      expect(find.text('Évolution de l\'OVR'), findsOneWidget);
      expect(find.byType(SimpleLineChart), findsNWidgets(2));

      await tester.scrollUntilVisible(
        find.text('Répartition sur les 6 attributs'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Répartition sur les 6 attributs'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Chronologie des validations'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Chronologie des validations'), findsOneWidget);
      expect(find.text('+20 XP'), findsOneWidget);
    },
  );
}
