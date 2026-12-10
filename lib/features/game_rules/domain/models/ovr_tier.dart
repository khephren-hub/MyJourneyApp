import 'rules_json.dart';

/// OVR tiers, ordered from lowest to highest.
///
/// [code] is the stable identifier persisted in storage and in `events`.
enum OvrTierId {
  rookie('rookie'),
  prospect('prospect'),
  pro('pro'),
  allStar('all_star'),
  superstar('superstar'),
  legend('legend');

  const OvrTierId(this.code);

  final String code;

  static OvrTierId fromCode(String code) => values.firstWhere(
    (t) => t.code == code,
    orElse: () => throw RulesFormatException('Unknown OVR tier "$code".'),
  );
}

/// One OVR tier and its inclusive lower bound.
final class OvrTier {
  const OvrTier({required this.id, required this.label, required this.minOvr});

  factory OvrTier.fromJson(JsonObject json) => OvrTier(
    id: OvrTierId.fromCode(json.string('id')),
    label: json.string('label'),
    minOvr: json.integer('minOvr'),
  );

  final OvrTierId id;
  final String label;

  /// Inclusive lower bound: an OVR ≥ [minOvr] reaches this tier.
  final int minOvr;

  @override
  bool operator ==(Object other) =>
      other is OvrTier &&
      other.id == id &&
      other.label == label &&
      other.minOvr == minOvr;

  @override
  int get hashCode => Object.hash(id, label, minOvr);

  @override
  String toString() => 'OvrTier(${id.code}, $label, ≥$minOvr)';
}

/// OVR range and its tiers (one per [OvrTierId], strictly ascending).
final class OvrScale {
  OvrScale({required this.min, required this.max, required List<OvrTier> tiers})
    : tiers = List.unmodifiable(tiers) {
    _validate();
  }

  factory OvrScale.fromJson(JsonObject json) => OvrScale(
    min: json.integer('min'),
    max: json.integer('max'),
    tiers: json.objects('tiers').map(OvrTier.fromJson).toList(),
  );

  final int min;
  final int max;

  /// Tiers sorted by [OvrTierId] order (unmodifiable).
  final List<OvrTier> tiers;

  /// Returns the tier reached by [ovr] (clamped to [min]..[max]).
  OvrTier tierFor(int ovr) {
    final value = ovr.clamp(min, max);
    return tiers.lastWhere((t) => value >= t.minOvr);
  }

  /// Returns the tier with the given [id].
  OvrTier tier(OvrTierId id) => tiers[id.index];

  void _validate() {
    if (min >= max) {
      throw const RulesFormatException('ovr.min must be < ovr.max.');
    }
    if (tiers.length != OvrTierId.values.length) {
      throw RulesFormatException(
        'ovr.tiers must define exactly ${OvrTierId.values.length} tiers.',
      );
    }
    for (var i = 0; i < tiers.length; i++) {
      if (tiers[i].id != OvrTierId.values[i]) {
        throw RulesFormatException(
          'ovr.tiers[$i] must be "${OvrTierId.values[i].code}".',
        );
      }
      if (i > 0 && tiers[i].minOvr <= tiers[i - 1].minOvr) {
        throw const RulesFormatException(
          'ovr.tiers thresholds must be strictly ascending.',
        );
      }
    }
    if (tiers.first.minOvr != min) {
      throw const RulesFormatException(
        'The first OVR tier must start at ovr.min.',
      );
    }
    if (tiers.last.minOvr > max) {
      throw const RulesFormatException('OVR thresholds must be <= ovr.max.');
    }
  }

  @override
  bool operator ==(Object other) =>
      other is OvrScale &&
      other.min == min &&
      other.max == max &&
      listEquals(other.tiers, tiers);

  @override
  int get hashCode => Object.hash(min, max, Object.hashAll(tiers));
}
