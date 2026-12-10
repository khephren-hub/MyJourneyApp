import 'package:material_ui/material_ui.dart';

import '../../../../data/database/app_database.dart';
import '../../../../data/database/tables.dart';
import '../../../../data/repositories/player_state_repository.dart';
import '../../../game_rules/domain/engine/progression_engine.dart';
import '../../../game_rules/domain/engine/suggestion_engine.dart';
import '../../../game_rules/domain/models/archetype.dart';
import '../../../game_rules/domain/models/badge.dart';
import '../../../game_rules/domain/models/game_rules.dart';

/// View model for an active daily quest row on the Home screen.
final class HomeDailyQuestItem {
  const HomeDailyQuestItem({
    required this.questId,
    required this.title,
    required this.attribute,
    required this.difficulty,
    required this.baseXp,
    required this.isValidatedToday,
    this.serFocus,
  });

  final String questId;
  final String title;
  final AttributeId attribute;
  final XpDifficulty difficulty;
  final int baseXp;
  final bool isValidatedToday;
  final SerQuestFocus? serFocus;
}

/// Progress snapshot towards the closest locked badge across all 50 badges.
final class NextBadgeProgress {
  const NextBadgeProgress({required this.badge, required this.currentPoints});

  final BadgeDefinition badge;
  final double currentPoints;

  double get ratio => (currentPoints / badge.requiredPoints).clamp(0.0, 1.0);
  double get remainingPoints =>
      (badge.requiredPoints - currentPoints).clamp(0.0, double.infinity);
}

/// Transient XP gain feedback rendered as a Victory Green micro-animation.
final class XpGainFeedback {
  const XpGainFeedback({
    required this.questId,
    required this.xpAwarded,
    required this.sequence,
  });

  final String questId;
  final int xpAwarded;
  final int sequence;
}

/// ViewModel for the Home screen.
///
/// Replays `events` via [PlayerStateRepository], computes daily/monthly build
/// suggestions via [SuggestionEngine], validates active daily quests in 1 tap,
/// and tracks progress towards the closest locked badge.
class HomeController extends ChangeNotifier {
  HomeController({
    required this.database,
    required this.playerStateRepository,
    required this.rules,
    required this.archetypes,
    required this.badges,
    DateTime Function()? clock,
    this.onDailyQuestChanged,
  }) : _clock = clock ?? DateTime.now,
       _nativeQuestsById = {for (final q in archetypes.allQuests) q.id: q};

  final AppDatabase database;
  final PlayerStateRepository playerStateRepository;
  final GameRules rules;
  final ArchetypeCatalog archetypes;
  final BadgeCatalog badges;
  final DateTime Function() _clock;
  final Future<void> Function()? onDailyQuestChanged;
  final Map<String, NativeQuestTemplate> _nativeQuestsById;

  bool _isLoading = true;
  bool get isLoading => _isLoading;

  ReplayedPlayerState? _playerState;
  ReplayedPlayerState? get playerState => _playerState;

  int _xpEarnedToday = 0;
  int get xpEarnedToday => _xpEarnedToday;

  int get dailyXpCap => rules.antiAbuse.dailyXpCap;
  bool get isDailyCapReached => _xpEarnedToday >= dailyXpCap;

  int get totalCumulativeXp =>
      _playerState?.xpByAttribute.values.fold<int>(0, (a, b) => a + b) ?? 0;

  QuestSuggestions? _suggestions;
  QuestSuggestions? get suggestions => _suggestions;

  List<HomeDailyQuestItem> _activeDailyQuests = const [];
  List<HomeDailyQuestItem> get activeDailyQuests => _activeDailyQuests;

  NextBadgeProgress? _nextBadge;
  NextBadgeProgress? get nextBadge => _nextBadge;

  XpGainFeedback? _lastXpGain;
  XpGainFeedback? get lastXpGain => _lastXpGain;
  int _feedbackSequence = 0;

  /// Loads or refreshes all Home screen data from local SQLite.
  Future<void> load() async {
    final now = _clock().toUtc();
    final today = _formatLogicalDate(now);
    final sevenDaysAgo = _formatLogicalDate(
      now.subtract(const Duration(days: 7)),
    );

    final state = await playerStateRepository.replayPlayerState();
    if (state == null) {
      _playerState = null;
      _isLoading = false;
      notifyListeners();
      return;
    }

    final events = await database.getAllEvents();
    final activeRows = await database.getActiveQuests();
    final customRows = {
      for (final c in await database.getCustomQuests()) c.customId: c,
    };

    var todayXp = 0;
    final validatedTodayIds = <String>{};
    final recentQuestIds = <String>{};

    for (final e in events) {
      if (e.logicalDate == today) {
        todayXp += e.xpCredited;
        if (e.type == EventTypes.questValidated) {
          validatedTodayIds.add(e.entityId);
        }
      }
      if (e.type == EventTypes.questValidated &&
          e.logicalDate.compareTo(sevenDaysAgo) >= 0) {
        recentQuestIds.add(e.entityId);
      }
    }

    final dailyItems = <HomeDailyQuestItem>[];
    for (final row in activeRows) {
      if (row.cadence != QuestCadence.daily.code) continue;
      final native = _nativeQuestsById[row.questId];
      final custom = customRows[row.questId];
      final title = native?.title ?? custom?.title ?? row.questId;
      final diff = XpDifficulty.fromCode(row.difficulty);
      dailyItems.add(
        HomeDailyQuestItem(
          questId: row.questId,
          title: title,
          attribute: AttributeId.fromCode(row.attribute),
          difficulty: diff,
          baseXp: rules.xpFor(diff),
          isValidatedToday: validatedTodayIds.contains(row.questId),
          serFocus: row.serFocus == null
              ? native?.serFocus
              : SerQuestFocus.fromCode(row.serFocus!),
        ),
      );
    }

    final attributeLevels = {
      for (final attr in AttributeId.values)
        attr: state.progression.of(attr).level,
    };
    final activeQuestIds = activeRows.map((r) => r.questId).toSet();

    final suggestions = SuggestionEngine.suggest(
      catalog: archetypes,
      playerArchetype: state.archetype.id,
      attributeLevels: attributeLevels,
      activeQuestIds: activeQuestIds,
      recentlyCompletedQuestIds: recentQuestIds,
    );

    _playerState = state;
    _xpEarnedToday = todayXp;
    _activeDailyQuests = List.unmodifiable(dailyItems);
    _suggestions = suggestions;
    _nextBadge = _findClosestLockedBadge(state);
    _isLoading = false;
    notifyListeners();
  }

  /// Accepts a suggested daily or monthly quest in 1 click.
  Future<void> acceptSuggestion(ScoredQuest scored) async {
    final now = _clock().toUtc();
    final today = _formatLogicalDate(now);
    final quest = scored.quest;

    await database.upsertActiveQuest(
      questId: quest.id,
      source: QuestSource.native,
      attribute: quest.attribute,
      cadence: quest.cadence,
      difficulty: quest.difficulty,
      serFocus: quest.serFocus,
      activatedAt: now,
    );

    final existingSuggestions = await database.getSuggestionsForDate(today);
    final matching = existingSuggestions
        .where((s) => s.cadence == quest.cadence.code)
        .toList();
    if (matching.isEmpty) {
      final id = await database.recordSuggestion(
        logicalDate: today,
        cadence: quest.cadence,
        questId: quest.id,
        score: scored.score,
        createdAt: now,
      );
      await database.respondToSuggestion(
        suggestionId: id,
        status: SuggestionStatus.accepted,
        respondedAt: now,
      );
    } else {
      await database.respondToSuggestion(
        suggestionId: matching.first.suggestionId,
        status: SuggestionStatus.accepted,
        respondedAt: now,
      );
    }

    await _appendIfNew(
      type: EventTypes.questActivated,
      entityId: quest.id,
      xpCredited: 0,
      logicalDate: today,
      createdAt: now,
      idemKey: 'quest_activated:${quest.id}:$today',
    );
    await _appendIfNew(
      type: EventTypes.suggestionAccepted,
      entityId: quest.id,
      xpCredited: 0,
      logicalDate: today,
      createdAt: now,
      idemKey: 'suggestion_accepted:${quest.id}:$today',
    );

    await load();
    if (quest.cadence == QuestCadence.daily) {
      await onDailyQuestChanged?.call();
    }
  }

  /// Validates an active daily quest immediately (1 tap) and emits XP feedback.
  Future<int?> validateDailyQuest(HomeDailyQuestItem item) async {
    final state = _playerState;
    if (state == null || item.isValidatedToday) return null;

    final now = _clock().toUtc();
    final today = _formatLogicalDate(now);
    final sevenDaysAgo = _formatLogicalDate(
      now.subtract(const Duration(days: 7)),
    );

    final events = await database.getAllEvents();
    final recentCount = events
        .where(
          (e) =>
              e.type == EventTypes.questValidated &&
              e.entityId == item.questId &&
              e.logicalDate.compareTo(sevenDaysAgo) >= 0,
        )
        .length;

    final equippedBadges = [
      for (final id in state.equippedBadgeIds) badges.byId(id),
    ];

    final xpCalc = ProgressionEngine.calculateQuestXp(
      rules: rules,
      difficulty: item.difficulty,
      cadence: QuestCadence.daily,
      attribute: item.attribute,
      xpEarnedOnTargetDay: _xpEarnedToday,
      dailyCompletionsLast7Days: recentCount + 1,
      equippedBadges: equippedBadges,
      serFocus: item.serFocus,
    );

    await _appendIfNew(
      type: EventTypes.questValidated,
      entityId: item.questId,
      xpCredited: xpCalc.awardedXp,
      logicalDate: today,
      createdAt: now,
      idemKey: 'val:${item.questId}:$today',
    );

    _feedbackSequence++;
    _lastXpGain = XpGainFeedback(
      questId: item.questId,
      xpAwarded: xpCalc.awardedXp,
      sequence: _feedbackSequence,
    );

    await load();
    await onDailyQuestChanged?.call();
    return xpCalc.awardedXp;
  }

  Future<void> _appendIfNew({
    required String type,
    required String entityId,
    required int xpCredited,
    required String logicalDate,
    required DateTime createdAt,
    required String idemKey,
  }) async {
    final all = await database.getAllEvents();
    if (all.any((e) => e.idemKey == idemKey)) return;
    await database.appendEvent(
      type: type,
      entityId: entityId,
      xpCredited: xpCredited,
      logicalDate: logicalDate,
      createdAt: createdAt,
      idemKey: idemKey,
    );
  }

  NextBadgeProgress? _findClosestLockedBadge(ReplayedPlayerState state) {
    final unlockedIds = state.unlockedBadges.map((b) => b.id).toSet();
    NextBadgeProgress? best;

    for (final badge in badges.badges) {
      if (unlockedIds.contains(badge.id)) continue;
      final points = state.badgeSpherePoints[badge.sphere] ?? 0.0;
      final candidate = NextBadgeProgress(badge: badge, currentPoints: points);
      if (best == null) {
        best = candidate;
      } else if (candidate.ratio > best.ratio + 1e-9) {
        best = candidate;
      } else if ((candidate.ratio - best.ratio).abs() <= 1e-9 &&
          candidate.remainingPoints < best.remainingPoints) {
        best = candidate;
      }
    }
    return best;
  }

  static String _formatLogicalDate(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
}
