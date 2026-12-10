import 'dart:convert';

import 'attribute.dart';
import 'rules_json.dart';
import 'xp_tier.dart';

/// The 5 badge progression spheres ordered along the Affinity Circle:
/// `PHY → INT → DIS → SOC → MEN → PHY`.
enum BadgeSphere {
  phy('PHY'),
  intellect('INT'),
  dis('DIS'),
  soc('SOC'),
  men('MEN');

  const BadgeSphere(this.code);

  final String code;

  /// Shortest ring distance (0, 1 or 2) between `this` and [other] on the
  /// 5-sphere Affinity Circle.
  int circleDistanceTo(BadgeSphere other) {
    final n = values.length;
    final diff = (index - other.index).abs();
    return diff <= n - diff ? diff : n - diff;
  }

  static BadgeSphere fromCode(String code) => values.firstWhere(
    (s) => s.code == code,
    orElse: () => throw RulesFormatException('Unknown badge sphere "$code".'),
  );
}

/// Progression coefficients on the Affinity Circle:
/// `1.00` native, `0.60` adjacent (distance 1), `0.40` distant (distance 2).
final class AffinityCoefficients {
  AffinityCoefficients({
    required this.native,
    required this.adjacent,
    required this.distant,
  }) {
    if (native != 1.0 || adjacent != 0.6 || distant != 0.4) {
      throw RulesFormatException(
        'Affinity coefficients must be native=1.00, adjacent=0.60, distant=0.40 '
        '(got $native, $adjacent, $distant).',
      );
    }
  }

  factory AffinityCoefficients.fromJson(JsonObject json) =>
      AffinityCoefficients(
        native: json.decimal('native'),
        adjacent: json.decimal('adjacent'),
        distant: json.decimal('distant'),
      );

  final double native;
  final double adjacent;
  final double distant;

  double coefficientFor(BadgeSphere nativeSphere, BadgeSphere targetSphere) =>
      switch (nativeSphere.circleDistanceTo(targetSphere)) {
        0 => native,
        1 => adjacent,
        _ => distant,
      };

  @override
  bool operator ==(Object other) =>
      other is AffinityCoefficients &&
      other.native == native &&
      other.adjacent == adjacent &&
      other.distant == distant;

  @override
  int get hashCode => Object.hash(native, adjacent, distant);
}

/// Sub-focus for `SER` quests determining whether they credit `SOC` or `MEN`.
enum SerQuestFocus {
  relational('relational'),
  innerBalance('inner_balance');

  const SerQuestFocus(this.code);

  final String code;

  static SerQuestFocus fromCode(String code) => values.firstWhere(
    (f) => f.code == code,
    orElse: () => throw RulesFormatException('Unknown SER focus "$code".'),
  );
}

/// Mapping table from the 6 attributes to the 5 badge spheres.
final class AttributeSphereMapping {
  AttributeSphereMapping({
    required Map<AttributeId, Map<BadgeSphere, double>> directMappings,
    required Map<SerQuestFocus, Map<BadgeSphere, double>> serFocusMappings,
  }) : _direct = Map.unmodifiable({
         for (final e in directMappings.entries)
           e.key: Map<BadgeSphere, double>.unmodifiable(e.value),
       }),
       _serFocus = Map.unmodifiable({
         for (final e in serFocusMappings.entries)
           e.key: Map<BadgeSphere, double>.unmodifiable(e.value),
       }) {
    _validate();
  }

  factory AttributeSphereMapping.fromJson(JsonObject json) {
    final direct = <AttributeId, Map<BadgeSphere, double>>{};
    final serFocus = <SerQuestFocus, Map<BadgeSphere, double>>{};

    Map<BadgeSphere, double> parseSpheres(JsonObject obj) => {
      for (final k in obj.keys) BadgeSphere.fromCode(k): obj.decimal(k),
    };

    for (final key in json.keys) {
      final attr = AttributeId.fromCode(key);
      final entry = json.object(key);
      final type = entry.string('type');
      if (attr == AttributeId.ser) {
        if (type != 'by_focus') {
          throw const RulesFormatException(
            'SER sphere mapping must use type "by_focus".',
          );
        }
        final focusObj = entry.object('focusSpheres');
        for (final fk in focusObj.keys) {
          serFocus[SerQuestFocus.fromCode(fk)] = parseSpheres(
            focusObj.object(fk),
          );
        }
      } else {
        if (type != 'fixed' && type != 'split') {
          throw RulesFormatException(
            'Attribute ${attr.code} sphere mapping must use "fixed" or "split".',
          );
        }
        direct[attr] = parseSpheres(entry.object('spheres'));
      }
    }
    return AttributeSphereMapping(
      directMappings: direct,
      serFocusMappings: serFocus,
    );
  }

  static const double _sumTolerance = 1e-9;

  final Map<AttributeId, Map<BadgeSphere, double>> _direct;
  final Map<SerQuestFocus, Map<BadgeSphere, double>> _serFocus;

  /// Returns the badge sphere credit distribution (summing to 1.0) for
  /// [attribute]. [serFocus] is required when [attribute] is [AttributeId.ser].
  Map<BadgeSphere, double> spheresFor(
    AttributeId attribute, {
    SerQuestFocus? serFocus,
  }) {
    if (attribute == AttributeId.ser) {
      if (serFocus == null) {
        throw const RulesFormatException(
          'serFocus is required to resolve badge spheres for SER.',
        );
      }
      return _serFocus[serFocus]!;
    }
    return _direct[attribute]!;
  }

  void _validate() {
    void checkExpected(
      Map<BadgeSphere, double>? actual,
      Map<BadgeSphere, double> expected,
      String label,
    ) {
      if (actual == null || !mapEquals(actual, expected)) {
        throw RulesFormatException(
          'Invalid sphere mapping for $label (expected $expected, got $actual).',
        );
      }
      final sum = actual.values.reduce((a, b) => a + b);
      if ((sum - 1.0).abs() > _sumTolerance) {
        throw RulesFormatException(
          'Sphere weights for $label must sum to 1.0.',
        );
      }
    }

    checkExpected(_direct[AttributeId.vig], const {
      BadgeSphere.phy: 1.0,
    }, 'VIG');
    checkExpected(_direct[AttributeId.nut], const {
      BadgeSphere.phy: 1.0,
    }, 'NUT');
    checkExpected(_direct[AttributeId.sav], const {
      BadgeSphere.intellect: 1.0,
    }, 'SAV');
    checkExpected(_direct[AttributeId.str], const {
      BadgeSphere.dis: 1.0,
    }, 'STR');
    checkExpected(_direct[AttributeId.rec], const {
      BadgeSphere.phy: 0.5,
      BadgeSphere.men: 0.5,
    }, 'REC');
    checkExpected(_serFocus[SerQuestFocus.relational], const {
      BadgeSphere.soc: 1.0,
    }, 'SER.relational');
    checkExpected(_serFocus[SerQuestFocus.innerBalance], const {
      BadgeSphere.men: 1.0,
    }, 'SER.inner_balance');
  }

  @override
  bool operator ==(Object other) {
    if (other is! AttributeSphereMapping) return false;
    if (_direct.length != other._direct.length ||
        _serFocus.length != other._serFocus.length) {
      return false;
    }
    for (final e in _direct.entries) {
      final otherVal = other._direct[e.key];
      if (otherVal == null || !mapEquals(e.value, otherVal)) return false;
    }
    for (final e in _serFocus.entries) {
      final otherVal = other._serFocus[e.key];
      if (otherVal == null || !mapEquals(e.value, otherVal)) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(
    Object.hashAll(
      _direct.entries.map(
        (e) => Object.hash(
          e.key,
          Object.hashAll(e.value.keys),
          Object.hashAll(e.value.values),
        ),
      ),
    ),
    Object.hashAll(
      _serFocus.entries.map(
        (e) => Object.hash(
          e.key,
          Object.hashAll(e.value.keys),
          Object.hashAll(e.value.values),
        ),
      ),
    ),
  );
}

/// The 5 fixed player archetypes.
///
/// Chosen once at avatar creation and immutable thereafter (non-negotiable
/// rule #3). [code] is the stable identifier persisted in storage and `events`.
enum ArchetypeId {
  athlete('athlete', BadgeSphere.phy),
  student('student', BadgeSphere.intellect),
  entrepreneur('entrepreneur', BadgeSphere.dis),
  federator('federator', BadgeSphere.soc),
  sage('sage', BadgeSphere.men);

  const ArchetypeId(this.code, this.expectedNativeSphere);

  final String code;
  final BadgeSphere expectedNativeSphere;

  static ArchetypeId fromCode(String code) => values.firstWhere(
    (a) => a.code == code,
    orElse: () => throw RulesFormatException('Unknown archetype "$code".'),
  );
}

/// Recurrence cadence for a native quest template.
enum QuestCadence {
  daily('daily'),
  weekly('weekly'),
  monthly('monthly');

  const QuestCadence(this.code);

  final String code;

  static QuestCadence fromCode(String code) => values.firstWhere(
    (c) => c.code == code,
    orElse: () => throw RulesFormatException('Unknown quest cadence "$code".'),
  );
}

/// Immutable template for a native quest belonging to an [Archetype].
final class NativeQuestTemplate {
  NativeQuestTemplate({
    required this.id,
    required this.attribute,
    required this.cadence,
    required this.difficulty,
    required this.title,
    this.serFocus,
  }) {
    if (id.trim().isEmpty) {
      throw const RulesFormatException('Quest id must not be empty.');
    }
    if (title.trim().isEmpty) {
      throw RulesFormatException('Quest "$id" title must not be empty.');
    }
    if (attribute == AttributeId.ser && serFocus == null) {
      throw RulesFormatException(
        'SER quest "$id" must specify serFocus ("relational" or "inner_balance").',
      );
    }
    if (attribute != AttributeId.ser && serFocus != null) {
      throw RulesFormatException(
        'Non-SER quest "$id" must not specify serFocus.',
      );
    }
    if (attribute == AttributeId.nut &&
        _forbiddenNutritionTerms.hasMatch(title)) {
      throw RulesFormatException(
        'Nutrition quest "$id" must not mention weight, calories or diet.',
      );
    }
  }

  factory NativeQuestTemplate.fromJson(JsonObject json) {
    final focusCode = json.optionalString('serFocus');
    return NativeQuestTemplate(
      id: json.string('id'),
      attribute: AttributeId.fromCode(json.string('attribute')),
      cadence: QuestCadence.fromCode(json.string('cadence')),
      difficulty: XpDifficulty.fromCode(json.string('difficulty')),
      title: json.string('title'),
      serFocus: focusCode == null ? null : SerQuestFocus.fromCode(focusCode),
    );
  }

  /// Forbidden terms for Nutrition (`NUT`) quests (weight, calories, diet).
  static final RegExp _forbiddenNutritionTerms = RegExp(
    r'\b(poids|calories?|kcal|r[ée]gimes?|di[èe]tes?|maigrir|mincir|je[ûu]nes?)\b',
    caseSensitive: false,
  );

  /// Stable quest template ID (safe to persist in `events`).
  final String id;

  /// The single attribute this quest contributes to.
  final AttributeId attribute;

  final QuestCadence cadence;
  final XpDifficulty difficulty;

  /// Required for `SER` quests to route badge progression to `SOC` or `MEN`.
  final SerQuestFocus? serFocus;

  /// Display title from the bundled catalog (never written to `events`).
  final String title;

  @override
  bool operator ==(Object other) =>
      other is NativeQuestTemplate &&
      other.id == id &&
      other.attribute == attribute &&
      other.cadence == cadence &&
      other.difficulty == difficulty &&
      other.serFocus == serFocus &&
      other.title == title;

  @override
  int get hashCode =>
      Object.hash(id, attribute, cadence, difficulty, serFocus, title);

  @override
  String toString() =>
      'NativeQuestTemplate($id, ${attribute.code}, ${cadence.code})';
}

/// One choice in a personality quiz question (+1 point to [archetype]).
final class PersonalityQuizChoice {
  PersonalityQuizChoice({required this.archetype, required this.label}) {
    if (label.trim().isEmpty) {
      throw RulesFormatException(
        'Quiz choice label for "${archetype.code}" must not be empty.',
      );
    }
  }

  factory PersonalityQuizChoice.fromJson(JsonObject json) =>
      PersonalityQuizChoice(
        archetype: ArchetypeId.fromCode(json.string('archetype')),
        label: json.string('label'),
      );

  final ArchetypeId archetype;
  final String label;

  @override
  bool operator ==(Object other) =>
      other is PersonalityQuizChoice &&
      other.archetype == archetype &&
      other.label == label;

  @override
  int get hashCode => Object.hash(archetype, label);
}

/// One personality quiz question with exactly 5 choices (1 per archetype).
final class PersonalityQuizQuestion {
  PersonalityQuizQuestion({
    required this.id,
    required this.prompt,
    required List<PersonalityQuizChoice> choices,
  }) : choices = List.unmodifiable(choices) {
    if (id.trim().isEmpty) {
      throw const RulesFormatException('Quiz question id must not be empty.');
    }
    if (prompt.trim().isEmpty) {
      throw RulesFormatException('Quiz question "$id" prompt is empty.');
    }
    if (this.choices.length != ArchetypeId.values.length) {
      throw RulesFormatException(
        'Quiz question "$id" must define exactly '
        '${ArchetypeId.values.length} choices.',
      );
    }
    if (this.choices.map((c) => c.archetype).toSet().length !=
        ArchetypeId.values.length) {
      throw RulesFormatException(
        'Quiz question "$id" must cover each archetype exactly once.',
      );
    }
  }

  factory PersonalityQuizQuestion.fromJson(JsonObject json) =>
      PersonalityQuizQuestion(
        id: json.string('id'),
        prompt: json.string('prompt'),
        choices: json
            .objects('choices')
            .map(PersonalityQuizChoice.fromJson)
            .toList(),
      );

  final String id;
  final String prompt;
  final List<PersonalityQuizChoice> choices;

  @override
  bool operator ==(Object other) =>
      other is PersonalityQuizQuestion &&
      other.id == id &&
      other.prompt == prompt &&
      listEquals(other.choices, choices);

  @override
  int get hashCode => Object.hash(id, prompt, Object.hashAll(choices));
}

/// Advisory recommendation computed from the 10-question personality quiz.
///
/// Never imposes an archetype on the player: [isMandatory] is always `false`.
final class QuizRecommendation {
  QuizRecommendation({
    required Map<ArchetypeId, int> scores,
    required List<ArchetypeId> ranking,
    required List<ArchetypeId> topArchetypes,
  }) : scores = Map.unmodifiable(scores),
       ranking = List.unmodifiable(ranking),
       topArchetypes = List.unmodifiable(topArchetypes);

  /// Points per archetype (+1 per matching choice; sum equals 10).
  final Map<ArchetypeId, int> scores;

  /// Deterministic ranking of all 5 archetypes sorted by score descending,
  /// breaking ties stably by [ArchetypeId] order.
  final List<ArchetypeId> ranking;

  /// Archetype(s) tied for the highest score (non-empty).
  final List<ArchetypeId> topArchetypes;

  /// Primary suggested archetype (first among [topArchetypes]).
  ArchetypeId get recommended => topArchetypes.first;

  /// Whether there is a tie at the top.
  bool get hasTie => topArchetypes.length > 1;

  /// The quiz is strictly advisory and never forces a choice.
  bool get isMandatory => false;

  @override
  bool operator ==(Object other) =>
      other is QuizRecommendation &&
      mapEquals(other.scores, scores) &&
      listEquals(other.ranking, ranking) &&
      listEquals(other.topArchetypes, topArchetypes);

  @override
  int get hashCode => Object.hash(
    Object.hashAll(ArchetypeId.values.map((a) => scores[a])),
    Object.hashAll(ranking),
    Object.hashAll(topArchetypes),
  );
}

/// Immutable archetype definition: native sphere, Affinity Circle badge
/// coefficients, attribute suggestion weights (summing to 1.00) and native
/// catalog of 18 quests (1 daily, 1 weekly, 1 monthly per attribute).
final class Archetype {
  Archetype({
    required this.id,
    required this.name,
    required this.orientation,
    required this.nativeSphere,
    required Map<BadgeSphere, double> badgeAffinity,
    required Map<AttributeId, double> weights,
    required List<NativeQuestTemplate> quests,
  }) : badgeAffinity = Map.unmodifiable(badgeAffinity),
       weights = Map.unmodifiable(weights),
       quests = List.unmodifiable(quests) {
    _validate();
  }

  factory Archetype.fromJson(JsonObject json) {
    final rawAffinity = json.object('badgeAffinity');
    final parsedAffinity = <BadgeSphere, double>{
      for (final key in rawAffinity.keys)
        BadgeSphere.fromCode(key): rawAffinity.decimal(key),
    };
    final rawWeights = json.object('weights');
    final parsedWeights = <AttributeId, double>{
      for (final key in rawWeights.keys)
        AttributeId.fromCode(key): rawWeights.decimal(key),
    };
    return Archetype(
      id: ArchetypeId.fromCode(json.string('id')),
      name: json.string('name'),
      orientation: json.string('orientation'),
      nativeSphere: BadgeSphere.fromCode(json.string('nativeSphere')),
      badgeAffinity: parsedAffinity,
      weights: parsedWeights,
      quests: json.objects('quests').map(NativeQuestTemplate.fromJson).toList(),
    );
  }

  /// Expected number of native quests per archetype (6 attributes × 3 cadences).
  static const int expectedQuestCount = 18;

  static const double _weightSumTolerance = 1e-9;

  final ArchetypeId id;
  final String name;
  final String orientation;
  final BadgeSphere nativeSphere;

  /// Badge progression coefficients across the 5 [BadgeSphere]s (unmodifiable).
  final Map<BadgeSphere, double> badgeAffinity;

  /// Attribute suggestion weights across all 6 [AttributeId]s; sums to 1.00.
  final Map<AttributeId, double> weights;

  /// Native catalog of 18 quests for this archetype (unmodifiable).
  final List<NativeQuestTemplate> quests;

  /// Badge progression coefficient for [sphere] (`1.00`, `0.60`, or `0.40`).
  double badgeCoefficientFor(BadgeSphere sphere) => badgeAffinity[sphere]!;

  /// Suggestion weight of [attribute] for this archetype.
  double weightOf(AttributeId attribute) => weights[attribute]!;

  /// Returns the native quest for ([attribute], [cadence]).
  NativeQuestTemplate questFor(AttributeId attribute, QuestCadence cadence) =>
      quests.firstWhere(
        (q) => q.attribute == attribute && q.cadence == cadence,
      );

  /// All 3 native quests (daily, weekly, monthly) for [attribute].
  List<NativeQuestTemplate> questsForAttribute(AttributeId attribute) =>
      quests.where((q) => q.attribute == attribute).toList(growable: false);

  void _validate() {
    if (name.trim().isEmpty) {
      throw RulesFormatException('Archetype "${id.code}" name is empty.');
    }
    if (orientation.trim().isEmpty) {
      throw RulesFormatException(
        'Archetype "${id.code}" orientation is empty.',
      );
    }
    if (nativeSphere != id.expectedNativeSphere) {
      throw RulesFormatException(
        'Archetype "${id.code}" must have nativeSphere '
        '${id.expectedNativeSphere.code} (got ${nativeSphere.code}).',
      );
    }

    // Badge affinity: all 5 spheres present.
    if (badgeAffinity.length != BadgeSphere.values.length) {
      throw RulesFormatException(
        'Archetype "${id.code}" must define badgeAffinity for all '
        '${BadgeSphere.values.length} spheres.',
      );
    }

    // Weights: all 6 attributes present, strictly positive, summing to 1.00.
    if (weights.length != AttributeId.values.length) {
      throw RulesFormatException(
        'Archetype "${id.code}" must define weights for all '
        '${AttributeId.values.length} attributes.',
      );
    }
    var sum = 0.0;
    for (final attr in AttributeId.values) {
      final w = weights[attr];
      if (w == null || !w.isFinite || w <= 0 || w > 1) {
        throw RulesFormatException(
          'Archetype "${id.code}" weight for ${attr.code} must be in (0, 1].',
        );
      }
      sum += w;
    }
    if ((sum - 1.0).abs() > _weightSumTolerance) {
      throw RulesFormatException(
        'Archetype "${id.code}" weights must sum to 1.00 (got $sum).',
      );
    }

    // Quests: exactly 18, covering every (AttributeId, QuestCadence) once.
    if (quests.length != expectedQuestCount) {
      throw RulesFormatException(
        'Archetype "${id.code}" must define exactly $expectedQuestCount '
        'quests (got ${quests.length}).',
      );
    }
    final seenSlots = <(AttributeId, QuestCadence)>{};
    final seenIds = <String>{};
    for (final quest in quests) {
      if (!seenIds.add(quest.id)) {
        throw RulesFormatException(
          'Archetype "${id.code}" has duplicate quest id "${quest.id}".',
        );
      }
      if (!seenSlots.add((quest.attribute, quest.cadence))) {
        throw RulesFormatException(
          'Archetype "${id.code}" has duplicate quest for '
          '(${quest.attribute.code}, ${quest.cadence.code}).',
        );
      }
    }
  }

  @override
  bool operator ==(Object other) =>
      other is Archetype &&
      other.id == id &&
      other.name == name &&
      other.orientation == orientation &&
      other.nativeSphere == nativeSphere &&
      mapEquals(other.badgeAffinity, badgeAffinity) &&
      mapEquals(other.weights, weights) &&
      listEquals(other.quests, quests);

  @override
  int get hashCode => Object.hash(
    id,
    name,
    orientation,
    nativeSphere,
    Object.hashAll(BadgeSphere.values.map((s) => badgeAffinity[s])),
    Object.hashAll(AttributeId.values.map((a) => weights[a])),
    Object.hashAll(quests),
  );

  @override
  String toString() => 'Archetype(${id.code}, $name)';
}

/// Immutable catalog of the 5 archetypes, Affinity Circle, attribute-to-sphere
/// mapping, 90 native quests and 10-question personality quiz loaded from
/// `assets/config/archetypes.json`.
final class ArchetypeCatalog {
  ArchetypeCatalog({
    required this.schemaVersion,
    required List<BadgeSphere> affinityCircle,
    required this.affinityCoefficients,
    required this.attributeSphereMapping,
    required List<Archetype> archetypes,
    required List<PersonalityQuizQuestion> personalityQuiz,
  }) : affinityCircle = List.unmodifiable(affinityCircle),
       archetypes = List.unmodifiable(archetypes),
       personalityQuiz = List.unmodifiable(personalityQuiz) {
    _validate();
  }

  factory ArchetypeCatalog.fromJson(Map<String, Object?> map) {
    final json = JsonObject(map);
    return ArchetypeCatalog(
      schemaVersion: json.integer('schemaVersion'),
      affinityCircle: json
          .strings('affinityCircle')
          .map(BadgeSphere.fromCode)
          .toList(),
      affinityCoefficients: AffinityCoefficients.fromJson(
        json.object('affinityCoefficients'),
      ),
      attributeSphereMapping: AttributeSphereMapping.fromJson(
        json.object('attributeSphereMapping'),
      ),
      archetypes: json.objects('archetypes').map(Archetype.fromJson).toList(),
      personalityQuiz: json
          .objects('personalityQuiz')
          .map(PersonalityQuizQuestion.fromJson)
          .toList(),
    );
  }

  /// Parses the raw content of `archetypes.json`.
  factory ArchetypeCatalog.fromJsonString(String source) {
    final Object? decoded;
    try {
      decoded = jsonDecode(source);
    } on FormatException catch (e) {
      throw RulesFormatException('Invalid JSON: ${e.message}');
    }
    if (decoded is! Map<String, Object?>) {
      throw const RulesFormatException('archetypes.json: expected an object.');
    }
    return ArchetypeCatalog.fromJson(decoded);
  }

  static const int supportedSchemaVersion = 1;

  /// Total native quests across all 5 archetypes (5 × 18 = 90).
  static const int expectedTotalQuests = 90;

  /// Number of questions in the personality quiz.
  static const int expectedQuizQuestionCount = 10;

  final int schemaVersion;

  /// Ordered Affinity Circle: `PHY → INT → DIS → SOC → MEN → PHY`.
  final List<BadgeSphere> affinityCircle;

  final AffinityCoefficients affinityCoefficients;

  final AttributeSphereMapping attributeSphereMapping;

  /// The 5 archetypes, in [ArchetypeId] order (unmodifiable).
  final List<Archetype> archetypes;

  /// The 10-question personality quiz (unmodifiable).
  final List<PersonalityQuizQuestion> personalityQuiz;

  Archetype byId(ArchetypeId id) => archetypes[id.index];

  /// All 90 native quests across the 5 archetypes.
  Iterable<NativeQuestTemplate> get allQuests =>
      archetypes.expand((a) => a.quests);

  /// Computes the effective badge progression credit per [BadgeSphere] when a
  /// player with [playerArchetype] validates [quest], applying both the
  /// attribute-to-sphere split and the archetype's Affinity Circle coefficient.
  Map<BadgeSphere, double> badgeCreditsForQuest(
    ArchetypeId playerArchetype,
    NativeQuestTemplate quest,
  ) {
    final archetype = byId(playerArchetype);
    final rawSpheres = attributeSphereMapping.spheresFor(
      quest.attribute,
      serFocus: quest.serFocus,
    );
    return Map.unmodifiable({
      for (final entry in rawSpheres.entries)
        entry.key: entry.value * archetype.badgeCoefficientFor(entry.key),
    });
  }

  /// Scores the 10-question personality quiz (+1 per selected archetype) and
  /// returns an advisory [QuizRecommendation] without ever imposing the choice.
  QuizRecommendation evaluateQuiz(Map<String, ArchetypeId> answers) {
    final expectedIds = personalityQuiz.map((q) => q.id).toSet();
    if (answers.length != expectedIds.length ||
        !expectedIds.every(answers.containsKey)) {
      throw const RulesFormatException(
        'All 10 personality quiz questions must be answered.',
      );
    }
    final scores = <ArchetypeId, int>{
      for (final id in ArchetypeId.values) id: 0,
    };
    for (final question in personalityQuiz) {
      final chosen = answers[question.id]!;
      scores[chosen] = scores[chosen]! + 1;
    }
    final ranking = List<ArchetypeId>.of(ArchetypeId.values)
      ..sort((a, b) {
        final byScore = scores[b]!.compareTo(scores[a]!);
        return byScore != 0 ? byScore : a.index.compareTo(b.index);
      });
    final maxScore = scores[ranking.first]!;
    final top = [
      for (final id in ranking)
        if (scores[id] == maxScore) id,
    ];
    return QuizRecommendation(
      scores: scores,
      ranking: ranking,
      topArchetypes: top,
    );
  }

  void _validate() {
    if (schemaVersion < 1 || schemaVersion > supportedSchemaVersion) {
      throw RulesFormatException(
        'Unsupported schemaVersion $schemaVersion '
        '(supported: $supportedSchemaVersion).',
      );
    }
    if (!listEquals(affinityCircle, BadgeSphere.values)) {
      throw RulesFormatException(
        'affinityCircle must be ${BadgeSphere.values.map((s) => s.code).join(' → ')}.',
      );
    }
    final actualIds = archetypes.map((a) => a.id).toList();
    if (!listEquals(actualIds, ArchetypeId.values)) {
      throw RulesFormatException(
        'Expected exactly ${ArchetypeId.values.map((e) => e.code).join(', ')} '
        'in this order, got ${actualIds.map((e) => e.code).join(', ')}.',
      );
    }
    for (final archetype in archetypes) {
      for (final sphere in BadgeSphere.values) {
        final expected = affinityCoefficients.coefficientFor(
          archetype.nativeSphere,
          sphere,
        );
        final actual = archetype.badgeAffinity[sphere];
        if (actual == null || (actual - expected).abs() > 1e-9) {
          throw RulesFormatException(
            'Archetype "${archetype.id.code}" affinity for ${sphere.code} '
            'must be $expected (got $actual).',
          );
        }
      }
    }
    final globalQuestIds = <String>{};
    for (final quest in allQuests) {
      if (!globalQuestIds.add(quest.id)) {
        throw RulesFormatException(
          'Duplicate quest id "${quest.id}" across archetypes.',
        );
      }
    }
    if (globalQuestIds.length != expectedTotalQuests) {
      throw RulesFormatException(
        'Expected $expectedTotalQuests total quests '
        '(got ${globalQuestIds.length}).',
      );
    }
    if (personalityQuiz.length != expectedQuizQuestionCount) {
      throw RulesFormatException(
        'personalityQuiz must have exactly $expectedQuizQuestionCount '
        'questions (got ${personalityQuiz.length}).',
      );
    }
    final seenQuizIds = <String>{};
    for (final q in personalityQuiz) {
      if (!seenQuizIds.add(q.id)) {
        throw RulesFormatException('Duplicate quiz question id "${q.id}".');
      }
    }
  }

  @override
  bool operator ==(Object other) =>
      other is ArchetypeCatalog &&
      other.schemaVersion == schemaVersion &&
      listEquals(other.affinityCircle, affinityCircle) &&
      other.affinityCoefficients == affinityCoefficients &&
      other.attributeSphereMapping == attributeSphereMapping &&
      listEquals(other.archetypes, archetypes) &&
      listEquals(other.personalityQuiz, personalityQuiz);

  @override
  int get hashCode => Object.hash(
    schemaVersion,
    Object.hashAll(affinityCircle),
    affinityCoefficients,
    attributeSphereMapping,
    Object.hashAll(archetypes),
    Object.hashAll(personalityQuiz),
  );
}
