import 'package:material_ui/material_ui.dart';

import '../../../../data/database/app_database.dart';
import '../../../../data/database/tables.dart';
import '../../../../data/repositories/player_state_repository.dart';
import '../../../game_rules/domain/engine/progression_engine.dart';
import '../../../game_rules/domain/models/archetype.dart';
import '../../../game_rules/domain/models/game_rules.dart';

/// One point in the cumulative XP and OVR evolution series (per logical date).
final class DailyProgressPoint {
  const DailyProgressPoint({
    required this.logicalDate,
    required this.cumulativeXp,
    required this.ovr,
  });

  final String logicalDate;
  final int cumulativeXp;
  final int ovr;
}

/// One validation entry displayed in the filterable timeline.
final class ValidationTimelineEntry {
  const ValidationTimelineEntry({
    required this.eventId,
    required this.questId,
    required this.title,
    required this.attribute,
    required this.xpCredited,
    required this.logicalDate,
    required this.createdAt,
  });

  final int eventId;
  final String questId;
  final String title;
  final AttributeId attribute;
  final int xpCredited;
  final String logicalDate;
  final DateTime createdAt;
}

/// Neutral and constructive weekly summary (zero punishment, no streak-break
/// wording).
final class WeeklySummary {
  const WeeklySummary({
    required this.cumulativeActiveDays,
    required this.activeDaysThisWeek,
    required this.validationsThisWeek,
    required this.xpThisWeek,
    required this.completionRatePercent,
    required this.constructiveMessage,
  });

  /// Total non-consecutive active days accumulated since onboarding.
  final int cumulativeActiveDays;

  /// Active days within the rolling 7-day window (0–7).
  final int activeDaysThisWeek;

  /// Quest validations within the rolling 7-day window.
  final int validationsThisWeek;

  /// Total XP credited within the rolling 7-day window.
  final int xpThisWeek;

  /// Completion rate over the 7-day window (0–100 %).
  final int completionRatePercent;

  /// Always neutral, encouraging and free of guilt or broken-streak phrasing.
  final String constructiveMessage;
}

/// ViewModel for the Progress screen.
///
/// Replays `events` chronologically to build cumulative XP & OVR time series,
/// 6-attribute XP distribution, filterable validation timeline, and a neutral
/// constructive weekly summary.
class ProgressController extends ChangeNotifier {
  ProgressController({
    required this.database,
    required this.playerStateRepository,
    required this.rules,
    required this.archetypes,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now,
       _nativeById = {for (final q in archetypes.allQuests) q.id: q};

  final AppDatabase database;
  final PlayerStateRepository playerStateRepository;
  final GameRules rules;
  final ArchetypeCatalog archetypes;
  final DateTime Function() _clock;
  final Map<String, NativeQuestTemplate> _nativeById;

  List<DailyProgressPoint> _series = const [];
  List<DailyProgressPoint> get series => _series;

  Map<AttributeId, int> _xpByAttribute = Map.unmodifiable({
    for (final a in AttributeId.values) a: 0,
  });
  Map<AttributeId, int> get xpByAttribute => _xpByAttribute;

  int get totalXp => _xpByAttribute.values.fold<int>(0, (a, b) => a + b);

  List<ValidationTimelineEntry> _allValidations = const [];
  AttributeId? _attributeFilter;
  AttributeId? get attributeFilter => _attributeFilter;

  List<ValidationTimelineEntry> get filteredValidations =>
      _attributeFilter == null
      ? _allValidations
      : _allValidations
            .where((v) => v.attribute == _attributeFilter)
            .toList(growable: false);

  WeeklySummary _weeklySummary = const WeeklySummary(
    cumulativeActiveDays: 0,
    activeDaysThisWeek: 0,
    validationsThisWeek: 0,
    xpThisWeek: 0,
    completionRatePercent: 0,
    constructiveMessage: 'Chaque action compte à ton rythme. Avance selon tes priorités du moment.',
  );
  WeeklySummary get weeklySummary => _weeklySummary;

  void setAttributeFilter(AttributeId? attr) {
    _attributeFilter = attr;
    notifyListeners();
  }

  Future<void> load() async {
    final profile = await database.getPlayerProfile();
    if (profile == null) {
      notifyListeners();
      return;
    }

    final archetype = archetypes.byId(
      ArchetypeId.fromCode(profile.archetypeId),
    );
    final events = await database.getAllEvents();
    final tracked = {
      for (final q in await database.getAllTrackedQuests()) q.questId: q,
    };
    final custom = {
      for (final c in await database.getCustomQuests()) c.customId: c,
    };

    final runningXp = <AttributeId, int>{
      for (final a in AttributeId.values) a: 0,
    };
    final activeDatesAllTime = <String>{};
    final activeDatesWeek = <String>{};
    final pointsByDate = <String, DailyProgressPoint>{};
    final timeline = <ValidationTimelineEntry>[];

    final now = _clock().toUtc();
    final weekStart = _formatDate(now.subtract(const Duration(days: 6)));
    var weekValidations = 0;
    var weekXp = 0;
    var cumulativeXp = 0;

    for (final event in events) {
      if (event.type != EventTypes.questValidated) continue;

      final native = _nativeById[event.entityId];
      final trackedRow = tracked[event.entityId];
      final customRow = custom[event.entityId];

      final attr =
          native?.attribute ??
          (trackedRow != null
              ? AttributeId.fromCode(trackedRow.attribute)
              : customRow != null
              ? AttributeId.fromCode(customRow.attribute)
              : null);
      if (attr == null) continue;

      final title = native?.title ?? customRow?.title ?? event.entityId;
      runningXp[attr] = runningXp[attr]! + event.xpCredited;
      cumulativeXp += event.xpCredited;
      activeDatesAllTime.add(event.logicalDate);

      if (event.logicalDate.compareTo(weekStart) >= 0) {
        activeDatesWeek.add(event.logicalDate);
        weekValidations++;
        weekXp += event.xpCredited;
      }

      final snap = ProgressionEngine.calculateProgression(
        rules: rules,
        xpByAttribute: runningXp,
        archetype: archetype,
      );
      pointsByDate[event.logicalDate] = DailyProgressPoint(
        logicalDate: event.logicalDate,
        cumulativeXp: cumulativeXp,
        ovr: snap.ovr,
      );

      timeline.add(
        ValidationTimelineEntry(
          eventId: event.eventId,
          questId: event.entityId,
          title: title,
          attribute: attr,
          xpCredited: event.xpCredited,
          logicalDate: event.logicalDate,
          createdAt: event.createdAt,
        ),
      );
    }

    final sortedDates = pointsByDate.keys.toList()..sort();
    _series = List.unmodifiable([
      for (final date in sortedDates) pointsByDate[date]!,
    ]);
    _xpByAttribute = Map.unmodifiable(runningXp);
    _allValidations = List.unmodifiable(timeline.reversed);

    final activeDaysWeekCount = activeDatesWeek.length.clamp(0, 7);
    final completionRate = ((activeDaysWeekCount / 7) * 100).round().clamp(
      0,
      100,
    );

    _weeklySummary = WeeklySummary(
      cumulativeActiveDays: activeDatesAllTime.length,
      activeDaysThisWeek: activeDaysWeekCount,
      validationsThisWeek: weekValidations,
      xpThisWeek: weekXp,
      completionRatePercent: completionRate,
      constructiveMessage: _buildConstructiveMessage(activeDaysWeekCount),
    );
    notifyListeners();
  }

  /// Strictly neutral and constructive messaging — never mentions broken
  /// streaks, penalties or guilt.
  static String _buildConstructiveMessage(int activeDaysThisWeek) {
    if (activeDaysThisWeek >= 5) {
      return 'Belle régularité cette semaine : tes acquis s\'ancrent durablement.';
    }
    if (activeDaysThisWeek >= 2) {
      return 'Progression régulière cette semaine. Chaque validation consolide ton parcours.';
    }
    if (activeDaysThisWeek == 1) {
      return 'Un premier pas posé cette semaine. Poursuis à ton rythme dès que tu le souhaites.';
    }
    return 'Ton parcours t\'attend quand tu es prêt. Tes acquis restent intacts.';
  }

  static String _formatDate(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
}
