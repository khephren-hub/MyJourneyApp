import 'rules_json.dart';

/// Quest difficulty levels, ordered from easiest to hardest.
///
/// [code] is the stable identifier persisted in storage and in `events`.
enum XpDifficulty {
  easy('easy'),
  medium('medium'),
  hard('hard'),
  epic('epic'),
  monthlyChallenge('monthly_challenge');

  const XpDifficulty(this.code);

  final String code;

  static XpDifficulty fromCode(String code) => values.firstWhere(
    (d) => d.code == code,
    orElse: () => throw RulesFormatException('Unknown difficulty "$code".'),
  );
}

/// XP awarded for one difficulty level (e.g. Facile → 10 XP).
final class XpTier {
  const XpTier({
    required this.difficulty,
    required this.label,
    required this.xp,
  });

  factory XpTier.fromJson(JsonObject json) => XpTier(
    difficulty: XpDifficulty.fromCode(json.string('id')),
    label: json.string('label'),
    xp: json.integer('xp'),
  );

  final XpDifficulty difficulty;
  final String label;
  final int xp;

  @override
  bool operator ==(Object other) =>
      other is XpTier &&
      other.difficulty == difficulty &&
      other.label == label &&
      other.xp == xp;

  @override
  int get hashCode => Object.hash(difficulty, label, xp);

  @override
  String toString() => 'XpTier(${difficulty.code}, $label, $xp XP)';
}
