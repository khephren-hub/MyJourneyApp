import 'package:material_ui/material_ui.dart';

import '../../../../data/database/app_database.dart';
import '../../../../data/database/tables.dart';
import '../../../game_rules/domain/models/archetype.dart';
import '../../../game_rules/domain/models/game_rules.dart';

/// ViewModel for the Quests screen (active quests by cadence, 90-quest
/// filterable catalog, and custom quest creation).
class QuestsController extends ChangeNotifier {
  QuestsController({
    required this.database,
    required this.rules,
    required this.archetypes,
    DateTime Function()? clock,
    this.onDataChanged,
  }) : _clock = clock ?? DateTime.now;

  final AppDatabase database;
  final GameRules rules;
  final ArchetypeCatalog archetypes;
  final DateTime Function() _clock;
  final VoidCallback? onDataChanged;

  List<ActiveQuestRow> _activeQuests = const [];
  List<ActiveQuestRow> get activeQuests => _activeQuests;

  List<CustomQuestRow> _customQuests = const [];
  List<CustomQuestRow> get customQuests => _customQuests;

  AttributeId? _attributeFilter;
  AttributeId? get attributeFilter => _attributeFilter;

  ArchetypeId? _archetypeFilter;
  ArchetypeId? get archetypeFilter => _archetypeFilter;

  int get maxActiveQuests => rules.antiAbuse.maxActiveQuests;
  int get maxActiveCustomQuests => rules.antiAbuse.maxActiveCustomQuests;

  int get activeQuestCount => _activeQuests.length;
  int get activeCustomQuestCount =>
      _customQuests.where((c) => c.isActive).length;

  bool get canActivateMoreQuests => activeQuestCount < maxActiveQuests;
  bool get canCreateCustomQuest =>
      activeCustomQuestCount < maxActiveCustomQuests && canActivateMoreQuests;

  Set<String> get activeQuestIds => _activeQuests.map((q) => q.questId).toSet();

  Map<String, String> get _customTitlesById => {
    for (final c in _customQuests) c.customId: c.title,
  };

  Map<String, NativeQuestTemplate> get _nativeById => {
    for (final q in archetypes.allQuests) q.id: q,
  };

  String titleFor(ActiveQuestRow row) =>
      _nativeById[row.questId]?.title ??
      _customTitlesById[row.questId] ??
      row.questId;

  List<ActiveQuestRow> activeForCadence(QuestCadence cadence) => _activeQuests
      .where((q) => q.cadence == cadence.code)
      .toList(growable: false);

  /// Filtered view of the 90-quest native catalog.
  List<(Archetype archetype, NativeQuestTemplate quest)> get filteredCatalog {
    final result = <(Archetype, NativeQuestTemplate)>[];
    for (final archetype in archetypes.archetypes) {
      if (_archetypeFilter != null && archetype.id != _archetypeFilter) {
        continue;
      }
      for (final quest in archetype.quests) {
        if (_attributeFilter != null && quest.attribute != _attributeFilter) {
          continue;
        }
        result.add((archetype, quest));
      }
    }
    return result;
  }

  Future<void> load() async {
    _activeQuests = List.unmodifiable(await database.getActiveQuests());
    _customQuests = List.unmodifiable(await database.getCustomQuests());
    notifyListeners();
  }

  void setAttributeFilter(AttributeId? attr) {
    _attributeFilter = attr;
    notifyListeners();
  }

  void setArchetypeFilter(ArchetypeId? arch) {
    _archetypeFilter = arch;
    notifyListeners();
  }

  Future<bool> toggleNativeQuest(NativeQuestTemplate quest) async {
    final now = _clock().toUtc();
    final today = _formatDate(now);
    final isCurrentlyActive = activeQuestIds.contains(quest.id);

    if (isCurrentlyActive) {
      await database.deactivateQuest(quest.id);
      await _appendEventSafe(
        type: EventTypes.questDeactivated,
        entityId: quest.id,
        logicalDate: today,
        createdAt: now,
        idemKey: 'quest_deactivated:${quest.id}:${now.microsecondsSinceEpoch}',
      );
      await load();
      onDataChanged?.call();
      return true;
    }

    if (!canActivateMoreQuests) return false;

    await database.upsertActiveQuest(
      questId: quest.id,
      source: QuestSource.native,
      attribute: quest.attribute,
      cadence: quest.cadence,
      difficulty: quest.difficulty,
      serFocus: quest.serFocus,
      activatedAt: now,
    );
    await _appendEventSafe(
      type: EventTypes.questActivated,
      entityId: quest.id,
      logicalDate: today,
      createdAt: now,
      idemKey: 'quest_activated:${quest.id}:${now.microsecondsSinceEpoch}',
    );
    await load();
    onDataChanged?.call();
    return true;
  }

  Future<void> deactivateQuest(ActiveQuestRow row) async {
    final now = _clock().toUtc();
    final today = _formatDate(now);
    await database.deactivateQuest(row.questId);
    if (row.source == QuestSource.custom) {
      await database.setCustomQuestActive(row.questId, isActive: false);
    }
    await _appendEventSafe(
      type: EventTypes.questDeactivated,
      entityId: row.questId,
      logicalDate: today,
      createdAt: now,
      idemKey: 'quest_deactivated:${row.questId}:${now.microsecondsSinceEpoch}',
    );
    await load();
    onDataChanged?.call();
  }

  /// Creates and activates a custom quest (strictly Easy/Medium, Daily/Weekly,
  /// max 6 active custom quests and max 12 active quests total).
  Future<String?> createCustomQuest({
    required String title,
    required AttributeId attribute,
    required XpDifficulty difficulty,
    required QuestCadence frequency,
  }) async {
    final trimmed = title.trim();
    if (trimmed.length < 3 || trimmed.length > 60) {
      return 'Le titre doit contenir entre 3 et 60 caractères.';
    }
    if (difficulty != XpDifficulty.easy && difficulty != XpDifficulty.medium) {
      return 'Les quêtes personnalisées sont limitées à Facile ou Moyenne.';
    }
    if (frequency != QuestCadence.daily && frequency != QuestCadence.weekly) {
      return 'La fréquence doit être Quotidienne ou Hebdomadaire.';
    }
    if (activeCustomQuestCount >= maxActiveCustomQuests) {
      return 'Maximum $maxActiveCustomQuests quêtes personnalisées actives atteint.';
    }
    if (!canActivateMoreQuests) {
      return 'Maximum $maxActiveQuests quêtes actives atteint.';
    }

    final now = _clock().toUtc();
    final today = _formatDate(now);
    final customId = 'custom_${now.microsecondsSinceEpoch}';

    await database.createCustomQuest(
      customId: customId,
      title: trimmed,
      attribute: attribute,
      difficulty: difficulty,
      frequency: frequency,
      createdAt: now,
    );
    await database.upsertActiveQuest(
      questId: customId,
      source: QuestSource.custom,
      attribute: attribute,
      cadence: frequency,
      difficulty: difficulty,
      serFocus: attribute == AttributeId.ser
          ? SerQuestFocus.innerBalance
          : null,
      activatedAt: now,
    );
    await _appendEventSafe(
      type: EventTypes.questActivated,
      entityId: customId,
      logicalDate: today,
      createdAt: now,
      idemKey: 'quest_activated:$customId:$today',
    );

    await load();
    onDataChanged?.call();
    return null;
  }

  Future<void> _appendEventSafe({
    required String type,
    required String entityId,
    required String logicalDate,
    required DateTime createdAt,
    required String idemKey,
  }) async {
    final all = await database.getAllEvents();
    if (all.any((e) => e.idemKey == idemKey)) return;
    await database.appendEvent(
      type: type,
      entityId: entityId,
      xpCredited: 0,
      logicalDate: logicalDate,
      createdAt: createdAt,
      idemKey: idemKey,
    );
  }

  static String _formatDate(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
}
