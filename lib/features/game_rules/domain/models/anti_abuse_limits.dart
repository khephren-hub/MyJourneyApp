import 'rules_json.dart';

/// Catch-up policy: validating a quest for a past day.
///
/// With the default config, J-1 is allowed at 100 % XP and the XP is charged
/// to the previous day's cap (not today's).
final class CatchUpPolicy {
  const CatchUpPolicy({
    required this.maxDaysBack,
    required this.xpPercent,
    required this.chargedToOriginalDayCap,
  });

  factory CatchUpPolicy.fromJson(JsonObject json) => CatchUpPolicy(
    maxDaysBack: json.integer('maxDaysBack'),
    xpPercent: json.integer('xpPercent'),
    chargedToOriginalDayCap: json.boolean('chargedToOriginalDayCap'),
  );

  /// How many days in the past can still be validated (1 = J-1 only).
  final int maxDaysBack;

  /// Share of the normal XP granted for a catch-up validation (0–100).
  final int xpPercent;

  /// When `true`, catch-up XP and validations count towards the cap of the
  /// day being caught up, not the current day.
  final bool chargedToOriginalDayCap;

  /// XP granted when catching up a quest normally worth [baseXp].
  int catchUpXp(int baseXp) => baseXp * xpPercent ~/ 100;

  @override
  bool operator ==(Object other) =>
      other is CatchUpPolicy &&
      other.maxDaysBack == maxDaysBack &&
      other.xpPercent == xpPercent &&
      other.chargedToOriginalDayCap == chargedToOriginalDayCap;

  @override
  int get hashCode =>
      Object.hash(maxDaysBack, xpPercent, chargedToOriginalDayCap);
}

/// Anti-abuse guardrails. They only limit *gains*; they never remove XP
/// (zero-punishment rule).
final class AntiAbuseLimits {
  const AntiAbuseLimits({
    required this.dailyXpCap,
    required this.maxValidationsPerDay,
    required this.minDelayBetweenValidations,
    required this.minDelayFromActivationToValidation,
    required this.maxActiveQuests,
    required this.maxActiveCustomQuests,
    required this.catchUp,
  });

  factory AntiAbuseLimits.fromJson(JsonObject json) => AntiAbuseLimits(
    dailyXpCap: json.integer('dailyXpCap'),
    maxValidationsPerDay: json.integer('maxValidationsPerDay'),
    minDelayBetweenValidations: Duration(
      seconds: json.integer('minSecondsBetweenValidations'),
    ),
    minDelayFromActivationToValidation: Duration(
      seconds: json.integer('minSecondsFromActivationToValidation'),
    ),
    maxActiveQuests: json.integer('maxActiveQuests'),
    maxActiveCustomQuests: json.integer('maxActiveCustomQuests'),
    catchUp: CatchUpPolicy.fromJson(json.object('catchUp')),
  );

  /// Maximum XP that can be earned for a single day.
  final int dailyXpCap;

  /// Maximum number of quest validations for a single day.
  final int maxValidationsPerDay;

  /// Minimum delay between two validations.
  final Duration minDelayBetweenValidations;

  /// Minimum delay between activating/creating a quest and validating it.
  final Duration minDelayFromActivationToValidation;

  /// Maximum number of simultaneously active quests (all kinds).
  final int maxActiveQuests;

  /// Maximum number of simultaneously active custom quests, included in
  /// [maxActiveQuests].
  final int maxActiveCustomQuests;

  final CatchUpPolicy catchUp;

  /// Throws [RulesFormatException] if the limits are inconsistent.
  void validate() {
    void positive(String name, num value) {
      if (value <= 0) {
        throw RulesFormatException('antiAbuse.$name must be > 0.');
      }
    }

    positive('dailyXpCap', dailyXpCap);
    positive('maxValidationsPerDay', maxValidationsPerDay);
    positive('maxActiveQuests', maxActiveQuests);
    positive('maxActiveCustomQuests', maxActiveCustomQuests);
    if (minDelayBetweenValidations.isNegative ||
        minDelayFromActivationToValidation.isNegative) {
      throw const RulesFormatException('antiAbuse delays must be >= 0.');
    }
    if (maxActiveCustomQuests > maxActiveQuests) {
      throw const RulesFormatException(
        'antiAbuse.maxActiveCustomQuests cannot exceed maxActiveQuests.',
      );
    }
    if (catchUp.maxDaysBack < 0) {
      throw const RulesFormatException('catchUp.maxDaysBack must be >= 0.');
    }
    if (catchUp.xpPercent < 0 || catchUp.xpPercent > 100) {
      throw const RulesFormatException('catchUp.xpPercent must be 0–100.');
    }
  }

  @override
  bool operator ==(Object other) =>
      other is AntiAbuseLimits &&
      other.dailyXpCap == dailyXpCap &&
      other.maxValidationsPerDay == maxValidationsPerDay &&
      other.minDelayBetweenValidations == minDelayBetweenValidations &&
      other.minDelayFromActivationToValidation ==
          minDelayFromActivationToValidation &&
      other.maxActiveQuests == maxActiveQuests &&
      other.maxActiveCustomQuests == maxActiveCustomQuests &&
      other.catchUp == catchUp;

  @override
  int get hashCode => Object.hash(
    dailyXpCap,
    maxValidationsPerDay,
    minDelayBetweenValidations,
    minDelayFromActivationToValidation,
    maxActiveQuests,
    maxActiveCustomQuests,
    catchUp,
  );
}
