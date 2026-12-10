import '../../features/game_rules/domain/engine/progression_engine.dart';
import '../../features/game_rules/domain/models/archetype.dart';
import '../../features/game_rules/domain/models/badge.dart';
import '../../features/game_rules/domain/models/game_rules.dart';
import '../database/app_database.dart';
import '../database/tables.dart';

/// Complete player progression state deterministically reconstructed by
/// replaying the append-only `events` table.
final class ReplayedPlayerState {
  ReplayedPlayerState({
    required this.archetype,
    required this.profile,
    required Map<AttributeId, int> xpByAttribute,
    required Map<BadgeSphere, double> badgeSpherePoints,
    required this.progression,
    required List<BadgeDefinition> unlockedBadges,
    required Set<String> equippedBadgeIds,
    required this.totalQuestsValidated,
    required this.activeDaysCount,
    required this.replayedEventCount,
  }) : xpByAttribute = Map.unmodifiable(xpByAttribute),
       badgeSpherePoints = Map.unmodifiable(badgeSpherePoints),
       unlockedBadges = List.unmodifiable(unlockedBadges),
       equippedBadgeIds = Set.unmodifiable(equippedBadgeIds);

  final Archetype archetype;
  final PlayerProfileRow profile;

  /// Cumulative XP per attribute reconstructed from `events`.
  final Map<AttributeId, int> xpByAttribute;

  /// Cumulative weighted badge points per sphere reconstructed from `events`.
  final Map<BadgeSphere, double> badgeSpherePoints;

  /// Attribute levels, ratings, global OVR and OVR tier.
  final ProgressionSnapshot progression;

  /// All badges unlocked (monotonic; never revoked).
  final List<BadgeDefinition> unlockedBadges;

  /// Currently equipped badge IDs reconstructed from `badge_equipped` events.
  final Set<String> equippedBadgeIds;

  final int totalQuestsValidated;
  final int activeDaysCount;
  final int replayedEventCount;
}

/// Reconstructs the player's entire progression state (XP, levels, OVR,
/// sphere points, unlocked badges) solely by replaying the `events` table.
class PlayerStateRepository {
  PlayerStateRepository({
    required this.database,
    required this.rules,
    required this.archetypes,
    required this.badges,
  }) : _nativeQuestsById = {for (final q in archetypes.allQuests) q.id: q};

  final AppDatabase database;
  final GameRules rules;
  final ArchetypeCatalog archetypes;
  final BadgeCatalog badges;

  final Map<String, NativeQuestTemplate> _nativeQuestsById;

  /// Returns `true` when no local profile exists (initial launch or after
  /// [DataPortabilityRepository.wipeAllData]).
  Future<bool> isOnboardingRequired() async =>
      (await database.getPlayerProfile()) == null;

  /// Deterministically replays every row in `events` to compute the current
  /// [ReplayedPlayerState], or `null` if the player has not completed
  /// onboarding yet.
  Future<ReplayedPlayerState?> replayPlayerState() async {
    final profile = await database.getPlayerProfile();
    if (profile == null) return null;

    final archetypeId = ArchetypeId.fromCode(profile.archetypeId);
    final archetype = archetypes.byId(archetypeId);

    final events = await database.getAllEvents();
    final trackedQuests = {
      for (final q in await database.getAllTrackedQuests()) q.questId: q,
    };
    final customQuests = {
      for (final q in await database.getCustomQuests()) q.customId: q,
    };

    final xpByAttribute = <AttributeId, int>{
      for (final attr in AttributeId.values) attr: 0,
    };
    final spherePoints = <BadgeSphere, double>{
      for (final sphere in BadgeSphere.values) sphere: 0.0,
    };
    final explicitUnlockedBadgeIds = <String>{};
    final equippedBadgeIds = <String>{};
    final activeDates = <String>{};
    var validatedCount = 0;

    for (final event in events) {
      switch (event.type) {
        case EventTypes.questValidated:
          validatedCount++;
          activeDates.add(event.logicalDate);
          final meta = _resolveQuestMeta(
            entityId: event.entityId,
            trackedQuests: trackedQuests,
            customQuests: customQuests,
          );
          if (meta != null) {
            xpByAttribute[meta.attribute] =
                xpByAttribute[meta.attribute]! + event.xpCredited;

            final baseXp = rules.xpFor(meta.difficulty);
            final deltas = ProgressionEngine.calculateBadgeProgressForQuest(
              baseXp: baseXp,
              catalog: archetypes,
              playerArchetype: archetypeId,
              attribute: meta.attribute,
              serFocus: meta.serFocus,
            );
            for (final entry in deltas.entries) {
              spherePoints[entry.key] = _round2(
                spherePoints[entry.key]! + entry.value,
              );
            }
          }
        case EventTypes.badgeUnlocked:
          explicitUnlockedBadgeIds.add(event.entityId);
        case EventTypes.badgeEquipped:
          // Enforce max 1 equipped badge per sphere during replay.
          final target = badges.byId(event.entityId);
          equippedBadgeIds.removeWhere(
            (id) => badges.byId(id).sphere == target.sphere,
          );
          if (equippedBadgeIds.length < 3) {
            equippedBadgeIds.add(event.entityId);
          }
        case EventTypes.badgeUnequipped:
          equippedBadgeIds.remove(event.entityId);
        default:
          break;
      }
    }

    final progression = ProgressionEngine.calculateProgression(
      rules: rules,
      xpByAttribute: xpByAttribute,
      archetype: archetype,
    );

    final unlockedByPoints = badges.unlockedFor(spherePoints);
    final unlockedIds = {
      ...unlockedByPoints.map((b) => b.id),
      ...explicitUnlockedBadgeIds,
    };
    final unlockedBadges = badges.badges
        .where((b) => unlockedIds.contains(b.id))
        .toList(growable: false);

    return ReplayedPlayerState(
      archetype: archetype,
      profile: profile,
      xpByAttribute: xpByAttribute,
      badgeSpherePoints: spherePoints,
      progression: progression,
      unlockedBadges: unlockedBadges,
      equippedBadgeIds: equippedBadgeIds,
      totalQuestsValidated: validatedCount,
      activeDaysCount: activeDates.length,
      replayedEventCount: events.length,
    );
  }

  _QuestReplayMeta? _resolveQuestMeta({
    required String entityId,
    required Map<String, ActiveQuestRow> trackedQuests,
    required Map<String, CustomQuestRow> customQuests,
  }) {
    final native = _nativeQuestsById[entityId];
    if (native != null) {
      return _QuestReplayMeta(
        attribute: native.attribute,
        difficulty: native.difficulty,
        serFocus: native.serFocus,
      );
    }

    final tracked = trackedQuests[entityId];
    if (tracked != null) {
      return _QuestReplayMeta(
        attribute: AttributeId.fromCode(tracked.attribute),
        difficulty: XpDifficulty.fromCode(tracked.difficulty),
        serFocus: tracked.serFocus == null
            ? null
            : SerQuestFocus.fromCode(tracked.serFocus!),
      );
    }

    final custom = customQuests[entityId];
    if (custom != null) {
      final attr = AttributeId.fromCode(custom.attribute);
      return _QuestReplayMeta(
        attribute: attr,
        difficulty: XpDifficulty.fromCode(custom.difficulty),
        serFocus: attr == AttributeId.ser ? SerQuestFocus.innerBalance : null,
      );
    }
    return null;
  }

  static double _round2(double value) => (value * 100).round() / 100;
}

final class _QuestReplayMeta {
  const _QuestReplayMeta({
    required this.attribute,
    required this.difficulty,
    this.serFocus,
  });

  final AttributeId attribute;
  final XpDifficulty difficulty;
  final SerQuestFocus? serFocus;
}
