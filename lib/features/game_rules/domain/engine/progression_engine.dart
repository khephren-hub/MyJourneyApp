import 'dart:math' as math;

import '../models/archetype.dart';
import '../models/badge.dart';
import '../models/game_rules.dart';

/// Breakdown of the XP awarded for a single quest validation.
final class QuestXpCalculation {
  const QuestXpCalculation({
    required this.baseXp,
    required this.consistencyBonusPercent,
    required this.appliedBadgeBonusPercent,
    required this.uncappedXp,
    required this.awardedXp,
    required this.wasCappedByDailyLimit,
  });

  /// Base XP from the difficulty scale (10 / 20 / 40 / 80 / 120).
  final int baseXp;

  /// Consistency bonus applied (`25` if daily quest validated ≥ 3 times in
  /// 7 days, otherwise `0`).
  final int consistencyBonusPercent;

  /// Equipped badge bonus applied (sum of matching badges, capped at `25` %).
  final int appliedBadgeBonusPercent;

  /// XP before applying the daily 150 XP cap.
  final int uncappedXp;

  /// Final XP actually awarded (≥ 0, clamped by the remaining daily cap).
  final int awardedXp;

  /// `true` when the daily XP cap reduced [uncappedXp] to [awardedXp].
  final bool wasCappedByDailyLimit;

  @override
  bool operator ==(Object other) =>
      other is QuestXpCalculation &&
      other.baseXp == baseXp &&
      other.consistencyBonusPercent == consistencyBonusPercent &&
      other.appliedBadgeBonusPercent == appliedBadgeBonusPercent &&
      other.uncappedXp == uncappedXp &&
      other.awardedXp == awardedXp &&
      other.wasCappedByDailyLimit == wasCappedByDailyLimit;

  @override
  int get hashCode => Object.hash(
    baseXp,
    consistencyBonusPercent,
    appliedBadgeBonusPercent,
    uncappedXp,
    awardedXp,
    wasCappedByDailyLimit,
  );
}

/// Immutable progression snapshot for one attribute.
final class AttributeProgress {
  const AttributeProgress({
    required this.attribute,
    required this.totalXp,
    required this.level,
    required this.xpIntoCurrentLevel,
    required this.xpRequiredForNextLevel,
    required this.rating,
  });

  final AttributeId attribute;

  /// Monotonically non-decreasing cumulative XP for this attribute.
  final int totalXp;

  /// Uncapped level (no artificial ceiling on non-native attributes).
  final int level;

  /// XP already accumulated inside [level].
  final int xpIntoCurrentLevel;

  /// XP span needed to go from [level] to `level + 1`.
  final int xpRequiredForNextLevel;

  /// Normalized 0–99 rating used to compute global OVR (no artificial cap on
  /// non-native attributes).
  final int rating;

  @override
  bool operator ==(Object other) =>
      other is AttributeProgress &&
      other.attribute == attribute &&
      other.totalXp == totalXp &&
      other.level == level &&
      other.xpIntoCurrentLevel == xpIntoCurrentLevel &&
      other.xpRequiredForNextLevel == xpRequiredForNextLevel &&
      other.rating == rating;

  @override
  int get hashCode => Object.hash(
    attribute,
    totalXp,
    level,
    xpIntoCurrentLevel,
    xpRequiredForNextLevel,
    rating,
  );
}

/// Immutable global progression snapshot (6 attributes + OVR + OVR tier).
final class ProgressionSnapshot {
  ProgressionSnapshot({
    required Map<AttributeId, AttributeProgress> attributes,
    required this.ovr,
    required this.ovrTier,
  }) : attributes = Map.unmodifiable(attributes);

  final Map<AttributeId, AttributeProgress> attributes;

  /// Global Overall Rating (0–99), monotonically non-decreasing with XP.
  final int ovr;

  final OvrTier ovrTier;

  AttributeProgress of(AttributeId id) => attributes[id]!;

  @override
  bool operator ==(Object other) {
    if (other is! ProgressionSnapshot) return false;
    if (other.ovr != ovr || other.ovrTier != ovrTier) return false;
    for (final attr in AttributeId.values) {
      if (other.attributes[attr] != attributes[attr]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(
    ovr,
    ovrTier,
    Object.hashAll(AttributeId.values.map((a) => attributes[a])),
  );
}

/// Pure, deterministic progression rules engine (zero side effects, zero I/O).
///
/// Enforces:
/// - **Archetype-independent quest XP**: Affinity Circle coefficients
///   (100/60/40) are *never* applied to quest XP.
/// - **Affinity Circle badge progression**: `ΔPointsBadge(C) = X_base × Coeff`.
/// - **Zero punishment & no artificial caps**: levels and OVR are monotonically
///   non-decreasing with accumulated XP across all 6 attributes.
abstract final class ProgressionEngine {
  /// Consistency bonus (+25 %) when a daily quest is validated ≥ 3 times in
  /// the last 7 days.
  static const int consistencyBonusPercent = 25;

  /// Minimum validations of a daily quest within 7 days to trigger the
  /// consistency bonus.
  static const int consistencyMinValidationsIn7Days = 3;

  /// Maximum combined XP bonus from equipped badges (+25 %).
  static const int maxEquippedBadgeBonusPercent = 25;

  /// Base XP step for level progression: level `L` requires `50 × L × (L + 1)`
  /// cumulative XP (each level `L` costs `100 × L` XP).
  static const int _levelStepHalf = 50;

  /// Half-saturation constant (`√xp = 30`, i.e. 900 XP → rating 50 / Prospect)
  /// for the 0–99 attribute rating curve.
  static const double _ratingHalfSaturationSqrtXp = 30.0;

  // ---------------------------------------------------------------------------
  // 1. Quest XP (strictly independent of player archetype)
  // ---------------------------------------------------------------------------

  /// Computes the XP awarded for a quest validation.
  ///
  /// Applies only:
  /// 1. Base XP from [rules] (`10 / 20 / 40 / 80 / 120`).
  /// 2. Consistency bonus (`+25 %` if [cadence] is daily and
  ///    [dailyCompletionsLast7Days] ≥ 3).
  /// 3. Matching [equippedBadges] bonus, capped at `+25 %`.
  /// 4. Daily XP cap from [rules] (`150 XP/day`), given [xpEarnedOnTargetDay].
  ///
  /// Affinity Circle coefficients (1.00 / 0.60 / 0.40) are intentionally
  /// excluded from this calculation.
  static QuestXpCalculation calculateQuestXp({
    required GameRules rules,
    required XpDifficulty difficulty,
    required QuestCadence cadence,
    required AttributeId attribute,
    required int xpEarnedOnTargetDay,
    int dailyCompletionsLast7Days = 0,
    List<BadgeDefinition> equippedBadges = const [],
    bool isSocialOrCollaborative = false,
    SerQuestFocus? serFocus,
  }) {
    if (xpEarnedOnTargetDay < 0) {
      throw ArgumentError.value(
        xpEarnedOnTargetDay,
        'xpEarnedOnTargetDay',
        'Must be >= 0.',
      );
    }
    if (dailyCompletionsLast7Days < 0) {
      throw ArgumentError.value(
        dailyCompletionsLast7Days,
        'dailyCompletionsLast7Days',
        'Must be >= 0.',
      );
    }

    final baseXp = rules.xpFor(difficulty);
    final hasConsistency =
        cadence == QuestCadence.daily &&
        dailyCompletionsLast7Days >= consistencyMinValidationsIn7Days;
    final consistencyPct = hasConsistency ? consistencyBonusPercent : 0;

    final seenBadgeIds = <String>{};
    var rawBadgePct = 0;
    for (final badge in equippedBadges) {
      if (!seenBadgeIds.add(badge.id)) continue;
      if (_badgeAppliesToQuest(
        badge: badge,
        attribute: attribute,
        cadence: cadence,
        hasConsistency: hasConsistency,
        isSocialOrCollaborative:
            isSocialOrCollaborative ||
            (attribute == AttributeId.ser &&
                serFocus == SerQuestFocus.relational),
      )) {
        rawBadgePct += badge.xpBonusPercent;
      }
    }
    final appliedBadgePct = rawBadgePct.clamp(0, maxEquippedBadgeBonusPercent);

    // Exact integer half-up rounding: round(baseXp * (100 + bonusPct) / 100).
    final totalMultiplierPercent = 100 + consistencyPct + appliedBadgePct;
    final uncappedXp = (baseXp * totalMultiplierPercent + 50) ~/ 100;

    final dailyCap = rules.antiAbuse.dailyXpCap;
    final remainingCap = (dailyCap - xpEarnedOnTargetDay).clamp(0, dailyCap);
    final awardedXp = uncappedXp.clamp(0, remainingCap);

    return QuestXpCalculation(
      baseXp: baseXp,
      consistencyBonusPercent: consistencyPct,
      appliedBadgeBonusPercent: appliedBadgePct,
      uncappedXp: uncappedXp,
      awardedXp: awardedXp,
      wasCappedByDailyLimit: awardedXp < uncappedXp,
    );
  }

  static bool _badgeAppliesToQuest({
    required BadgeDefinition badge,
    required AttributeId attribute,
    required QuestCadence cadence,
    required bool hasConsistency,
    required bool isSocialOrCollaborative,
  }) => switch (badge.bonusScope) {
    BadgeBonusScope.vigNut =>
      attribute == AttributeId.vig || attribute == AttributeId.nut,
    BadgeBonusScope.sav => attribute == AttributeId.sav,
    BadgeBonusScope.strAndDailyConsistency =>
      attribute == AttributeId.str ||
          (cadence == QuestCadence.daily && hasConsistency),
    BadgeBonusScope.socialCollaborative => isSocialOrCollaborative,
    BadgeBonusScope.serRec =>
      attribute == AttributeId.ser || attribute == AttributeId.rec,
  };

  // ---------------------------------------------------------------------------
  // 2. Badge progression (Affinity Circle: 1.00 / 0.60 / 0.40)
  // ---------------------------------------------------------------------------

  /// Computes `ΔPointsBadge(C) = baseXp × CoeffAffinité(archetype, sphere)`
  /// for a single badge sphere [sphere].
  static double calculateBadgeSpherePoints({
    required int baseXp,
    required Archetype archetype,
    required BadgeSphere sphere,
  }) {
    if (baseXp < 0) {
      throw ArgumentError.value(baseXp, 'baseXp', 'Must be >= 0.');
    }
    return _round2(baseXp * archetype.badgeCoefficientFor(sphere));
  }

  /// Computes the badge progression delta per [BadgeSphere] for a quest with
  /// [baseXp] in [attribute], applying both the attribute-to-sphere mapping
  /// (`VIG`/`NUT`→`PHY`, `SAV`→`INT`, `STR`→`DIS`, `REC`→50% `PHY` + 50% `MEN`,
  /// `SER`→`SOC` or `MEN`) and the player's Affinity Circle coefficient.
  static Map<BadgeSphere, double> calculateBadgeProgressForQuest({
    required int baseXp,
    required ArchetypeCatalog catalog,
    required ArchetypeId playerArchetype,
    required AttributeId attribute,
    SerQuestFocus? serFocus,
  }) {
    if (baseXp < 0) {
      throw ArgumentError.value(baseXp, 'baseXp', 'Must be >= 0.');
    }
    final archetype = catalog.byId(playerArchetype);
    final sphereShares = catalog.attributeSphereMapping.spheresFor(
      attribute,
      serFocus: serFocus,
    );
    return Map.unmodifiable({
      for (final entry in sphereShares.entries)
        entry.key: _round2(
          baseXp * entry.value * archetype.badgeCoefficientFor(entry.key),
        ),
    });
  }

  static double _round2(double value) => (value * 100).round() / 100;

  // ---------------------------------------------------------------------------
  // 3. Attribute levels & Global OVR (no artificial cap on non-native spheres)
  // ---------------------------------------------------------------------------

  /// Cumulative XP required to reach [level] (`50 × level × (level + 1)`).
  static int cumulativeXpForLevel(int level) {
    if (level < 0) {
      throw ArgumentError.value(level, 'level', 'Must be >= 0.');
    }
    return _levelStepHalf * level * (level + 1);
  }

  /// Computes the uncapped level for a given cumulative [totalXp] (≥ 0).
  static int levelForXp(int totalXp) {
    if (totalXp < 0) {
      throw ArgumentError.value(totalXp, 'totalXp', 'Must be >= 0.');
    }
    if (totalXp == 0) return 0;

    // Solve 50 * L * (L + 1) <= totalXp  =>  L = floor((-1 + sqrt(1 + 4*xp/50)) / 2)
    var level = ((-1 + math.sqrt(1 + (4 * totalXp) / _levelStepHalf)) / 2)
        .floor();
    // Exact integer guard against floating-point boundary rounding.
    while (cumulativeXpForLevel(level + 1) <= totalXp) {
      level++;
    }
    while (level > 0 && cumulativeXpForLevel(level) > totalXp) {
      level--;
    }
    return level;
  }

  /// Computes a normalized 0–99 rating for an attribute from its [totalXp].
  /// Identical for all 6 attributes (no artificial cap on non-native ones).
  static int attributeRatingForXp(int totalXp) {
    if (totalXp < 0) {
      throw ArgumentError.value(totalXp, 'totalXp', 'Must be >= 0.');
    }
    if (totalXp == 0) return 0;
    final root = math.sqrt(totalXp);
    final raw = (100.0 * root / (root + _ratingHalfSaturationSqrtXp)).floor();
    return raw.clamp(0, 99);
  }

  /// Computes the full [AttributeProgress] for [attribute] from [totalXp].
  static AttributeProgress calculateAttributeProgress({
    required AttributeId attribute,
    required int totalXp,
  }) {
    final level = levelForXp(totalXp);
    final currentFloor = cumulativeXpForLevel(level);
    final nextFloor = cumulativeXpForLevel(level + 1);
    return AttributeProgress(
      attribute: attribute,
      totalXp: totalXp,
      level: level,
      xpIntoCurrentLevel: totalXp - currentFloor,
      xpRequiredForNextLevel: nextFloor - currentFloor,
      rating: attributeRatingForXp(totalXp),
    );
  }

  /// Computes all 6 attribute levels/ratings and the global OVR (0–99) + tier
  /// from [xpByAttribute].
  ///
  /// When [archetype] is provided, OVR is the weighted average of the 6
  /// attribute ratings using [Archetype.weights]; otherwise an equal average
  /// (1/6 per attribute) is used. Every attribute can reach 99 with no
  /// artificial ceiling on non-native categories.
  static ProgressionSnapshot calculateProgression({
    required GameRules rules,
    required Map<AttributeId, int> xpByAttribute,
    Archetype? archetype,
  }) {
    final progressByAttribute = <AttributeId, AttributeProgress>{};
    var weightedRatingSum = 0.0;
    final equalWeight = 1.0 / AttributeId.values.length;

    for (final attr in AttributeId.values) {
      final xp = xpByAttribute[attr] ?? 0;
      final progress = calculateAttributeProgress(attribute: attr, totalXp: xp);
      progressByAttribute[attr] = progress;
      final weight = archetype?.weightOf(attr) ?? equalWeight;
      weightedRatingSum += progress.rating * weight;
    }

    final ovr = weightedRatingSum.round().clamp(rules.ovr.min, rules.ovr.max);
    return ProgressionSnapshot(
      attributes: progressByAttribute,
      ovr: ovr,
      ovrTier: rules.ovr.tierFor(ovr),
    );
  }
}
