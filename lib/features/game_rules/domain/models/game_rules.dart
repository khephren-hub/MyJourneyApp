import 'dart:convert';

import 'anti_abuse_limits.dart';
import 'attribute.dart';
import 'ovr_tier.dart';
import 'rules_json.dart';
import 'xp_tier.dart';

export 'anti_abuse_limits.dart';
export 'attribute.dart';
export 'ovr_tier.dart';
export 'rules_json.dart' show RulesFormatException;
export 'xp_tier.dart';

/// Immutable game rules loaded from `assets/config/rules.json`.
///
/// All invariants are checked at construction: an invalid config throws a
/// [RulesFormatException] instead of producing an inconsistent object.
final class GameRules {
  GameRules({
    required this.schemaVersion,
    required List<Attribute> attributes,
    required List<XpTier> xpScale,
    required this.antiAbuse,
    required this.ovr,
  }) : attributes = List.unmodifiable(attributes),
       xpScale = List.unmodifiable(xpScale) {
    _validate();
  }

  factory GameRules.fromJson(Map<String, Object?> map) {
    final json = JsonObject(map);
    return GameRules(
      schemaVersion: json.integer('schemaVersion'),
      attributes: json.objects('attributes').map(Attribute.fromJson).toList(),
      xpScale: json.objects('xpScale').map(XpTier.fromJson).toList(),
      antiAbuse: AntiAbuseLimits.fromJson(json.object('antiAbuse')),
      ovr: OvrScale.fromJson(json.object('ovr')),
    );
  }

  /// Parses the raw content of `rules.json`.
  factory GameRules.fromJsonString(String source) {
    final Object? decoded;
    try {
      decoded = jsonDecode(source);
    } on FormatException catch (e) {
      throw RulesFormatException('Invalid JSON: ${e.message}');
    }
    if (decoded is! Map<String, Object?>) {
      throw const RulesFormatException('rules.json: expected an object.');
    }
    return GameRules.fromJson(decoded);
  }

  /// Highest config schema version understood by this build.
  static const int supportedSchemaVersion = 1;

  final int schemaVersion;

  /// The 6 exclusive attributes, in [AttributeId] order (unmodifiable).
  final List<Attribute> attributes;

  /// XP scale, in [XpDifficulty] order (unmodifiable).
  final List<XpTier> xpScale;

  final AntiAbuseLimits antiAbuse;

  final OvrScale ovr;

  Attribute attribute(AttributeId id) => attributes[id.index];

  XpTier xpTier(XpDifficulty difficulty) => xpScale[difficulty.index];

  /// Base XP awarded for a quest of the given [difficulty].
  int xpFor(XpDifficulty difficulty) => xpTier(difficulty).xp;

  void _validate() {
    if (schemaVersion < 1 || schemaVersion > supportedSchemaVersion) {
      throw RulesFormatException(
        'Unsupported schemaVersion $schemaVersion '
        '(supported: $supportedSchemaVersion).',
      );
    }
    _checkOrdered(attributes.map((a) => a.id).toList(), AttributeId.values);
    _checkOrdered(
      xpScale.map((t) => t.difficulty).toList(),
      XpDifficulty.values,
    );
    for (var i = 0; i < xpScale.length; i++) {
      final xp = xpScale[i].xp;
      if (xp <= 0) {
        throw const RulesFormatException('XP values must be > 0.');
      }
      if (i > 0 && xp <= xpScale[i - 1].xp) {
        throw const RulesFormatException(
          'XP scale must be strictly ascending by difficulty.',
        );
      }
    }
    antiAbuse.validate();
    if (xpScale.last.xp > antiAbuse.dailyXpCap) {
      throw const RulesFormatException(
        'A single quest cannot be worth more than dailyXpCap.',
      );
    }
  }

  static void _checkOrdered<T extends Enum>(List<T> actual, List<T> expected) {
    if (!listEquals(actual, expected)) {
      throw RulesFormatException(
        'Expected exactly ${expected.map((e) => e.name).join(', ')} '
        'in this order, got ${actual.map((e) => e.name).join(', ')}.',
      );
    }
  }

  @override
  bool operator ==(Object other) =>
      other is GameRules &&
      other.schemaVersion == schemaVersion &&
      listEquals(other.attributes, attributes) &&
      listEquals(other.xpScale, xpScale) &&
      other.antiAbuse == antiAbuse &&
      other.ovr == ovr;

  @override
  int get hashCode => Object.hash(
    schemaVersion,
    Object.hashAll(attributes),
    Object.hashAll(xpScale),
    antiAbuse,
    ovr,
  );
}
