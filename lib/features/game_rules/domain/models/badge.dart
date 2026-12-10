import 'dart:convert';

import 'archetype.dart';
import 'rules_json.dart';

/// Scope to which an equipped badge's XP bonus applies.
enum BadgeBonusScope {
  vigNut('vig_nut'),
  sav('sav'),
  strAndDailyConsistency('str_and_daily_consistency'),
  socialCollaborative('social_collaborative'),
  serRec('ser_rec');

  const BadgeBonusScope(this.code);

  final String code;

  static BadgeBonusScope fromCode(String code) => values.firstWhere(
    (s) => s.code == code,
    orElse: () =>
        throw RulesFormatException('Unknown badge bonus scope "$code".'),
  );
}

/// Sphere category metadata and its equipped XP bonus.
final class BadgeCategory {
  BadgeCategory({
    required this.sphere,
    required this.name,
    required this.nativeArchetype,
    required this.bonusScope,
    required this.xpBonusPercent,
    required this.bonusDescription,
  }) {
    if (name.trim().isEmpty) {
      throw RulesFormatException(
        'Badge category "${sphere.code}" name is empty.',
      );
    }
    if (bonusDescription.trim().isEmpty) {
      throw RulesFormatException(
        'Badge category "${sphere.code}" bonusDescription is empty.',
      );
    }
    if (xpBonusPercent <= 0) {
      throw RulesFormatException(
        'Badge category "${sphere.code}" xpBonusPercent must be > 0.',
      );
    }
    if (nativeArchetype.expectedNativeSphere != sphere) {
      throw RulesFormatException(
        'Badge category "${sphere.code}" nativeArchetype must match '
        'sphere (got ${nativeArchetype.code}).',
      );
    }
  }

  factory BadgeCategory.fromJson(JsonObject json) => BadgeCategory(
    sphere: BadgeSphere.fromCode(json.string('sphere')),
    name: json.string('name'),
    nativeArchetype: ArchetypeId.fromCode(json.string('nativeArchetype')),
    bonusScope: BadgeBonusScope.fromCode(json.string('bonusScope')),
    xpBonusPercent: json.integer('xpBonusPercent'),
    bonusDescription: json.string('bonusDescription'),
  );

  final BadgeSphere sphere;
  final String name;
  final ArchetypeId nativeArchetype;
  final BadgeBonusScope bonusScope;
  final int xpBonusPercent;
  final String bonusDescription;

  @override
  bool operator ==(Object other) =>
      other is BadgeCategory &&
      other.sphere == sphere &&
      other.name == name &&
      other.nativeArchetype == nativeArchetype &&
      other.bonusScope == bonusScope &&
      other.xpBonusPercent == xpBonusPercent &&
      other.bonusDescription == bonusDescription;

  @override
  int get hashCode => Object.hash(
    sphere,
    name,
    nativeArchetype,
    bonusScope,
    xpBonusPercent,
    bonusDescription,
  );
}

/// Immutable badge definition tied to one of the 5 development spheres.
///
/// Every badge is 100 % reachable regardless of the player's archetype (via
/// the Affinity Circle), and once unlocked is never revoked (zero-punishment).
final class BadgeDefinition {
  BadgeDefinition({
    required this.id,
    required this.sphere,
    required this.tier,
    required this.name,
    required this.description,
    required this.requiredPoints,
    required this.bonusScope,
    required this.xpBonusPercent,
  }) {
    if (id.trim().isEmpty) {
      throw const RulesFormatException('Badge id must not be empty.');
    }
    if (tier < 1 || tier > BadgeCatalog.expectedBadgesPerSphere) {
      throw RulesFormatException('Badge "$id" tier must be 1–10.');
    }
    if (name.trim().isEmpty) {
      throw RulesFormatException('Badge "$id" name must not be empty.');
    }
    if (description.trim().isEmpty) {
      throw RulesFormatException('Badge "$id" description must not be empty.');
    }
    if (requiredPoints <= 0) {
      throw RulesFormatException('Badge "$id" requiredPoints must be > 0.');
    }
    if (xpBonusPercent <= 0) {
      throw RulesFormatException('Badge "$id" xpBonusPercent must be > 0.');
    }
  }

  factory BadgeDefinition.fromJson(JsonObject json) => BadgeDefinition(
    id: json.string('id'),
    sphere: BadgeSphere.fromCode(json.string('sphere')),
    tier: json.integer('tier'),
    name: json.string('name'),
    description: json.string('description'),
    requiredPoints: json.integer('requiredPoints'),
    bonusScope: BadgeBonusScope.fromCode(json.string('bonusScope')),
    xpBonusPercent: json.integer('xpBonusPercent'),
  );

  /// Stable badge ID (`PHY-01`..`MEN-10`), safe to persist in `events`.
  final String id;
  final BadgeSphere sphere;

  /// Rank within its sphere (1 to 10).
  final int tier;
  final String name;
  final String description;

  /// Cumulative affinity points in [sphere] needed to unlock this badge.
  final int requiredPoints;
  final BadgeBonusScope bonusScope;
  final int xpBonusPercent;

  /// Returns `true` when [accumulatedSpherePoints] reaches [requiredPoints].
  bool isUnlockedAt(double accumulatedSpherePoints) =>
      accumulatedSpherePoints >= requiredPoints;

  @override
  bool operator ==(Object other) =>
      other is BadgeDefinition &&
      other.id == id &&
      other.sphere == sphere &&
      other.tier == tier &&
      other.name == name &&
      other.description == description &&
      other.requiredPoints == requiredPoints &&
      other.bonusScope == bonusScope &&
      other.xpBonusPercent == xpBonusPercent;

  @override
  int get hashCode => Object.hash(
    id,
    sphere,
    tier,
    name,
    description,
    requiredPoints,
    bonusScope,
    xpBonusPercent,
  );

  @override
  String toString() => 'BadgeDefinition($id, ${sphere.code}, $requiredPoints)';
}

/// Immutable catalog of all 50 sphere badges loaded from
/// `assets/config/badges.json`.
final class BadgeCatalog {
  BadgeCatalog({
    required this.schemaVersion,
    required List<int> thresholds,
    required List<BadgeCategory> categories,
    required List<BadgeDefinition> badges,
  }) : thresholds = List.unmodifiable(thresholds),
       categories = List.unmodifiable(categories),
       badges = List.unmodifiable(badges) {
    _validate();
  }

  factory BadgeCatalog.fromJson(Map<String, Object?> map) {
    final json = JsonObject(map);
    return BadgeCatalog(
      schemaVersion: json.integer('schemaVersion'),
      thresholds: json.integers('thresholds'),
      categories: json
          .objects('categories')
          .map(BadgeCategory.fromJson)
          .toList(),
      badges: json.objects('badges').map(BadgeDefinition.fromJson).toList(),
    );
  }

  factory BadgeCatalog.fromJsonString(String source) {
    final Object? decoded;
    try {
      decoded = jsonDecode(source);
    } on FormatException catch (e) {
      throw RulesFormatException('Invalid JSON: ${e.message}');
    }
    if (decoded is! Map<String, Object?>) {
      throw const RulesFormatException('badges.json: expected an object.');
    }
    return BadgeCatalog.fromJson(decoded);
  }

  static const int supportedSchemaVersion = 1;
  static const int expectedTotalBadges = 50;
  static const int expectedBadgesPerSphere = 10;

  /// Standard 10-tier affinity point milestones shared by all 5 spheres.
  static const List<int> expectedThresholds = [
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
  ];

  final int schemaVersion;

  /// The 10 affinity point thresholds per sphere (unmodifiable).
  final List<int> thresholds;

  /// The 5 sphere categories in [BadgeSphere] order (unmodifiable).
  final List<BadgeCategory> categories;

  /// The 50 badges (unmodifiable).
  final List<BadgeDefinition> badges;

  BadgeCategory category(BadgeSphere sphere) => categories[sphere.index];

  List<BadgeDefinition> bySphere(BadgeSphere sphere) =>
      badges.where((b) => b.sphere == sphere).toList(growable: false);

  BadgeDefinition byId(String id) => badges.firstWhere(
    (b) => b.id == id,
    orElse: () => throw RulesFormatException('Unknown badge "$id".'),
  );

  /// Returns all badges unlocked for the given cumulative [spherePoints].
  List<BadgeDefinition> unlockedFor(Map<BadgeSphere, double> spherePoints) =>
      badges
          .where((b) => b.isUnlockedAt(spherePoints[b.sphere] ?? 0.0))
          .toList(growable: false);

  /// Verifies that every badge in this catalog is 100 % reachable by every
  /// archetype in [archetypes] (every archetype earns strictly positive
  /// progression on every sphere).
  bool areAllReachableByAllArchetypes(ArchetypeCatalog archetypes) {
    for (final archetype in archetypes.archetypes) {
      for (final badge in badges) {
        if (archetype.badgeCoefficientFor(badge.sphere) <= 0) {
          return false;
        }
      }
    }
    return true;
  }

  void _validate() {
    if (schemaVersion < 1 || schemaVersion > supportedSchemaVersion) {
      throw RulesFormatException(
        'Unsupported schemaVersion $schemaVersion '
        '(supported: $supportedSchemaVersion).',
      );
    }
    if (!listEquals(thresholds, expectedThresholds)) {
      throw RulesFormatException(
        'thresholds must be $expectedThresholds (got $thresholds).',
      );
    }
    final actualSpheres = categories.map((c) => c.sphere).toList();
    if (!listEquals(actualSpheres, BadgeSphere.values)) {
      throw RulesFormatException(
        'Expected categories ${BadgeSphere.values.map((e) => e.code).join(', ')} '
        'in this order.',
      );
    }
    if (badges.length != expectedTotalBadges) {
      throw RulesFormatException(
        'Expected exactly $expectedTotalBadges badges (got ${badges.length}).',
      );
    }

    final seenIds = <String>{};
    for (final badge in badges) {
      if (!seenIds.add(badge.id)) {
        throw RulesFormatException('Duplicate badge id "${badge.id}".');
      }
      final cat = category(badge.sphere);
      if (badge.bonusScope != cat.bonusScope ||
          badge.xpBonusPercent != cat.xpBonusPercent) {
        throw RulesFormatException(
          'Badge "${badge.id}" bonus must match category ${cat.sphere.code} '
          '(${cat.bonusScope.code}, +${cat.xpBonusPercent}%).',
        );
      }
    }

    for (final sphere in BadgeSphere.values) {
      final group = bySphere(sphere);
      if (group.length != expectedBadgesPerSphere) {
        throw RulesFormatException(
          'Sphere ${sphere.code} must have exactly '
          '$expectedBadgesPerSphere badges (got ${group.length}).',
        );
      }
      for (var i = 0; i < group.length; i++) {
        final badge = group[i];
        final expectedTier = i + 1;
        final expectedId =
            '${sphere.code}-${expectedTier.toString().padLeft(2, '0')}';
        if (badge.id != expectedId) {
          throw RulesFormatException(
            'Expected badge id "$expectedId" (got "${badge.id}").',
          );
        }
        if (badge.tier != expectedTier) {
          throw RulesFormatException(
            'Badge "${badge.id}" must have tier $expectedTier (got ${badge.tier}).',
          );
        }
        if (badge.requiredPoints != expectedThresholds[i]) {
          throw RulesFormatException(
            'Badge "${badge.id}" must require ${expectedThresholds[i]} points '
            '(got ${badge.requiredPoints}).',
          );
        }
      }
    }
  }

  @override
  bool operator ==(Object other) =>
      other is BadgeCatalog &&
      other.schemaVersion == schemaVersion &&
      listEquals(other.thresholds, thresholds) &&
      listEquals(other.categories, categories) &&
      listEquals(other.badges, badges);

  @override
  int get hashCode => Object.hash(
    schemaVersion,
    Object.hashAll(thresholds),
    Object.hashAll(categories),
    Object.hashAll(badges),
  );
}
