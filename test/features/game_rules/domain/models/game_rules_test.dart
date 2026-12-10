import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:myjourney/features/game_rules/data/datasources/game_rules_asset_source.dart';
import 'package:myjourney/features/game_rules/domain/models/game_rules.dart';

String _rawAsset() => File('assets/config/rules.json').readAsStringSync();

/// Decodes the real asset so each test can tweak one field.
Map<String, dynamic> _json() => jsonDecode(_rawAsset()) as Map<String, dynamic>;

Matcher get _throwsRules => throwsA(isA<RulesFormatException>());

void main() {
  late GameRules rules;

  setUp(() => rules = GameRules.fromJsonString(_rawAsset()));

  group('attributes', () {
    test('defines exactly the 6 exclusive attributes', () {
      expect(rules.attributes.map((a) => a.code), [
        'VIG',
        'NUT',
        'REC',
        'SAV',
        'STR',
        'SER',
      ]);
      expect(rules.attribute(AttributeId.vig).name, 'Vigueur');
      expect(rules.attribute(AttributeId.nut).name, 'Nutrition');
      expect(rules.attribute(AttributeId.rec).name, 'Récupération');
      expect(rules.attribute(AttributeId.sav).name, 'Savoir');
      expect(rules.attribute(AttributeId.str).name, 'Structure');
      expect(rules.attribute(AttributeId.ser).name, 'Sérénité');
    });

    test('rejects a missing, duplicated or unknown attribute', () {
      final missing = _json()
        ..['attributes'] = (_json()['attributes'] as List).sublist(1);
      expect(() => GameRules.fromJson(missing), _throwsRules);

      final duplicated = _json();
      (duplicated['attributes'] as List)[1] = {'id': 'VIG', 'name': 'X'};
      expect(() => GameRules.fromJson(duplicated), _throwsRules);

      final unknown = _json();
      (unknown['attributes'] as List)[0] = {'id': 'ABC', 'name': 'X'};
      expect(() => GameRules.fromJson(unknown), _throwsRules);
    });
  });

  group('XP scale', () {
    test('awards the configured XP per difficulty', () {
      expect(rules.xpFor(XpDifficulty.easy), 10);
      expect(rules.xpFor(XpDifficulty.medium), 20);
      expect(rules.xpFor(XpDifficulty.hard), 40);
      expect(rules.xpFor(XpDifficulty.epic), 80);
      expect(rules.xpFor(XpDifficulty.monthlyChallenge), 120);
      expect(rules.xpScale.map((t) => t.label), [
        'Facile',
        'Moyenne',
        'Difficile',
        'Épique',
        'Défi Mensuel',
      ]);
    });

    test('rejects a non-ascending or non-positive scale', () {
      final flat = _json();
      ((flat['xpScale'] as List)[1] as Map)['xp'] = 10;
      expect(() => GameRules.fromJson(flat), _throwsRules);

      final zero = _json();
      ((zero['xpScale'] as List)[0] as Map)['xp'] = 0;
      expect(() => GameRules.fromJson(zero), _throwsRules);
    });

    test('rejects a quest worth more than the daily cap', () {
      final json = _json();
      ((json['xpScale'] as List)[4] as Map)['xp'] = 151;
      expect(() => GameRules.fromJson(json), _throwsRules);
    });
  });

  group('anti-abuse limits', () {
    test('match the configured guardrails', () {
      final limits = rules.antiAbuse;
      expect(limits.dailyXpCap, 150);
      expect(limits.maxValidationsPerDay, 12);
      expect(limits.minDelayBetweenValidations, const Duration(seconds: 60));
      expect(
        limits.minDelayFromActivationToValidation,
        const Duration(seconds: 600),
      );
      expect(limits.maxActiveQuests, 12);
      expect(limits.maxActiveCustomQuests, 6);
    });

    test('catch-up: J-1 at 100 %, charged to the previous day cap', () {
      final catchUp = rules.antiAbuse.catchUp;
      expect(catchUp.maxDaysBack, 1);
      expect(catchUp.xpPercent, 100);
      expect(catchUp.chargedToOriginalDayCap, isTrue);
      expect(catchUp.catchUpXp(rules.xpFor(XpDifficulty.epic)), 80);
    });

    test('rejects more custom quests than active quests', () {
      final json = _json();
      (json['antiAbuse'] as Map)['maxActiveCustomQuests'] = 13;
      expect(() => GameRules.fromJson(json), _throwsRules);
    });

    test('rejects a catch-up percentage outside 0–100', () {
      final json = _json();
      ((json['antiAbuse'] as Map)['catchUp'] as Map)['xpPercent'] = 150;
      expect(() => GameRules.fromJson(json), _throwsRules);
    });

    test('rejects a non-positive daily cap', () {
      final json = _json();
      (json['antiAbuse'] as Map)['dailyXpCap'] = 0;
      expect(() => GameRules.fromJson(json), _throwsRules);
    });
  });

  group('OVR tiers', () {
    test('define the 6 tiers with ascending thresholds', () {
      expect(rules.ovr.tiers.map((t) => (t.label, t.minOvr)), [
        ('Rookie', 0),
        ('Prospect', 50),
        ('Pro', 60),
        ('All-Star', 70),
        ('Superstar', 80),
        ('Legend', 90),
      ]);
      expect(rules.ovr.min, 0);
      expect(rules.ovr.max, 99);
    });

    test('tierFor resolves inclusive lower bounds', () {
      OvrTierId tierOf(int ovr) => rules.ovr.tierFor(ovr).id;
      expect(tierOf(0), OvrTierId.rookie);
      expect(tierOf(49), OvrTierId.rookie);
      expect(tierOf(50), OvrTierId.prospect);
      expect(tierOf(69), OvrTierId.pro);
      expect(tierOf(70), OvrTierId.allStar);
      expect(tierOf(80), OvrTierId.superstar);
      expect(tierOf(90), OvrTierId.legend);
      expect(tierOf(99), OvrTierId.legend);
    });

    test('tierFor clamps out-of-range values', () {
      expect(rules.ovr.tierFor(-5).id, OvrTierId.rookie);
      expect(rules.ovr.tierFor(150).id, OvrTierId.legend);
    });

    test('tierFor is monotonic (a higher OVR never lowers the tier)', () {
      for (var ovr = rules.ovr.min; ovr < rules.ovr.max; ovr++) {
        expect(
          rules.ovr.tierFor(ovr + 1).id.index,
          greaterThanOrEqualTo(rules.ovr.tierFor(ovr).id.index),
        );
      }
    });

    test('rejects unordered thresholds or a first tier above min', () {
      final unordered = _json();
      (((unordered['ovr'] as Map)['tiers'] as List)[2] as Map)['minOvr'] = 45;
      expect(() => GameRules.fromJson(unordered), _throwsRules);

      final gap = _json();
      (((gap['ovr'] as Map)['tiers'] as List)[0] as Map)['minOvr'] = 10;
      expect(() => GameRules.fromJson(gap), _throwsRules);
    });
  });

  group('immutability & parsing', () {
    test('lists are unmodifiable', () {
      expect(
        () => rules.attributes.add(
          const Attribute(id: AttributeId.vig, name: 'X'),
        ),
        throwsUnsupportedError,
      );
      expect(() => rules.xpScale.clear(), throwsUnsupportedError);
      expect(() => rules.ovr.tiers.removeLast(), throwsUnsupportedError);
    });

    test('value equality', () {
      expect(GameRules.fromJsonString(_rawAsset()), rules);
      expect(GameRules.fromJsonString(_rawAsset()).hashCode, rules.hashCode);
    });

    test('rejects invalid JSON, wrong types and unknown schema versions', () {
      expect(() => GameRules.fromJsonString('{'), _throwsRules);
      expect(() => GameRules.fromJsonString('[]'), _throwsRules);

      final wrongType = _json();
      (wrongType['antiAbuse'] as Map)['dailyXpCap'] = '150';
      expect(() => GameRules.fromJson(wrongType), _throwsRules);

      final future = _json()..['schemaVersion'] = 2;
      expect(() => GameRules.fromJson(future), _throwsRules);
    });
  });

  group('GameRulesAssetSource', () {
    TestWidgetsFlutterBinding.ensureInitialized();

    test('loads the bundled asset', () async {
      expect(await const GameRulesAssetSource().load(), rules);
    });
  });
}
