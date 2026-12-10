import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:myjourney/features/game_rules/domain/engine/progression_engine.dart';
import 'package:myjourney/features/game_rules/domain/models/archetype.dart';
import 'package:myjourney/features/game_rules/domain/models/badge.dart';
import 'package:myjourney/features/game_rules/domain/models/game_rules.dart';

void main() {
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

  group('calculateQuestXp (archetype-independent)', () {
    test('returns exact base XP for all 5 difficulties with no bonuses', () {
      for (final entry in {
        XpDifficulty.easy: 10,
        XpDifficulty.medium: 20,
        XpDifficulty.hard: 40,
        XpDifficulty.epic: 80,
        XpDifficulty.monthlyChallenge: 120,
      }.entries) {
        final result = ProgressionEngine.calculateQuestXp(
          rules: rules,
          difficulty: entry.key,
          cadence: QuestCadence.daily,
          attribute: AttributeId.vig,
          xpEarnedOnTargetDay: 0,
        );
        expect(result.baseXp, entry.value);
        expect(result.awardedXp, entry.value);
        expect(result.consistencyBonusPercent, 0);
        expect(result.appliedBadgeBonusPercent, 0);
        expect(result.wasCappedByDailyLimit, isFalse);
      }
    });

    test('never applies 100/60/40 affinity coefficients to quest XP', () {
      // Every attribute yields the exact same XP for the same difficulty.
      final results = [
        for (final attr in AttributeId.values)
          ProgressionEngine.calculateQuestXp(
            rules: rules,
            difficulty: XpDifficulty.hard,
            cadence: QuestCadence.weekly,
            attribute: attr,
            xpEarnedOnTargetDay: 0,
          ).awardedXp,
      ];
      expect(results, List.filled(AttributeId.values.length, 40));
    });

    test('applies +25 % consistency bonus only for daily quests with >= 3 validations in 7 days', () {
      final belowThreshold = ProgressionEngine.calculateQuestXp(
        rules: rules,
        difficulty: XpDifficulty.medium,
        cadence: QuestCadence.daily,
        attribute: AttributeId.vig,
        xpEarnedOnTargetDay: 0,
        dailyCompletionsLast7Days: 2,
      );
      expect(belowThreshold.consistencyBonusPercent, 0);
      expect(belowThreshold.awardedXp, 20);

      final atThreshold = ProgressionEngine.calculateQuestXp(
        rules: rules,
        difficulty: XpDifficulty.medium,
        cadence: QuestCadence.daily,
        attribute: AttributeId.vig,
        xpEarnedOnTargetDay: 0,
        dailyCompletionsLast7Days: 3,
      );
      expect(atThreshold.consistencyBonusPercent, 25);
      expect(atThreshold.awardedXp, 25);

      // Weekly quests never receive the daily consistency bonus.
      final weekly = ProgressionEngine.calculateQuestXp(
        rules: rules,
        difficulty: XpDifficulty.hard,
        cadence: QuestCadence.weekly,
        attribute: AttributeId.vig,
        xpEarnedOnTargetDay: 0,
        dailyCompletionsLast7Days: 5,
      );
      expect(weekly.consistencyBonusPercent, 0);
      expect(weekly.awardedXp, 40);
    });

    test('applies matching equipped badges and caps badge bonus at +25 %', () {
      // 3 INT badges (+10% each = 30% raw) -> capped at +25% on SAV.
      final savResult = ProgressionEngine.calculateQuestXp(
        rules: rules,
        difficulty: XpDifficulty.hard, // 40 XP
        cadence: QuestCadence.weekly,
        attribute: AttributeId.sav,
        xpEarnedOnTargetDay: 0,
        equippedBadges: [
          badges.byId('INT-01'),
          badges.byId('INT-02'),
          badges.byId('INT-03'),
        ],
      );
      expect(savResult.appliedBadgeBonusPercent, 25);
      expect(savResult.awardedXp, 50); // 40 * 1.25

      // Duplicate badge ID is counted only once.
      final dupResult = ProgressionEngine.calculateQuestXp(
        rules: rules,
        difficulty: XpDifficulty.hard,
        cadence: QuestCadence.weekly,
        attribute: AttributeId.sav,
        xpEarnedOnTargetDay: 0,
        equippedBadges: [badges.byId('INT-01'), badges.byId('INT-01')],
      );
      expect(dupResult.appliedBadgeBonusPercent, 10);
      expect(dupResult.awardedXp, 44);

      // Non-matching badges do not apply.
      final nonMatching = ProgressionEngine.calculateQuestXp(
        rules: rules,
        difficulty: XpDifficulty.hard,
        cadence: QuestCadence.weekly,
        attribute: AttributeId.vig,
        xpEarnedOnTargetDay: 0,
        equippedBadges: [badges.byId('INT-01'), badges.byId('MEN-01')],
      );
      expect(nonMatching.appliedBadgeBonusPercent, 0);
      expect(nonMatching.awardedXp, 40);

      // DIS badge applies to daily quests with consistency bonus.
      final disDaily = ProgressionEngine.calculateQuestXp(
        rules: rules,
        difficulty: XpDifficulty.medium, // 20 XP
        cadence: QuestCadence.daily,
        attribute: AttributeId.vig,
        xpEarnedOnTargetDay: 0,
        dailyCompletionsLast7Days: 3,
        equippedBadges: [badges.byId('DIS-01')], // +5%
      );
      expect(disDaily.consistencyBonusPercent, 25);
      expect(disDaily.appliedBadgeBonusPercent, 5);
      expect(disDaily.awardedXp, 26); // 20 * 1.30

      // SOC badge applies to relational SER quests.
      final socRelational = ProgressionEngine.calculateQuestXp(
        rules: rules,
        difficulty: XpDifficulty.medium, // 20 XP
        cadence: QuestCadence.daily,
        attribute: AttributeId.ser,
        serFocus: SerQuestFocus.relational,
        xpEarnedOnTargetDay: 0,
        equippedBadges: [
          badges.byId('SOC-01'),
          badges.byId('MEN-01'),
        ], // +5% +5%
      );
      expect(socRelational.appliedBadgeBonusPercent, 10);
      expect(socRelational.awardedXp, 22);
    });

    test('enforces the 150 XP daily cap without ever awarding negative XP', () {
      final partial = ProgressionEngine.calculateQuestXp(
        rules: rules,
        difficulty: XpDifficulty.hard, // 40 XP
        cadence: QuestCadence.weekly,
        attribute: AttributeId.vig,
        xpEarnedOnTargetDay: 130,
      );
      expect(partial.uncappedXp, 40);
      expect(partial.awardedXp, 20);
      expect(partial.wasCappedByDailyLimit, isTrue);

      final atCap = ProgressionEngine.calculateQuestXp(
        rules: rules,
        difficulty: XpDifficulty.epic,
        cadence: QuestCadence.monthly,
        attribute: AttributeId.vig,
        xpEarnedOnTargetDay: 150,
      );
      expect(atCap.awardedXp, 0);
      expect(atCap.wasCappedByDailyLimit, isTrue);
    });
  });

  group('badge progression (Affinity Circle 100 / 60 / 40)', () {
    test(
      'calculateBadgeSpherePoints computes baseXp * affinity coefficient',
      () {
        final athlete = archetypes.byId(ArchetypeId.athlete);
        expect(
          ProgressionEngine.calculateBadgeSpherePoints(
            baseXp: 40,
            archetype: athlete,
            sphere: BadgeSphere.phy,
          ),
          40.0, // 1.00
        );
        expect(
          ProgressionEngine.calculateBadgeSpherePoints(
            baseXp: 40,
            archetype: athlete,
            sphere: BadgeSphere.intellect,
          ),
          24.0, // 0.60
        );
        expect(
          ProgressionEngine.calculateBadgeSpherePoints(
            baseXp: 40,
            archetype: athlete,
            sphere: BadgeSphere.dis,
          ),
          16.0, // 0.40
        );
      },
    );

    test('calculateBadgeProgressForQuest applies attribute-to-sphere mapping and affinity', () {
      // Athlete validating REC (40 base XP): 50% PHY (×1.00 = 20) + 50% MEN (×0.60 = 12).
      final recProgress = ProgressionEngine.calculateBadgeProgressForQuest(
        baseXp: 40,
        catalog: archetypes,
        playerArchetype: ArchetypeId.athlete,
        attribute: AttributeId.rec,
      );
      expect(recProgress, {BadgeSphere.phy: 20.0, BadgeSphere.men: 12.0});

      // Entrepreneur validating SAV (20 base XP): 100% INT (×0.60 = 12).
      final savProgress = ProgressionEngine.calculateBadgeProgressForQuest(
        baseXp: 20,
        catalog: archetypes,
        playerArchetype: ArchetypeId.entrepreneur,
        attribute: AttributeId.sav,
      );
      expect(savProgress, {BadgeSphere.intellect: 12.0});

      // Sage validating relational SER (80 base XP): 100% SOC (×0.60 = 48).
      final socProgress = ProgressionEngine.calculateBadgeProgressForQuest(
        baseXp: 80,
        catalog: archetypes,
        playerArchetype: ArchetypeId.sage,
        attribute: AttributeId.ser,
        serFocus: SerQuestFocus.relational,
      );
      expect(socProgress, {BadgeSphere.soc: 48.0});
    });
  });

  group('attribute levels & global OVR', () {
    test('levelForXp matches exact cumulative XP boundaries', () {
      expect(ProgressionEngine.levelForXp(0), 0);
      expect(ProgressionEngine.levelForXp(99), 0);
      expect(ProgressionEngine.levelForXp(100), 1);
      expect(ProgressionEngine.levelForXp(299), 1);
      expect(ProgressionEngine.levelForXp(300), 2);
      expect(ProgressionEngine.levelForXp(5500), 10);

      final p = ProgressionEngine.calculateAttributeProgress(
        attribute: AttributeId.vig,
        totalXp: 150,
      );
      expect(p.level, 1);
      expect(p.xpIntoCurrentLevel, 50);
      expect(p.xpRequiredForNextLevel, 200);
    });

    test(
      'levels, ratings and OVR are strictly monotonic (zero punishment)',
      () {
        var prevLevel = 0;
        var prevRating = 0;
        var prevOvr = 0;

        for (final xp in [0, 50, 100, 300, 900, 2025, 4900, 14400, 72900]) {
          final level = ProgressionEngine.levelForXp(xp);
          final rating = ProgressionEngine.attributeRatingForXp(xp);
          final snap = ProgressionEngine.calculateProgression(
            rules: rules,
            xpByAttribute: {for (final a in AttributeId.values) a: xp},
            archetype: archetypes.byId(ArchetypeId.athlete),
          );
          expect(level, greaterThanOrEqualTo(prevLevel));
          expect(rating, greaterThanOrEqualTo(prevRating));
          expect(snap.ovr, greaterThanOrEqualTo(prevOvr));
          prevLevel = level;
          prevRating = rating;
          prevOvr = snap.ovr;
        }
      },
    );

    test('no artificial cap on non-native attributes or OVR', () {
      final athlete = archetypes.byId(ArchetypeId.athlete);
      final entrepreneur = archetypes.byId(ArchetypeId.entrepreneur);

      // Athlete grinding a distant non-native attribute (STR -> DIS 0.40):
      // gets the exact same uncapped level and 99 rating as Entrepreneur.
      const hugeXp = 9000000;
      final athleteSnap = ProgressionEngine.calculateProgression(
        rules: rules,
        xpByAttribute: const {AttributeId.str: hugeXp},
        archetype: athlete,
      );
      final entrepreneurSnap = ProgressionEngine.calculateProgression(
        rules: rules,
        xpByAttribute: const {AttributeId.str: hugeXp},
        archetype: entrepreneur,
      );
      expect(
        athleteSnap.of(AttributeId.str).level,
        entrepreneurSnap.of(AttributeId.str).level,
      );
      expect(athleteSnap.of(AttributeId.str).rating, 99);
      expect(athleteSnap.of(AttributeId.str).level, greaterThan(100));

      // Every archetype can reach OVR 99 (Legend).
      for (final archetype in archetypes.archetypes) {
        final maxed = ProgressionEngine.calculateProgression(
          rules: rules,
          xpByAttribute: {for (final a in AttributeId.values) a: hugeXp},
          archetype: archetype,
        );
        expect(maxed.ovr, 99, reason: archetype.name);
        expect(maxed.ovrTier.id, OvrTierId.legend, reason: archetype.name);
      }
    });
  });
}
