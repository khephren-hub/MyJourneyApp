import 'package:material_ui/material_ui.dart';

import '../../../../data/database/app_database.dart';
import '../../../../data/database/tables.dart';
import '../../../../data/repositories/player_state_repository.dart';
import '../../../game_rules/domain/engine/progression_engine.dart';
import '../../../game_rules/domain/models/badge.dart';
import '../../../game_rules/domain/models/game_rules.dart';

/// Outfit unlockable by reaching an OVR tier.
final class TierOutfit {
  const TierOutfit({
    required this.id,
    required this.label,
    required this.requiredTier,
  });

  final String id;
  final String label;
  final OvrTierId requiredTier;
}

/// ViewModel for the Player screen (full-body 2D avatar, tier-unlocked outfits,
/// and 3 equippable badge slots with max 1 per sphere & +25 % cap).
class PlayerController extends ChangeNotifier {
  PlayerController({
    required this.database,
    required this.playerStateRepository,
    required this.badges,
    DateTime Function()? clock,
    this.onDataChanged,
  }) : _clock = clock ?? DateTime.now;

  static const int maxEquippedSlots = 3;

  static const List<TierOutfit> tierOutfits = [
    TierOutfit(
      id: 'outfit_sport',
      label: 'Tenue Rookie Sport',
      requiredTier: OvrTierId.rookie,
    ),
    TierOutfit(
      id: 'outfit_casual',
      label: 'Tenue Rookie Urbaine',
      requiredTier: OvrTierId.rookie,
    ),
    TierOutfit(
      id: 'outfit_prospect',
      label: 'Armure Prospect',
      requiredTier: OvrTierId.prospect,
    ),
    TierOutfit(
      id: 'outfit_pro',
      label: 'Tenue Pro',
      requiredTier: OvrTierId.pro,
    ),
    TierOutfit(
      id: 'outfit_all_star',
      label: 'Tenue All-Star',
      requiredTier: OvrTierId.allStar,
    ),
    TierOutfit(
      id: 'outfit_superstar',
      label: 'Tenue Superstar',
      requiredTier: OvrTierId.superstar,
    ),
    TierOutfit(
      id: 'outfit_legend',
      label: 'Tenue Legend',
      requiredTier: OvrTierId.legend,
    ),
  ];

  final AppDatabase database;
  final PlayerStateRepository playerStateRepository;
  final BadgeCatalog badges;
  final DateTime Function() _clock;
  final VoidCallback? onDataChanged;

  ReplayedPlayerState? _playerState;
  ReplayedPlayerState? get playerState => _playerState;

  List<BadgeDefinition> get equippedBadges {
    final state = _playerState;
    if (state == null) return const [];
    return state.equippedBadgeIds.map(badges.byId).toList(growable: false);
  }

  /// Raw sum of equipped badge bonuses.
  int get rawEquippedBonusPercent =>
      equippedBadges.fold<int>(0, (sum, b) => sum + b.xpBonusPercent);

  /// Cumulative equipped badge bonus capped at `+25 %`.
  int get cappedEquippedBonusPercent => rawEquippedBonusPercent.clamp(
    0,
    ProgressionEngine.maxEquippedBadgeBonusPercent,
  );

  bool isOutfitUnlocked(TierOutfit outfit) {
    final state = _playerState;
    if (state == null) return false;
    return state.progression.ovrTier.id.index >= outfit.requiredTier.index;
  }

  Future<void> load() async {
    _playerState = await playerStateRepository.replayPlayerState();
    notifyListeners();
  }

  /// Equips a tier-unlocked outfit (updates 2D layers only; never archetype).
  Future<bool> equipOutfit(TierOutfit outfit) async {
    final state = _playerState;
    if (state == null || !isOutfitUnlocked(outfit)) return false;

    final p = state.profile;
    await database.updateAvatarLayers(
      avatarLayers: AvatarLayersConfig(
        baseLayer: p.avatarBaseLayer,
        hairLayer: p.avatarHairLayer,
        outfitLayer: outfit.id,
        accessoryLayer: p.avatarAccessoryLayer,
        auraLayer: p.avatarAuraLayer,
        backgroundLayer: p.avatarBackgroundLayer,
      ),
      now: _clock().toUtc(),
    );
    await load();
    onDataChanged?.call();
    return true;
  }

  /// Equips an unlocked [badge] into the 3 slots (max 1 per sphere).
  ///
  /// If another badge of the same sphere is already equipped, replaces it.
  /// Returns an error message if all 3 distinct slots are already full.
  Future<String?> equipBadge(BadgeDefinition badge) async {
    final state = _playerState;
    if (state == null) return 'Profil introuvable.';

    final unlockedIds = state.unlockedBadges.map((b) => b.id).toSet();
    if (!unlockedIds.contains(badge.id)) {
      return 'Ce badge n\'est pas encore débloqué.';
    }
    if (state.equippedBadgeIds.contains(badge.id)) {
      return null;
    }

    final currentEquipped = equippedBadges;
    final sameSphere = currentEquipped
        .where((b) => b.sphere == badge.sphere)
        .toList();

    if (sameSphere.isEmpty && currentEquipped.length >= maxEquippedSlots) {
      return 'Les $maxEquippedSlots emplacements sont occupés. Retire un badge avant d\'en équiper un nouveau.';
    }

    final now = _clock().toUtc();
    final today = _formatDate(now);

    for (final old in sameSphere) {
      await database.appendEvent(
        type: EventTypes.badgeUnequipped,
        entityId: old.id,
        xpCredited: 0,
        logicalDate: today,
        createdAt: now,
        idemKey: 'unequip:${old.id}:${now.microsecondsSinceEpoch}',
      );
    }

    await database.appendEvent(
      type: EventTypes.badgeEquipped,
      entityId: badge.id,
      xpCredited: 0,
      logicalDate: today,
      createdAt: now,
      idemKey: 'equip:${badge.id}:${now.microsecondsSinceEpoch}',
    );

    await load();
    onDataChanged?.call();
    return null;
  }

  /// Unequips a badge from its active slot.
  Future<void> unequipBadge(String badgeId) async {
    final state = _playerState;
    if (state == null || !state.equippedBadgeIds.contains(badgeId)) return;

    final now = _clock().toUtc();
    final today = _formatDate(now);
    await database.appendEvent(
      type: EventTypes.badgeUnequipped,
      entityId: badgeId,
      xpCredited: 0,
      logicalDate: today,
      createdAt: now,
      idemKey: 'unequip:$badgeId:${now.microsecondsSinceEpoch}',
    );
    await load();
    onDataChanged?.call();
  }

  static String _formatDate(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
}
