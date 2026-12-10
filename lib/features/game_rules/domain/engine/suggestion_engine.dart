import '../models/archetype.dart';
import '../models/attribute.dart';

/// A candidate quest paired with its computed deterministic suggestion score.
final class ScoredQuest {
  const ScoredQuest({
    required this.quest,
    required this.score,
    required this.isNative,
    required this.isRecentlyCompleted,
  });

  final NativeQuestTemplate quest;

  /// `S(q) = W_archetype(attr) × (1 + (100 - Level_attr) / 100) × F_novelty(q)`.
  final double score;

  /// `true` if [quest] belongs to the player's archetype's 18 native quests.
  final bool isNative;

  /// `true` if [quest] was recently validated (`F_novelty = 0.20`).
  final bool isRecentlyCompleted;

  @override
  bool operator ==(Object other) =>
      other is ScoredQuest &&
      other.quest == quest &&
      other.score == score &&
      other.isNative == isNative &&
      other.isRecentlyCompleted == isRecentlyCompleted;

  @override
  int get hashCode => Object.hash(quest, score, isNative, isRecentlyCompleted);

  @override
  String toString() =>
      'ScoredQuest(${quest.id}, score=${score.toStringAsFixed(4)}, native=$isNative)';
}

/// Pair of suggested quests selected by [SuggestionEngine]: 1 daily + 1 monthly.
final class QuestSuggestions {
  const QuestSuggestions({required this.daily, required this.monthly});

  final ScoredQuest? daily;
  final ScoredQuest? monthly;

  @override
  bool operator ==(Object other) =>
      other is QuestSuggestions &&
      other.daily == daily &&
      other.monthly == monthly;

  @override
  int get hashCode => Object.hash(daily, monthly);
}

/// Pure, deterministic quest suggestion engine.
///
/// Scores every candidate quest using:
/// `S(q) = W_archetype(attr_q) × (1 + (100 - Level_attr_q) / 100) × F_novelty(q)`
/// where `F_novelty(q)` is `0.20` if recently validated, otherwise `1.00`.
///
/// Prioritizes the player's 18 native quests and falls back to the 72 other
/// catalog quests when the native pool for a cadence is saturated (all native
/// candidates are already active or recently validated).
abstract final class SuggestionEngine {
  /// Novelty factor for a quest not recently validated.
  static const double freshNoveltyFactor = 1.0;

  /// Novelty factor for a quest validated recently.
  static const double recentNoveltyFactor = 0.20;

  static const double _scoreTieEpsilon = 1e-12;

  /// Computes `S(q)` for a single [quest] given the player's [archetype],
  /// current [attributeLevels] (missing entries default to 0), and
  /// [recentlyCompletedQuestIds].
  static double scoreQuest({
    required NativeQuestTemplate quest,
    required Archetype archetype,
    required Map<AttributeId, int> attributeLevels,
    Set<String> recentlyCompletedQuestIds = const {},
  }) {
    final rawLevel = attributeLevels[quest.attribute] ?? 0;
    if (rawLevel < 0) {
      throw ArgumentError.value(
        rawLevel,
        'attributeLevels[${quest.attribute.code}]',
        'Level must be >= 0.',
      );
    }
    final weight = archetype.weightOf(quest.attribute);
    // Clamp level at 100 in the catch-up term so levels > 100 never invert or
    // penalize the score (factor remains in [1.0, 2.0]).
    final clampedLevel = rawLevel.clamp(0, 100);
    final levelFactor = 1.0 + (100 - clampedLevel) / 100.0;
    final noveltyFactor = recentlyCompletedQuestIds.contains(quest.id)
        ? recentNoveltyFactor
        : freshNoveltyFactor;
    return weight * levelFactor * noveltyFactor;
  }

  /// Deterministically selects 1 daily quest and 1 monthly quest.
  ///
  /// - Excludes quests already present in [activeQuestIds].
  /// - Prioritizes fresh quests from the player's 18 native quests.
  /// - Falls back to fresh quests from the 72 other catalog quests when the
  ///   native pool for that cadence is saturated (all native quests of that
  ///   cadence are active or recently validated).
  /// - If the entire catalog for that cadence is recently validated, picks the
  ///   highest-scoring non-active quest overall (preferring native on tie).
  static QuestSuggestions suggest({
    required ArchetypeCatalog catalog,
    required ArchetypeId playerArchetype,
    required Map<AttributeId, int> attributeLevels,
    Set<String> activeQuestIds = const {},
    Set<String> recentlyCompletedQuestIds = const {},
  }) {
    return QuestSuggestions(
      daily: _selectForCadence(
        catalog: catalog,
        playerArchetype: playerArchetype,
        cadence: QuestCadence.daily,
        attributeLevels: attributeLevels,
        activeQuestIds: activeQuestIds,
        recentlyCompletedQuestIds: recentlyCompletedQuestIds,
      ),
      monthly: _selectForCadence(
        catalog: catalog,
        playerArchetype: playerArchetype,
        cadence: QuestCadence.monthly,
        attributeLevels: attributeLevels,
        activeQuestIds: activeQuestIds,
        recentlyCompletedQuestIds: recentlyCompletedQuestIds,
      ),
    );
  }

  static ScoredQuest? _selectForCadence({
    required ArchetypeCatalog catalog,
    required ArchetypeId playerArchetype,
    required QuestCadence cadence,
    required Map<AttributeId, int> attributeLevels,
    required Set<String> activeQuestIds,
    required Set<String> recentlyCompletedQuestIds,
  }) {
    final archetype = catalog.byId(playerArchetype);
    final nativeIds = archetype.quests.map((q) => q.id).toSet();

    final freshNative = <ScoredQuest>[];
    final freshFallback = <ScoredQuest>[];
    final saturatedAll = <ScoredQuest>[];

    for (final quest in catalog.allQuests) {
      if (quest.cadence != cadence) continue;
      if (activeQuestIds.contains(quest.id)) continue;

      final isNative = nativeIds.contains(quest.id);
      final isRecent = recentlyCompletedQuestIds.contains(quest.id);
      final scored = ScoredQuest(
        quest: quest,
        score: scoreQuest(
          quest: quest,
          archetype: archetype,
          attributeLevels: attributeLevels,
          recentlyCompletedQuestIds: recentlyCompletedQuestIds,
        ),
        isNative: isNative,
        isRecentlyCompleted: isRecent,
      );

      if (!isRecent) {
        if (isNative) {
          freshNative.add(scored);
        } else {
          freshFallback.add(scored);
        }
      } else {
        saturatedAll.add(scored);
      }
    }

    final pool = freshNative.isNotEmpty
        ? freshNative
        : (freshFallback.isNotEmpty ? freshFallback : saturatedAll);
    if (pool.isEmpty) return null;

    pool.sort(_compareScoredQuests);
    return pool.first;
  }

  /// Deterministic descending score comparator with stable tie-breakers:
  /// 1. Higher score first.
  /// 2. Native quest before fallback quest.
  /// 3. Attribute enum order (`VIG`..`SER`).
  /// 4. Lexicographical quest ID.
  static int _compareScoredQuests(ScoredQuest a, ScoredQuest b) {
    final diff = b.score - a.score;
    if (diff.abs() > _scoreTieEpsilon) {
      return diff > 0 ? 1 : -1;
    }
    if (a.isNative != b.isNative) {
      return a.isNative ? -1 : 1;
    }
    final attrCompare = a.quest.attribute.index.compareTo(
      b.quest.attribute.index,
    );
    if (attrCompare != 0) return attrCompare;
    return a.quest.id.compareTo(b.quest.id);
  }
}
