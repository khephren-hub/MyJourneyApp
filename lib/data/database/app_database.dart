import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../../features/game_rules/domain/models/archetype.dart';
import '../../features/game_rules/domain/models/attribute.dart';
import '../../features/game_rules/domain/models/xp_tier.dart';
import 'tables.dart';

part 'app_database.g.dart';

/// Immutable 2D avatar layer configuration stored in `player_profile`.
final class AvatarLayersConfig {
  const AvatarLayersConfig({
    required this.baseLayer,
    required this.hairLayer,
    required this.outfitLayer,
    this.accessoryLayer = 'none',
    this.auraLayer = 'none',
    this.backgroundLayer = 'midnight_navy',
  });

  final String baseLayer;
  final String hairLayer;
  final String outfitLayer;
  final String accessoryLayer;
  final String auraLayer;
  final String backgroundLayer;
}

/// 100 % local SQLite database powered by Drift (zero network access).
@DriftDatabase(
  tables: [
    PlayerProfiles,
    Events,
    CustomQuests,
    ActiveQuests,
    DailySuggestions,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? _openLocalConnection());

  @override
  int get schemaVersion => 1;

  static final RegExp _strictIdPattern = RegExp(r'^[a-zA-Z0-9._:-]+$');
  static final RegExp _logicalDatePattern = RegExp(r'^\d{4}-\d{2}-\d{2}$');

  static QueryExecutor _openLocalConnection() => driftDatabase(
    name: 'myjourney_db',
    web: DriftWebOptions(
      sqlite3Wasm: Uri.parse('sqlite3.wasm'),
      driftWorker: Uri.parse('drift_worker.js'),
    ),
  );

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await _installImmutabilityTriggers();
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  Future<void> _installImmutabilityTriggers() async {
    // Rule #3: archetype_id is immutable after avatar creation.
    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS prevent_archetype_update
      BEFORE UPDATE ON player_profile
      WHEN NEW.archetype_id != OLD.archetype_id
      BEGIN
        SELECT RAISE(ABORT, 'archetype_id is immutable after avatar creation');
      END;
    ''');

    // Rule #4: events journal is strictly append-only (no UPDATE, no DELETE).
    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS prevent_events_update
      BEFORE UPDATE ON events
      BEGIN
        SELECT RAISE(ABORT, 'events table is append-only: updates are forbidden');
      END;
    ''');

    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS prevent_events_delete
      BEFORE DELETE ON events
      BEGIN
        SELECT RAISE(ABORT, 'events table is append-only: deletes are forbidden');
      END;
    ''');
  }

  // ---------------------------------------------------------------------------
  // player_profile (NO updateArchetype method by design)
  // ---------------------------------------------------------------------------

  /// Creates the local player profile once with its permanent [archetype].
  Future<void> createPlayerProfile({
    required ArchetypeId archetype,
    required AvatarLayersConfig avatarLayers,
    required DateTime now,
  }) async {
    await into(playerProfiles).insert(
      PlayerProfilesCompanion.insert(
        archetypeId: archetype.code,
        avatarBaseLayer: avatarLayers.baseLayer,
        avatarHairLayer: avatarLayers.hairLayer,
        avatarOutfitLayer: avatarLayers.outfitLayer,
        avatarAccessoryLayer: Value(avatarLayers.accessoryLayer),
        avatarAuraLayer: Value(avatarLayers.auraLayer),
        avatarBackgroundLayer: Value(avatarLayers.backgroundLayer),
        createdAt: now,
        updatedAt: now,
      ),
    );
  }

  Future<PlayerProfileRow?> getPlayerProfile() =>
      (select(playerProfiles)..where((t) => t.id.equals(1))).getSingleOrNull();

  Stream<PlayerProfileRow?> watchPlayerProfile() => (select(
    playerProfiles,
  )..where((t) => t.id.equals(1))).watchSingleOrNull();

  /// Updates ONLY the 2D avatar layers configuration (never touches archetype).
  Future<int> updateAvatarLayers({
    required AvatarLayersConfig avatarLayers,
    required DateTime now,
  }) => (update(playerProfiles)..where((t) => t.id.equals(1))).write(
    PlayerProfilesCompanion(
      avatarBaseLayer: Value(avatarLayers.baseLayer),
      avatarHairLayer: Value(avatarLayers.hairLayer),
      avatarOutfitLayer: Value(avatarLayers.outfitLayer),
      avatarAccessoryLayer: Value(avatarLayers.accessoryLayer),
      avatarAuraLayer: Value(avatarLayers.auraLayer),
      avatarBackgroundLayer: Value(avatarLayers.backgroundLayer),
      updatedAt: Value(now),
    ),
  );

  // ---------------------------------------------------------------------------
  // events (append-only, IDs & metrics only — NO update or delete methods)
  // ---------------------------------------------------------------------------

  /// Appends an immutable event to the `events` log.
  ///
  /// Rejects free text in [entityId] (must match `^[a-zA-Z0-9._:-]+$`),
  /// negative [xpCredited], malformed [logicalDate], or duplicate [idemKey].
  Future<int> appendEvent({
    required String type,
    required String entityId,
    required int xpCredited,
    required String logicalDate,
    required DateTime createdAt,
    required String idemKey,
  }) {
    if (!EventTypes.all.contains(type)) {
      throw ArgumentError.value(type, 'type', 'Unknown event type.');
    }
    if (!_strictIdPattern.hasMatch(entityId)) {
      throw ArgumentError.value(
        entityId,
        'entityId',
        'Must be a strict identifier (no free text or spaces).',
      );
    }
    if (xpCredited < 0) {
      throw ArgumentError.value(xpCredited, 'xpCredited', 'Must be >= 0.');
    }
    if (!_logicalDatePattern.hasMatch(logicalDate)) {
      throw ArgumentError.value(
        logicalDate,
        'logicalDate',
        'Expected YYYY-MM-DD.',
      );
    }
    return into(events).insert(
      EventsCompanion.insert(
        type: type,
        entityId: entityId,
        xpCredited: Value(xpCredited),
        logicalDate: logicalDate,
        createdAt: createdAt,
        idemKey: idemKey,
      ),
    );
  }

  Future<List<EventRow>> getAllEvents() =>
      (select(events)..orderBy([(t) => OrderingTerm.asc(t.eventId)])).get();

  Future<List<EventRow>> getEventsForLogicalDate(String logicalDate) =>
      (select(events)
            ..where((t) => t.logicalDate.equals(logicalDate))
            ..orderBy([(t) => OrderingTerm.asc(t.eventId)]))
          .get();

  Future<int> getTotalXpForLogicalDate(String logicalDate) async {
    final rows = await getEventsForLogicalDate(logicalDate);
    return rows.fold<int>(0, (sum, row) => sum + row.xpCredited);
  }

  // ---------------------------------------------------------------------------
  // custom_quests (separate from events; editable & deletable by user)
  // ---------------------------------------------------------------------------

  /// Creates a custom quest after enforcing title length (3–60 chars),
  /// difficulty (`easy` / `medium` only) and frequency (`daily` / `weekly` only).
  Future<void> createCustomQuest({
    required String customId,
    required String title,
    required AttributeId attribute,
    required XpDifficulty difficulty,
    required QuestCadence frequency,
    required DateTime createdAt,
    bool isActive = true,
  }) {
    final trimmed = title.trim();
    if (trimmed.length < 3 || trimmed.length > 60) {
      throw ArgumentError.value(
        title,
        'title',
        'Custom quest title must be 3 to 60 characters.',
      );
    }
    if (difficulty != XpDifficulty.easy && difficulty != XpDifficulty.medium) {
      throw ArgumentError.value(
        difficulty,
        'difficulty',
        'Custom quest difficulty must be easy or medium.',
      );
    }
    if (frequency != QuestCadence.daily && frequency != QuestCadence.weekly) {
      throw ArgumentError.value(
        frequency,
        'frequency',
        'Custom quest frequency must be daily or weekly.',
      );
    }
    return into(customQuests).insert(
      CustomQuestsCompanion.insert(
        customId: customId,
        title: trimmed,
        attribute: attribute.code,
        difficulty: difficulty.code,
        frequency: frequency.code,
        isActive: Value(isActive),
        createdAt: createdAt,
      ),
    );
  }

  Future<List<CustomQuestRow>> getCustomQuests({bool activeOnly = false}) {
    final query = select(customQuests);
    if (activeOnly) {
      query.where((t) => t.isActive.equals(true));
    }
    return query.get();
  }

  Future<int> setCustomQuestActive(String customId, {required bool isActive}) =>
      (update(customQuests)..where((t) => t.customId.equals(customId))).write(
        CustomQuestsCompanion(isActive: Value(isActive)),
      );

  Future<int> deleteCustomQuest(String customId) =>
      (delete(customQuests)..where((t) => t.customId.equals(customId))).go();

  // ---------------------------------------------------------------------------
  // active_quests
  // ---------------------------------------------------------------------------

  Future<void> upsertActiveQuest({
    required String questId,
    required String source,
    required AttributeId attribute,
    required QuestCadence cadence,
    required XpDifficulty difficulty,
    required DateTime activatedAt,
    SerQuestFocus? serFocus,
    bool isActive = true,
  }) => into(activeQuests).insertOnConflictUpdate(
    ActiveQuestsCompanion.insert(
      questId: questId,
      source: source,
      attribute: attribute.code,
      cadence: cadence.code,
      difficulty: difficulty.code,
      serFocus: Value(serFocus?.code),
      activatedAt: activatedAt,
      isActive: Value(isActive),
    ),
  );

  Future<List<ActiveQuestRow>> getActiveQuests() =>
      (select(activeQuests)..where((t) => t.isActive.equals(true))).get();

  Future<List<ActiveQuestRow>> getAllTrackedQuests() =>
      select(activeQuests).get();

  Future<int> deactivateQuest(String questId) =>
      (update(activeQuests)..where((t) => t.questId.equals(questId))).write(
        const ActiveQuestsCompanion(isActive: Value(false)),
      );

  // ---------------------------------------------------------------------------
  // daily_suggestions
  // ---------------------------------------------------------------------------

  Future<int> recordSuggestion({
    required String logicalDate,
    required QuestCadence cadence,
    required String questId,
    required double score,
    required DateTime createdAt,
  }) {
    if (cadence != QuestCadence.daily && cadence != QuestCadence.monthly) {
      throw ArgumentError.value(
        cadence,
        'cadence',
        'Suggestions only support daily or monthly cadence.',
      );
    }
    return into(dailySuggestions).insert(
      DailySuggestionsCompanion.insert(
        logicalDate: logicalDate,
        cadence: cadence.code,
        questId: questId,
        score: score,
        createdAt: createdAt,
      ),
    );
  }

  Future<List<DailySuggestionRow>> getSuggestionsForDate(String logicalDate) =>
      (select(
        dailySuggestions,
      )..where((t) => t.logicalDate.equals(logicalDate))).get();

  Future<List<DailySuggestionRow>> getAllSuggestions() => (select(
    dailySuggestions,
  )..orderBy([(t) => OrderingTerm.asc(t.suggestionId)])).get();

  Future<int> respondToSuggestion({
    required int suggestionId,
    required String status,
    required DateTime respondedAt,
  }) {
    if (status != SuggestionStatus.accepted &&
        status != SuggestionStatus.dismissed) {
      throw ArgumentError.value(
        status,
        'status',
        'Response status must be accepted or dismissed.',
      );
    }
    return (update(
      dailySuggestions,
    )..where((t) => t.suggestionId.equals(suggestionId))).write(
      DailySuggestionsCompanion(
        status: Value(status),
        respondedAt: Value(respondedAt),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // GDPR full wipe (atomic transaction; restores append-only triggers after)
  // ---------------------------------------------------------------------------

  /// Empties every local table (including `events` and free-text titles in
  /// `custom_quests`) inside a single transaction, then restores all
  /// immutability triggers so a fresh onboarding starts protected.
  Future<void> wipeAllTables() => transaction(() async {
    await customStatement('DROP TRIGGER IF EXISTS prevent_events_delete');
    await delete(dailySuggestions).go();
    await delete(activeQuests).go();
    await delete(customQuests).go();
    await delete(events).go();
    await delete(playerProfiles).go();
    await _installImmutabilityTriggers();
  });
}
