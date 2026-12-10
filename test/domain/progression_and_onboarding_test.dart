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

  group('Isolation XP vs Badges', () {
    test('SAV quest (20 base XP) awards 20 XP regardless of archetype, '
        'while crediting 20 / 12 / 8 INT badge pts for Student / Entrepreneur / Federator', () {
      // Quest XP is strictly independent of archetype: 20 XP for everyone.
      final questXp = ProgressionEngine.calculateQuestXp(
        rules: rules,
        difficulty: XpDifficulty.medium, // 20 base XP
        cadence: QuestCadence.daily,
        attribute: AttributeId.sav,
        xpEarnedOnTargetDay: 0,
      );
      expect(questXp.baseXp, 20);
      expect(questXp.awardedXp, 20);

      // Badge progression applies Affinity Circle coefficients (1.00 / 0.60 / 0.40).
      final studentDelta = ProgressionEngine.calculateBadgeProgressForQuest(
        baseXp: questXp.baseXp,
        catalog: archetypes,
        playerArchetype: ArchetypeId.student,
        attribute: AttributeId.sav,
      );
      final entrepreneurDelta =
          ProgressionEngine.calculateBadgeProgressForQuest(
            baseXp: questXp.baseXp,
            catalog: archetypes,
            playerArchetype: ArchetypeId.entrepreneur,
            attribute: AttributeId.sav,
          );
      final federatorDelta = ProgressionEngine.calculateBadgeProgressForQuest(
        baseXp: questXp.baseXp,
        catalog: archetypes,
        playerArchetype: ArchetypeId.federator,
        attribute: AttributeId.sav,
      );

      expect(studentDelta, {BadgeSphere.intellect: 20.0}); // 20 × 1.00
      expect(entrepreneurDelta, {BadgeSphere.intellect: 12.0}); // 20 × 0.60
      expect(federatorDelta, {BadgeSphere.intellect: 8.0}); // 20 × 0.40
    });
  });

  group('Accessibilité totale des 50 badges', () {
    test(
      'an Athlete (0.40 affinity on DIS & SOC) unlocks DIS-10 and SOC-10 '
      'once 4 000 weighted points are reached, without changing archetype',
      () {
        const fixedArchetype = ArchetypeId.athlete;
        final athlete = archetypes.byId(fixedArchetype);
        expect(athlete.badgeCoefficientFor(BadgeSphere.dis), 0.40);
        expect(athlete.badgeCoefficientFor(BadgeSphere.soc), 0.40);

        // Simulate 125 epic quests (80 base XP each) in STR (DIS) and
        // relational SER (SOC): 125 × (80 × 0.40) = 125 × 32 = 4 000 pts.
        var disPoints = 0.0;
        var socPoints = 0.0;
        for (var i = 0; i < 125; i++) {
          disPoints += ProgressionEngine.calculateBadgeProgressForQuest(
            baseXp: rules.xpFor(XpDifficulty.epic),
            catalog: archetypes,
            playerArchetype: fixedArchetype,
            attribute: AttributeId.str,
          )[BadgeSphere.dis]!;
          socPoints += ProgressionEngine.calculateBadgeProgressForQuest(
            baseXp: rules.xpFor(XpDifficulty.epic),
            catalog: archetypes,
            playerArchetype: fixedArchetype,
            attribute: AttributeId.ser,
            serFocus: SerQuestFocus.relational,
          )[BadgeSphere.soc]!;
        }

        expect(disPoints, 4000.0);
        expect(socPoints, 4000.0);

        final unlockedIds = badges
            .unlockedFor({
              BadgeSphere.dis: disPoints,
              BadgeSphere.soc: socPoints,
            })
            .map((b) => b.id)
            .toSet();
        expect(unlockedIds, contains('DIS-10'));
        expect(unlockedIds, contains('SOC-10'));
        expect(unlockedIds.length, 20); // DIS-01..10 + SOC-01..10

        // All 50 badges are reachable for Athlete (and every other archetype)
        // when all 5 spheres reach 4 000 weighted points.
        expect(badges.areAllReachableByAllArchetypes(archetypes), isTrue);
        final all50 = badges.unlockedFor({
          for (final sphere in BadgeSphere.values) sphere: 4000.0,
        });
        expect(all50.length, 50);
      },
    );
  });

  group('Quiz d\'onboarding', () {
    test(
      'returns a deterministic ranking of all 5 archetypes for a clear winner',
      () {
        // Scores: Entrepreneur 4, Sage 3, Athlete 2, Student 1, Federator 0.
        final choices = [
          ArchetypeId.entrepreneur,
          ArchetypeId.entrepreneur,
          ArchetypeId.entrepreneur,
          ArchetypeId.entrepreneur,
          ArchetypeId.sage,
          ArchetypeId.sage,
          ArchetypeId.sage,
          ArchetypeId.athlete,
          ArchetypeId.athlete,
          ArchetypeId.student,
        ];
        final answers = {
          for (var i = 0; i < catalogQuestions(archetypes).length; i++)
            catalogQuestions(archetypes)[i].id: choices[i],
        };

        final first = archetypes.evaluateQuiz(answers);
        final second = archetypes.evaluateQuiz(answers);

        expect(first, second);
        expect(first.ranking, [
          ArchetypeId.entrepreneur,
          ArchetypeId.sage,
          ArchetypeId.athlete,
          ArchetypeId.student,
          ArchetypeId.federator,
        ]);
        expect(first.recommended, ArchetypeId.entrepreneur);
        expect(first.topArchetypes, [ArchetypeId.entrepreneur]);
        expect(first.hasTie, isFalse);
        expect(first.isMandatory, isFalse);
      },
    );

    test('handles 2-way and 5-way ties cleanly and deterministically', () {
      final questions = catalogQuestions(archetypes);

      // 2-way tie at top: Student (4) & Sage (4), Athlete (2), others (0).
      final twoWayChoices = [
        ArchetypeId.sage,
        ArchetypeId.student,
        ArchetypeId.sage,
        ArchetypeId.student,
        ArchetypeId.sage,
        ArchetypeId.student,
        ArchetypeId.sage,
        ArchetypeId.student,
        ArchetypeId.athlete,
        ArchetypeId.athlete,
      ];
      final twoWay = archetypes.evaluateQuiz({
        for (var i = 0; i < questions.length; i++)
          questions[i].id: twoWayChoices[i],
      });
      expect(twoWay.hasTie, isTrue);
      expect(twoWay.topArchetypes, [ArchetypeId.student, ArchetypeId.sage]);
      expect(twoWay.ranking, [
        ArchetypeId.student,
        ArchetypeId.sage,
        ArchetypeId.athlete,
        ArchetypeId.entrepreneur,
        ArchetypeId.federator,
      ]);
      expect(twoWay.isMandatory, isFalse);

      // Perfect 5-way tie: 2 points each (sum = 10).
      final fiveWay = archetypes.evaluateQuiz({
        for (var i = 0; i < questions.length; i++)
          questions[i].id: ArchetypeId.values[i % ArchetypeId.values.length],
      });
      expect(fiveWay.hasTie, isTrue);
      expect(fiveWay.topArchetypes, ArchetypeId.values);
      expect(fiveWay.ranking, ArchetypeId.values);
      expect(fiveWay.scores.values.every((s) => s == 2), isTrue);
      expect(fiveWay.isMandatory, isFalse);
    });
  });
}

List<PersonalityQuizQuestion> catalogQuestions(ArchetypeCatalog catalog) =>
    catalog.personalityQuiz;
