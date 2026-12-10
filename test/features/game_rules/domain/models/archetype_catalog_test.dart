import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:myjourney/features/game_rules/data/datasources/archetypes_asset_source.dart';
import 'package:myjourney/features/game_rules/domain/models/archetype.dart';
import 'package:myjourney/features/game_rules/domain/models/attribute.dart';
import 'package:myjourney/features/game_rules/domain/models/rules_json.dart';
import 'package:myjourney/features/game_rules/domain/models/xp_tier.dart';

String _rawAsset() => File('assets/config/archetypes.json').readAsStringSync();

Map<String, dynamic> _json() => jsonDecode(_rawAsset()) as Map<String, dynamic>;

Matcher get _throwsRules => throwsA(isA<RulesFormatException>());

void main() {
  late ArchetypeCatalog catalog;

  setUp(() => catalog = ArchetypeCatalog.fromJsonString(_rawAsset()));

  group('archetypes & native spheres', () {
    test('defines the 5 fixed archetypes with their native spheres', () {
      expect(catalog.archetypes.length, 5);
      expect(catalog.archetypes.map((a) => a.name), [
        'Athlète',
        'Étudiant',
        'Entrepreneur',
        'Fédérateur',
        'Sage',
      ]);
      expect(catalog.archetypes.map((a) => a.nativeSphere), [
        BadgeSphere.phy,
        BadgeSphere.intellect,
        BadgeSphere.dis,
        BadgeSphere.soc,
        BadgeSphere.men,
      ]);
      expect(catalog.archetypes.map((a) => a.id), ArchetypeId.values);
    });

    test('rejects a missing, unknown or mismatched nativeSphere archetype', () {
      final missing = _json()
        ..['archetypes'] = (_json()['archetypes'] as List).sublist(1);
      expect(() => ArchetypeCatalog.fromJson(missing), _throwsRules);

      final wrongSphere = _json();
      ((wrongSphere['archetypes'] as List)[0] as Map)['nativeSphere'] = 'INT';
      expect(() => ArchetypeCatalog.fromJson(wrongSphere), _throwsRules);
    });
  });

  group('Affinity Circle & badge coefficient matrix', () {
    test('defines the exact circle PHY → INT → DIS → SOC → MEN → PHY', () {
      expect(catalog.affinityCircle, [
        BadgeSphere.phy,
        BadgeSphere.intellect,
        BadgeSphere.dis,
        BadgeSphere.soc,
        BadgeSphere.men,
      ]);
      expect(catalog.affinityCoefficients.native, 1.0);
      expect(catalog.affinityCoefficients.adjacent, 0.6);
      expect(catalog.affinityCoefficients.distant, 0.4);
      // Wrap-around distance between PHY and MEN is 1 (adjacent).
      expect(BadgeSphere.phy.circleDistanceTo(BadgeSphere.men), 1);
      expect(BadgeSphere.phy.circleDistanceTo(BadgeSphere.dis), 2);
    });

    test('matches the exact 5×5 badge affinity matrix', () {
      void expectRow(ArchetypeId id, List<double> expected) {
        final a = catalog.byId(id);
        expect(
          BadgeSphere.values.map(a.badgeCoefficientFor).toList(),
          expected,
          reason: a.name,
        );
      }

      expectRow(ArchetypeId.athlete, [1.0, 0.6, 0.4, 0.4, 0.6]);
      expectRow(ArchetypeId.student, [0.6, 1.0, 0.6, 0.4, 0.4]);
      expectRow(ArchetypeId.entrepreneur, [0.4, 0.6, 1.0, 0.6, 0.4]);
      expectRow(ArchetypeId.federator, [0.4, 0.4, 0.6, 1.0, 0.6]);
      expectRow(ArchetypeId.sage, [0.6, 0.4, 0.4, 0.6, 1.0]);
    });

    test('rejects any affinity coefficient diverging from the circle', () {
      final bad = _json();
      (((bad['archetypes'] as List)[0] as Map)['badgeAffinity'] as Map)['DIS'] =
          0.6;
      expect(() => ArchetypeCatalog.fromJson(bad), _throwsRules);
    });
  });

  group('Attribute → Badge Sphere mapping', () {
    test('maps every attribute to its expected sphere(s)', () {
      final m = catalog.attributeSphereMapping;
      expect(m.spheresFor(AttributeId.vig), {BadgeSphere.phy: 1.0});
      expect(m.spheresFor(AttributeId.nut), {BadgeSphere.phy: 1.0});
      expect(m.spheresFor(AttributeId.sav), {BadgeSphere.intellect: 1.0});
      expect(m.spheresFor(AttributeId.str), {BadgeSphere.dis: 1.0});
      expect(m.spheresFor(AttributeId.rec), {
        BadgeSphere.phy: 0.5,
        BadgeSphere.men: 0.5,
      });
      expect(
        m.spheresFor(AttributeId.ser, serFocus: SerQuestFocus.relational),
        {BadgeSphere.soc: 1.0},
      );
      expect(
        m.spheresFor(AttributeId.ser, serFocus: SerQuestFocus.innerBalance),
        {BadgeSphere.men: 1.0},
      );
      expect(() => m.spheresFor(AttributeId.ser), _throwsRules);
    });

    test(
      'badgeCreditsForQuest combines sphere split and affinity coefficient',
      () {
        // Athlete validating a REC quest: PHY 0.5×1.00 = 0.50, MEN 0.5×0.60 = 0.30.
        final recQuest = catalog
            .byId(ArchetypeId.athlete)
            .questFor(AttributeId.rec, QuestCadence.daily);
        final recCredits = catalog.badgeCreditsForQuest(
          ArchetypeId.athlete,
          recQuest,
        );
        expect(recCredits[BadgeSphere.phy], closeTo(0.50, 1e-9));
        expect(recCredits[BadgeSphere.men], closeTo(0.30, 1e-9));

        // Federator validating a relational SER quest: SOC 1.0×1.00 = 1.00.
        final socQuest = catalog
            .byId(ArchetypeId.federator)
            .questFor(AttributeId.ser, QuestCadence.daily);
        expect(catalog.badgeCreditsForQuest(ArchetypeId.federator, socQuest), {
          BadgeSphere.soc: 1.0,
        });

        // Athlete validating a relational SER quest: SOC 1.0×0.40 = 0.40.
        expect(catalog.badgeCreditsForQuest(ArchetypeId.athlete, socQuest), {
          BadgeSphere.soc: 0.4,
        });
      },
    );
  });

  group('attribute weights & 90 native quests', () {
    test('each archetype has 6 positive weights summing to 1.00', () {
      for (final archetype in catalog.archetypes) {
        expect(archetype.weights.keys.toSet(), AttributeId.values.toSet());
        final sum = archetype.weights.values.reduce((a, b) => a + b);
        expect(sum, closeTo(1.0, 1e-9), reason: archetype.name);
      }
    });

    test('90 quests total: 18 per archetype (1 daily/weekly/monthly per attribute)', () {
      expect(catalog.allQuests.length, 90);
      expect(catalog.allQuests.map((q) => q.id).toSet().length, 90);

      for (final archetype in catalog.archetypes) {
        expect(archetype.quests.length, 18, reason: archetype.name);
        for (final attr in AttributeId.values) {
          final byAttr = archetype.questsForAttribute(attr);
          expect(byAttr.length, 3);
          expect(
            byAttr.map((q) => q.cadence).toSet(),
            QuestCadence.values.toSet(),
          );
        }
      }
    });

    test('SER quests require serFocus and non-SER quests forbid it', () {
      expect(
        () => NativeQuestTemplate(
          id: 'bad.ser',
          attribute: AttributeId.ser,
          cadence: QuestCadence.daily,
          difficulty: XpDifficulty.easy,
          title: 'Méditer 5 minutes',
        ),
        _throwsRules,
      );
      expect(
        () => NativeQuestTemplate(
          id: 'bad.vig',
          attribute: AttributeId.vig,
          cadence: QuestCadence.daily,
          difficulty: XpDifficulty.easy,
          serFocus: SerQuestFocus.relational,
          title: 'Marcher 10 minutes',
        ),
        _throwsRules,
      );
    });

    test('no Nutrition quest mentions weight, calories or diet', () {
      final nutQuests = catalog.allQuests.where(
        (q) => q.attribute == AttributeId.nut,
      );
      expect(nutQuests.length, 15);
      final forbidden = RegExp(
        r'poids|calori|kcal|r[ée]gime|di[èe]te|maigrir|mincir|kilo|peser',
        caseSensitive: false,
      );
      for (final quest in nutQuests) {
        expect(forbidden.hasMatch(quest.title), isFalse, reason: quest.title);
      }
      expect(
        () => NativeQuestTemplate(
          id: 'bad.nut',
          attribute: AttributeId.nut,
          cadence: QuestCadence.daily,
          difficulty: XpDifficulty.easy,
          title: 'Compter ses calories chaque jour',
        ),
        _throwsRules,
      );
    });
  });

  group('personality quiz (10 questions × 5 choices)', () {
    test('defines 10 questions each covering all 5 archetypes once', () {
      expect(catalog.personalityQuiz.length, 10);
      expect(catalog.personalityQuiz.map((q) => q.id).toSet().length, 10);
      for (final question in catalog.personalityQuiz) {
        expect(question.choices.length, 5);
        expect(
          question.choices.map((c) => c.archetype).toSet(),
          ArchetypeId.values.toSet(),
        );
      }
    });

    test(
      'evaluateQuiz scores +1 per archetype and recommends without imposing',
      () {
        final answers = <String, ArchetypeId>{
          for (var i = 0; i < catalog.personalityQuiz.length; i++)
            catalog.personalityQuiz[i].id: i < 6
                ? ArchetypeId.entrepreneur
                : ArchetypeId.athlete,
        };
        final result = catalog.evaluateQuiz(answers);
        expect(result.scores[ArchetypeId.entrepreneur], 6);
        expect(result.scores[ArchetypeId.athlete], 4);
        expect(result.scores[ArchetypeId.student], 0);
        expect(result.recommended, ArchetypeId.entrepreneur);
        expect(result.hasTie, isFalse);
        expect(result.isMandatory, isFalse);
      },
    );

    test(
      'evaluateQuiz exposes all tied leaders and rejects incomplete answers',
      () {
        final tieAnswers = <String, ArchetypeId>{
          for (var i = 0; i < catalog.personalityQuiz.length; i++)
            catalog.personalityQuiz[i].id: i < 5
                ? ArchetypeId.federator
                : ArchetypeId.sage,
        };
        final tie = catalog.evaluateQuiz(tieAnswers);
        expect(tie.hasTie, isTrue);
        expect(tie.topArchetypes, [ArchetypeId.federator, ArchetypeId.sage]);
        expect(tie.isMandatory, isFalse);

        expect(
          () => catalog.evaluateQuiz({'quiz.q1': ArchetypeId.athlete}),
          _throwsRules,
        );
      },
    );

    test(
      'rejects quiz with wrong question count or missing archetype choice',
      () {
        final shortQuiz = _json();
        (shortQuiz['personalityQuiz'] as List).removeLast();
        expect(() => ArchetypeCatalog.fromJson(shortQuiz), _throwsRules);

        final dupChoice = _json();
        (((dupChoice['personalityQuiz'] as List)[0] as Map)['choices']
                as List)[1]['archetype'] =
            'athlete';
        expect(() => ArchetypeCatalog.fromJson(dupChoice), _throwsRules);
      },
    );
  });

  group('immutability, equality & asset loading', () {
    TestWidgetsFlutterBinding.ensureInitialized();

    test('collections are unmodifiable and value equality holds', () {
      expect(() => catalog.archetypes.clear(), throwsUnsupportedError);
      expect(() => catalog.affinityCircle.clear(), throwsUnsupportedError);
      expect(() => catalog.personalityQuiz.clear(), throwsUnsupportedError);
      final first = catalog.byId(ArchetypeId.athlete);
      expect(
        () => first.weights[AttributeId.vig] = 0.5,
        throwsUnsupportedError,
      );
      expect(
        () => first.badgeAffinity[BadgeSphere.phy] = 0.5,
        throwsUnsupportedError,
      );
      expect(() => first.quests.clear(), throwsUnsupportedError);

      final copy = ArchetypeCatalog.fromJsonString(_rawAsset());
      expect(copy, catalog);
      expect(copy.hashCode, catalog.hashCode);
    });

    test('ArchetypesAssetSource loads the bundled asset', () async {
      expect(await const ArchetypesAssetSource().load(), catalog);
    });
  });
}
