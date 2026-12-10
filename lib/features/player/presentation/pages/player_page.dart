import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../data/database/app_database.dart';
import '../../../game_rules/domain/engine/progression_engine.dart';
import '../state/player_controller.dart';
import '../widgets/full_body_avatar_2d.dart';

/// Player screen: full-body 2D avatar, tier-unlocked outfits, and 3 badge
/// slots (max 1 per sphere, cumulative XP bonus capped at +25 %).
class PlayerPage extends StatelessWidget {
  const PlayerPage({super.key, required this.controller});

  final PlayerController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final state = controller.playerState;
        if (state == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final textTheme = Theme.of(context).textTheme;
        final p = state.profile;
        final layers = AvatarLayersConfig(
          baseLayer: p.avatarBaseLayer,
          hairLayer: p.avatarHairLayer,
          outfitLayer: p.avatarOutfitLayer,
          accessoryLayer: p.avatarAccessoryLayer,
          auraLayer: p.avatarAuraLayer,
          backgroundLayer: p.avatarBackgroundLayer,
        );
        final equipped = controller.equippedBadges;

        return Scaffold(
          appBar: AppBar(title: const Text('Joueur')),
          body: ListView(
            padding: AppSpacing.screen.add(
              const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            ),
            children: [
              // 1. Full-body 2D avatar + archetype + OVR/Tier
              Card(
                child: Padding(
                  padding: AppSpacing.card,
                  child: Column(
                    children: [
                      FullBodyAvatar2D(layers: layers),
                      AppSpacing.gapSm,
                      Text(
                        state.archetype.name,
                        style: textTheme.headlineSmall,
                      ),
                      AppSpacing.gapXs,
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'OVR ${state.progression.ovr}',
                            style: AppTypography.level,
                          ),
                          AppSpacing.gapSm,
                          Text(
                            state.progression.ovrTier.label,
                            style: textTheme.labelLarge?.copyWith(
                              color: AppColors.victoryGreen,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              AppSpacing.gapSm,

              // 2. 3 equippable badge slots (max 1 per sphere, capped at +25 %)
              Card(
                child: Padding(
                  padding: AppSpacing.card,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Badges équipés (${equipped.length}/${PlayerController.maxEquippedSlots})',
                            style: textTheme.titleMedium,
                          ),
                          Text(
                            '+${controller.cappedEquippedBonusPercent} % XP (max +${ProgressionEngine.maxEquippedBadgeBonusPercent} %)',
                            style: AppTypography.statSmall.copyWith(
                              fontSize: 13,
                              color: AppColors.victoryGreen,
                            ),
                          ),
                        ],
                      ),
                      AppSpacing.gapXs,
                      Text(
                        '1 badge maximum par sphère · bonus cumulé plafonné à +25 %.',
                        style: textTheme.bodySmall,
                      ),
                      AppSpacing.gapSm,
                      Row(
                        children: [
                          for (
                            var i = 0;
                            i < PlayerController.maxEquippedSlots;
                            i++
                          ) ...[
                            if (i > 0) AppSpacing.gapXs,
                            Expanded(
                              child: _BadgeSlotTile(
                                badge: i < equipped.length ? equipped[i] : null,
                                onUnequip: i < equipped.length
                                    ? () => controller.unequipBadge(
                                        equipped[i].id,
                                      )
                                    : null,
                              ),
                            ),
                          ],
                        ],
                      ),
                      if (state.unlockedBadges.isNotEmpty) ...[
                        AppSpacing.gapSm,
                        Text('Badges débloqués', style: textTheme.labelLarge),
                        AppSpacing.gapXs,
                        Wrap(
                          spacing: AppSpacing.xs,
                          runSpacing: AppSpacing.xs,
                          children: [
                            for (final badge in state.unlockedBadges)
                              FilterChip(
                                label: Text(
                                  '${badge.id} (+${badge.xpBonusPercent}%)',
                                ),
                                selected: state.equippedBadgeIds.contains(
                                  badge.id,
                                ),
                                onSelected: (selected) async {
                                  if (!selected) {
                                    await controller.unequipBadge(badge.id);
                                  } else {
                                    final err = await controller.equipBadge(
                                      badge,
                                    );
                                    if (err != null && context.mounted) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                            SnackBar(content: Text(err)),
                                          );
                                    }
                                  }
                                },
                              ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              AppSpacing.gapSm,

              // 3. Tier-unlocked outfits
              Card(
                child: Padding(
                  padding: AppSpacing.card,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Tenues débloquées par Tier',
                        style: textTheme.titleMedium,
                      ),
                      AppSpacing.gapSm,
                      for (final outfit in PlayerController.tierOutfits) ...[
                        _OutfitTile(
                          outfit: outfit,
                          unlocked: controller.isOutfitUnlocked(outfit),
                          equipped: p.avatarOutfitLayer == outfit.id,
                          onEquip: () => controller.equipOutfit(outfit),
                        ),
                        AppSpacing.gapXs,
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _BadgeSlotTile extends StatelessWidget {
  const _BadgeSlotTile({required this.badge, required this.onUnequip});

  final dynamic badge;
  final VoidCallback? onUnequip;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    if (badge == null) {
      return Container(
        height: 76,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.midnightNavy,
          borderRadius: BorderRadius.circular(AppRadius.chip),
          border: Border.all(color: AppColors.outline),
        ),
        child: Text('Libre', style: textTheme.bodySmall),
      );
    }

    return Container(
      height: 76,
      padding: const EdgeInsets.all(AppSpacing.xs),
      decoration: BoxDecoration(
        color: AppColors.victoryGreen.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppRadius.chip),
        border: Border.all(color: AppColors.victoryGreen),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            badge.id as String,
            style: AppTypography.statSmall.copyWith(
              fontSize: 14,
              color: AppColors.victoryGreen,
            ),
          ),
          Text('+${badge.xpBonusPercent}%', style: textTheme.labelSmall),
          GestureDetector(
            onTap: onUnequip,
            child: Text(
              'Retirer',
              style: textTheme.labelSmall?.copyWith(
                color: AppColors.performanceOrange,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OutfitTile extends StatelessWidget {
  const _OutfitTile({
    required this.outfit,
    required this.unlocked,
    required this.equipped,
    required this.onEquip,
  });

  final TierOutfit outfit;
  final bool unlocked;
  final bool equipped;
  final VoidCallback onEquip;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        unlocked ? Icons.checkroom : Icons.lock_outline,
        color: unlocked ? AppColors.electricBlue : AppColors.textMuted,
      ),
      title: Text(outfit.label, style: textTheme.bodyMedium),
      subtitle: Text(
        unlocked
            ? 'Débloquée'
            : 'Requiert le tier ${outfit.requiredTier.code.toUpperCase()}',
        style: textTheme.bodySmall,
      ),
      trailing: equipped
          ? const Icon(Icons.check_circle, color: AppColors.victoryGreen)
          : unlocked
          ? OutlinedButton(onPressed: onEquip, child: const Text('Équiper'))
          : null,
    );
  }
}
