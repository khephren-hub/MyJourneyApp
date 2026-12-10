import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:myjourney/features/game_rules/domain/engine/suggestion_engine.dart';
import 'package:myjourney/features/game_rules/domain/models/archetype.dart';
import 'package:myjourney/features/game_rules/domain/models/attribute.dart';

void main() {
  late ArchetypeCatalog catalog;

  setUpAll(() {
    catalog = ArchetypeCatalog.fromJsonString(
      File('assets/config/archetypes.json').readAsStringSync(),
    );
  });

  group('scoreQuest formula', () {
    test('computes W * (1 + (100 - level) / 100) * F_novelty accurately', () {
      final athlete = catalog.byId(ArchetypeId.athlete);
      final vigDaily = athlete.questFor(AttributeId.vig, QuestCadence.daily);

      // VIG weight = 0.30, level 0, fresh (1.00) -> 0.30 * 2.0 * 1.0 = 0.60.
      expect(
        SuggestionEngine.scoreQuest(
          quest: vigDaily,
          archetype: athlete,
          attributeLevels: const {AttributeId.vig: 0},
        ),
        closeTo(0.60, 1e-9),
      );

      // Level 50, fresh -> 0.30 * 1.5 * 1.0 = 0.45.
      expect(
        SuggestionEngine.scoreQuest(
          quest: vigDaily,
          archetype: athlete,
          attributeLevels: const {AttributeId.vig: 50},
        ),
        closeTo(0.45, 1e-9),
      );

      // Level 100 and >100 both clamp to factor 1.0 -> 0.30 * 1.0 = 0.30.
      expect(
        SuggestionEngine.scoreQuest(
          quest: vigDaily,
          archetype: athlete,
          attributeLevels: const {AttributeId.vig: 100},
        ),
        closeTo(0.30, 1e-9),
      );
      expect(
        SuggestionEngine.scoreQuest(
          quest: vigDaily,
          archetype: athlete,
          attributeLevels: const {AttributeId.vig: 150},
        ),
        closeTo(0.30, 1e-9),
      );

      // Recently completed (F_novelty = 0.20): 0.30 * 2.0 * 0.20 = 0.12.
      expect(
        SuggestionEngine.scoreQuest(
          quest: vigDaily,
          archetype: athlete,
          attributeLevels: const {AttributeId.vig: 0},
          recentlyCompletedQuestIds: {vigDaily.id},
        ),
        closeTo(0.12, 1e-9),
      );
    });
  });

  group('suggest (1 daily + 1 monthly)', () {
    test(
      'selects native quests of the highest-weighted attribute at level 0',
      () {
        final suggestions = SuggestionEngine.suggest(
          catalog: catalog,
          playerArchetype: ArchetypeId.athlete,
          attributeLevels: const {},
        );

        expect(suggestions.daily, isNotNull);
        expect(suggestions.monthly, isNotNull);
        expect(suggestions.daily!.quest.id, 'athlete.vig.daily');
        expect(suggestions.daily!.isNative, isTrue);
        expect(suggestions.daily!.score, closeTo(0.60, 1e-9));
        expect(suggestions.monthly!.quest.id, 'athlete.vig.monthly');
        expect(suggestions.monthly!.isNative, isTrue);
        expect(suggestions.monthly!.score, closeTo(0.60, 1e-9));
      },
    );

    test('balances toward lower-level attributes according to S(q)', () {
      // Athlete: VIG weight 0.30 at lvl 80 -> 0.30 * 1.20 = 0.36.
      // NUT weight 0.20 at lvl 0 -> 0.20 * 2.00 = 0.40 (wins over VIG).
      final suggestions = SuggestionEngine.suggest(
        catalog: catalog,
        playerArchetype: ArchetypeId.athlete,
        attributeLevels: const {
          AttributeId.vig: 80,
          AttributeId.nut: 0,
          AttributeId.rec: 40, // 0.20 * 1.60 = 0.32
          AttributeId.sav: 0, // 0.10 * 2.00 = 0.20
          AttributeId.str: 0,
          AttributeId.ser: 0,
        },
      );

      expect(suggestions.daily!.quest.id, 'athlete.nut.daily');
      expect(suggestions.monthly!.quest.id, 'athlete.nut.monthly');
    });

    test('prioritizes remaining fresh native quests before touching the 72 others', () {
      // Even when athlete's VIG daily was recently validated, the other 5
      // fresh native daily quests are still prioritized over other archetypes'
      // VIG daily quests.
      final suggestions = SuggestionEngine.suggest(
        catalog: catalog,
        playerArchetype: ArchetypeId.athlete,
        attributeLevels: const {},
        recentlyCompletedQuestIds: const {'athlete.vig.daily'},
      );

      expect(suggestions.daily!.isNative, isTrue);
      expect(suggestions.daily!.quest.id, 'athlete.nut.daily');
      expect(suggestions.daily!.isRecentlyCompleted, isFalse);
    });

    test('falls back to the 72 other quests when native quests for a cadence are all active', () {
      final athlete = catalog.byId(ArchetypeId.athlete);
      final allNativeDailies = athlete.quests
          .where((q) => q.cadence == QuestCadence.daily)
          .map((q) => q.id)
          .toSet();

      final suggestions = SuggestionEngine.suggest(
        catalog: catalog,
        playerArchetype: ArchetypeId.athlete,
        attributeLevels: const {},
        activeQuestIds: allNativeDailies,
      );

      // Daily falls back to a non-native VIG quest (highest score for Athlete).
      expect(suggestions.daily, isNotNull);
      expect(suggestions.daily!.isNative, isFalse);
      expect(suggestions.daily!.quest.attribute, AttributeId.vig);
      expect(allNativeDailies, isNot(contains(suggestions.daily!.quest.id)));

      // Monthly still picks from Athlete's native pool.
      expect(suggestions.monthly!.isNative, isTrue);
      expect(suggestions.monthly!.quest.id, 'athlete.vig.monthly');
    });

    test('falls back to the 72 other quests when native quests are all recently completed', () {
      final student = catalog.byId(ArchetypeId.student);
      final allNativeDailies = student.quests
          .where((q) => q.cadence == QuestCadence.daily)
          .map((q) => q.id)
          .toSet();

      final suggestions = SuggestionEngine.suggest(
        catalog: catalog,
        playerArchetype: ArchetypeId.student,
        attributeLevels: const {},
        recentlyCompletedQuestIds: allNativeDailies,
      );

      expect(suggestions.daily!.isNative, isFalse);
      expect(suggestions.daily!.isRecentlyCompleted, isFalse);
      expect(suggestions.daily!.quest.attribute, AttributeId.sav);
    });

    test('handles full catalog saturation deterministically (prefers native on tie)', () {
      final allDailies = catalog.allQuests
          .where((q) => q.cadence == QuestCadence.daily)
          .map((q) => q.id)
          .toSet();

      final suggestions = SuggestionEngine.suggest(
        catalog: catalog,
        playerArchetype: ArchetypeId.sage,
        attributeLevels: const {},
        recentlyCompletedQuestIds: allDailies,
      );

      // All 30 dailies have F_novelty = 0.20; Sage's native SER daily wins tie.
      expect(suggestions.daily!.quest.id, 'sage.ser.daily');
      expect(suggestions.daily!.isNative, isTrue);
      expect(suggestions.daily!.isRecentlyCompleted, isTrue);
      expect(suggestions.daily!.score, closeTo(0.35 * 2.0 * 0.20, 1e-9));
    });

    test('is strictly deterministic across repeated invocations', () {
      final first = SuggestionEngine.suggest(
        catalog: catalog,
        playerArchetype: ArchetypeId.federator,
        attributeLevels: const {AttributeId.ser: 20, AttributeId.sav: 10},
        activeQuestIds: const {'federator.ser.daily'},
        recentlyCompletedQuestIds: const {'federator.sav.monthly'},
      );
      final second = SuggestionEngine.suggest(
        catalog: catalog,
        playerArchetype: ArchetypeId.federator,
        attributeLevels: const {AttributeId.ser: 20, AttributeId.sav: 10},
        activeQuestIds: const {'federator.ser.daily'},
        recentlyCompletedQuestIds: const {'federator.sav.monthly'},
      );
      expect(first, second);
    });
  });
}
