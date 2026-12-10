import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:myjourney/features/game_rules/data/datasources/badges_asset_source.dart';
import 'package:myjourney/features/game_rules/domain/models/archetype.dart';
import 'package:myjourney/features/game_rules/domain/models/badge.dart';
import 'package:myjourney/features/game_rules/domain/models/rules_json.dart';

String _rawAsset() => File('assets/config/badges.json').readAsStringSync();

Map<String, dynamic> _json() => jsonDecode(_rawAsset()) as Map<String, dynamic>;

Matcher get _throwsRules => throwsA(isA<RulesFormatException>());

void main() {
  late BadgeCatalog catalog;

  setUp(() => catalog = BadgeCatalog.fromJsonString(_rawAsset()));

  group('structure & 5 spheres', () {
    test('defines exactly 50 badges split into 5 spheres of 10', () {
      expect(catalog.badges.length, 50);
      expect(catalog.badges.map((b) => b.id).toSet().length, 50);
      expect(catalog.categories.map((c) => c.sphere), BadgeSphere.values);

      for (final sphere in BadgeSphere.values) {
        final group = catalog.bySphere(sphere);
        expect(group.length, 10, reason: sphere.code);
        expect(group.map((b) => b.requiredPoints), const [
          50,
          150,
          300,
          500,
          800,
          1200,
          1700,
          2300,
          3000,
          4000,
        ]);
      }
      expect(catalog.byId('PHY-01').requiredPoints, 50);
      expect(catalog.byId('PHY-10').requiredPoints, 4000);
      expect(catalog.byId('MEN-10').requiredPoints, 4000);
    });

    test(
      'each sphere has the expected native archetype and equipped XP bonus',
      () {
        void check(
          BadgeSphere sphere,
          String name,
          ArchetypeId nativeArchetype,
          BadgeBonusScope scope,
          int percent,
        ) {
          final cat = catalog.category(sphere);
          expect(cat.name, name);
          expect(cat.nativeArchetype, nativeArchetype);
          expect(cat.bonusScope, scope);
          expect(cat.xpBonusPercent, percent);
          for (final badge in catalog.bySphere(sphere)) {
            expect(badge.bonusScope, scope);
            expect(badge.xpBonusPercent, percent);
          }
        }

        check(
          BadgeSphere.phy,
          'Physique',
          ArchetypeId.athlete,
          BadgeBonusScope.vigNut,
          5,
        );
        check(
          BadgeSphere.intellect,
          'Intellect',
          ArchetypeId.student,
          BadgeBonusScope.sav,
          10,
        );
        check(
          BadgeSphere.dis,
          'Discipline',
          ArchetypeId.entrepreneur,
          BadgeBonusScope.strAndDailyConsistency,
          5,
        );
        check(
          BadgeSphere.soc,
          'Social',
          ArchetypeId.federator,
          BadgeBonusScope.socialCollaborative,
          5,
        );
        check(
          BadgeSphere.men,
          'Mental',
          ArchetypeId.sage,
          BadgeBonusScope.serRec,
          5,
        );
      },
    );

    test(
      'rejects wrong count, bad id, wrong threshold or mismatched bonus',
      () {
        final missing = _json();
        (missing['badges'] as List).removeLast();
        expect(() => BadgeCatalog.fromJson(missing), _throwsRules);

        final badId = _json();
        ((badId['badges'] as List)[0] as Map)['id'] = 'PHY-99';
        expect(() => BadgeCatalog.fromJson(badId), _throwsRules);

        final badThreshold = _json();
        ((badThreshold['badges'] as List)[0] as Map)['requiredPoints'] = 60;
        expect(() => BadgeCatalog.fromJson(badThreshold), _throwsRules);

        final wrongBonus = _json();
        ((wrongBonus['badges'] as List)[0] as Map)['xpBonusPercent'] = 10;
        expect(() => BadgeCatalog.fromJson(wrongBonus), _throwsRules);
      },
    );
  });

  group('reachability & monotonicity', () {
    test(
      'all 50 badges are 100 % reachable regardless of chosen archetype',
      () {
        final archetypes = ArchetypeCatalog.fromJsonString(
          File('assets/config/archetypes.json').readAsStringSync(),
        );
        expect(catalog.areAllReachableByAllArchetypes(archetypes), isTrue);

        // Even a distant sphere (0.40 coefficient) reaches 4000 pts in finite steps.
        for (final archetype in archetypes.archetypes) {
          for (final sphere in BadgeSphere.values) {
            final coeff = archetype.badgeCoefficientFor(sphere);
            expect(coeff, greaterThanOrEqualTo(0.4));
          }
        }
      },
    );

    test('unlockedFor is monotonic (more points never revokes a badge)', () {
      final low = catalog.unlockedFor(const {BadgeSphere.phy: 300});
      final high = catalog.unlockedFor(const {BadgeSphere.phy: 1200});
      expect(low.map((b) => b.id), ['PHY-01', 'PHY-02', 'PHY-03']);
      expect(high.map((b) => b.id), containsAll(low.map((b) => b.id)));
      expect(high.length, 6);
    });
  });

  group('immutability, equality & asset loading', () {
    TestWidgetsFlutterBinding.ensureInitialized();

    test('collections are unmodifiable and value equality holds', () {
      expect(() => catalog.thresholds.clear(), throwsUnsupportedError);
      expect(() => catalog.categories.clear(), throwsUnsupportedError);
      expect(() => catalog.badges.clear(), throwsUnsupportedError);
      final copy = BadgeCatalog.fromJsonString(_rawAsset());
      expect(copy, catalog);
      expect(copy.hashCode, catalog.hashCode);
    });

    test('BadgesAssetSource loads the bundled asset', () async {
      expect(await const BadgesAssetSource().load(), catalog);
    });
  });
}
