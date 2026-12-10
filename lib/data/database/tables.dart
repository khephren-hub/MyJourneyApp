// Drift's `.check(col.isIn(...))` inside column getters is parsed at build
// time by drift_dev and is not executed recursively at runtime.
// ignore_for_file: recursive_getters

import 'package:drift/drift.dart';

/// Allowed event types in the append-only `events` log (stable ID codes only).
abstract final class EventTypes {
  static const String avatarCreated = 'avatar_created';
  static const String questValidated = 'quest_validated';
  static const String questActivated = 'quest_activated';
  static const String questDeactivated = 'quest_deactivated';
  static const String badgeUnlocked = 'badge_unlocked';
  static const String badgeEquipped = 'badge_equipped';
  static const String badgeUnequipped = 'badge_unequipped';
  static const String suggestionProposed = 'suggestion_proposed';
  static const String suggestionAccepted = 'suggestion_accepted';
  static const String suggestionDismissed = 'suggestion_dismissed';

  static const List<String> all = [
    avatarCreated,
    questValidated,
    questActivated,
    questDeactivated,
    badgeUnlocked,
    badgeEquipped,
    badgeUnequipped,
    suggestionProposed,
    suggestionAccepted,
    suggestionDismissed,
  ];
}

/// Allowed statuses for `daily_suggestions`.
abstract final class SuggestionStatus {
  static const String proposed = 'proposed';
  static const String accepted = 'accepted';
  static const String dismissed = 'dismissed';

  static const List<String> all = [proposed, accepted, dismissed];
}

/// Allowed quest sources for `active_quests`.
abstract final class QuestSource {
  static const String native = 'native';
  static const String custom = 'custom';

  static const List<String> all = [native, custom];
}

/// Single-row local player profile.
///
/// `archetype_id` is non-null and immutable after creation (enforced both by
/// the absence of any `updateArchetype` method and by a SQLite BEFORE UPDATE
/// trigger). Only the 2D avatar layer configuration may be updated.
@DataClassName('PlayerProfileRow')
class PlayerProfiles extends Table {
  @override
  String get tableName => 'player_profile';

  /// Singleton primary key constrained to `1`.
  IntColumn get id =>
      integer().withDefault(const Constant(1)).check(id.equals(1))();

  /// Fixed archetype ID (`athlete`, `student`, `entrepreneur`, `federator`, `sage`).
  TextColumn get archetypeId => text()
      .named('archetype_id')
      .check(
        archetypeId.isIn(const [
          'athlete',
          'student',
          'entrepreneur',
          'federator',
          'sage',
        ]),
      )();

  /// 2D avatar layer configuration (asset/layer IDs, never free user text).
  TextColumn get avatarBaseLayer => text().named('avatar_base_layer')();
  TextColumn get avatarHairLayer => text().named('avatar_hair_layer')();
  TextColumn get avatarOutfitLayer => text().named('avatar_outfit_layer')();
  TextColumn get avatarAccessoryLayer => text()
      .named('avatar_accessory_layer')
      .withDefault(const Constant('none'))();
  TextColumn get avatarAuraLayer =>
      text().named('avatar_aura_layer').withDefault(const Constant('none'))();
  TextColumn get avatarBackgroundLayer => text()
      .named('avatar_background_layer')
      .withDefault(const Constant('midnight_navy'))();

  DateTimeColumn get createdAt => dateTime().named('created_at')();
  DateTimeColumn get updatedAt => dateTime().named('updated_at')();

  @override
  Set<Column> get primaryKey => {id};
}

/// Immutable, append-only `events` journal.
///
/// Stores ONLY IDs and numeric/date metrics — NO free-text column is allowed.
/// SQLite BEFORE UPDATE and BEFORE DELETE triggers enforce append-only at the
/// database level.
@DataClassName('EventRow')
class Events extends Table {
  @override
  String get tableName => 'events';

  IntColumn get eventId => integer().named('event_id').autoIncrement()();

  TextColumn get type => text().check(type.isIn(EventTypes.all))();

  /// Stable entity identifier (quest ID, badge ID, archetype ID, custom_id).
  /// Never user-entered free text.
  TextColumn get entityId =>
      text().named('entity_id').withLength(min: 1, max: 120)();

  /// Non-negative XP credited by this event (zero-punishment invariant).
  IntColumn get xpCredited => integer()
      .named('xp_credited')
      .withDefault(const Constant(0))
      .check(xpCredited.isBiggerOrEqualValue(0))();

  /// Logical calendar date (`YYYY-MM-DD`) to which the event is attributed
  /// (supports J-1 catch-up credited to the previous day).
  TextColumn get logicalDate =>
      text().named('logical_date').withLength(min: 10, max: 10)();

  DateTimeColumn get createdAt => dateTime().named('created_at')();

  /// Unique idempotency key preventing duplicate event writes.
  TextColumn get idemKey =>
      text().named('idem_key').unique().withLength(min: 1, max: 128)();
}

/// User-created custom quests stored separately from `events`.
///
/// - `title`: 3 to 60 trimmed characters.
/// - `difficulty`: ONLY `easy` (Facile) or `medium` (Moyenne).
/// - `frequency`: ONLY `daily` (Quotidienne) or `weekly` (Hebdomadaire).
@DataClassName('CustomQuestRow')
class CustomQuests extends Table {
  @override
  String get tableName => 'custom_quests';

  TextColumn get customId =>
      text().named('custom_id').withLength(min: 1, max: 64)();

  TextColumn get title => text().customConstraint(
    'NOT NULL CHECK (length(trim(title)) BETWEEN 3 AND 60)',
  )();

  TextColumn get attribute => text().check(
    attribute.isIn(const ['VIG', 'NUT', 'REC', 'SAV', 'STR', 'SER']),
  )();

  TextColumn get difficulty =>
      text().check(difficulty.isIn(const ['easy', 'medium']))();

  TextColumn get frequency =>
      text().check(frequency.isIn(const ['daily', 'weekly']))();

  BoolColumn get isActive =>
      boolean().named('is_active').withDefault(const Constant(true))();

  DateTimeColumn get createdAt => dateTime().named('created_at')();

  @override
  Set<Column> get primaryKey => {customId};
}

/// Currently tracked active quests (both native catalog and custom quests).
@DataClassName('ActiveQuestRow')
class ActiveQuests extends Table {
  @override
  String get tableName => 'active_quests';

  TextColumn get questId =>
      text().named('quest_id').withLength(min: 1, max: 120)();

  TextColumn get source => text().check(source.isIn(QuestSource.all))();

  TextColumn get attribute => text().check(
    attribute.isIn(const ['VIG', 'NUT', 'REC', 'SAV', 'STR', 'SER']),
  )();

  TextColumn get cadence =>
      text().check(cadence.isIn(const ['daily', 'weekly', 'monthly']))();

  TextColumn get difficulty => text().check(
    difficulty.isIn(const [
      'easy',
      'medium',
      'hard',
      'epic',
      'monthly_challenge',
    ]),
  )();

  TextColumn get serFocus => text()
      .named('ser_focus')
      .nullable()
      .check(
        serFocus.isNull() |
            serFocus.isIn(const ['relational', 'inner_balance']),
      )();

  DateTimeColumn get activatedAt => dateTime().named('activated_at')();

  BoolColumn get isActive =>
      boolean().named('is_active').withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {questId};
}

/// Proposed and accepted/dismissed daily & monthly quest suggestions.
@DataClassName('DailySuggestionRow')
class DailySuggestions extends Table {
  @override
  String get tableName => 'daily_suggestions';

  IntColumn get suggestionId =>
      integer().named('suggestion_id').autoIncrement()();

  TextColumn get logicalDate =>
      text().named('logical_date').withLength(min: 10, max: 10)();

  TextColumn get cadence =>
      text().check(cadence.isIn(const ['daily', 'monthly']))();

  TextColumn get questId =>
      text().named('quest_id').withLength(min: 1, max: 120)();

  RealColumn get score => real()();

  TextColumn get status => text()
      .withDefault(const Constant(SuggestionStatus.proposed))
      .check(status.isIn(SuggestionStatus.all))();

  DateTimeColumn get createdAt => dateTime().named('created_at')();

  DateTimeColumn get respondedAt =>
      dateTime().named('responded_at').nullable()();

  @override
  List<Set<Column>> get uniqueKeys => [
    {logicalDate, cadence},
  ];
}
