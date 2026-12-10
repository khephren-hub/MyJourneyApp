import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../data/database/app_database.dart';
import '../../../../data/repositories/player_state_repository.dart';
import '../../../game_rules/domain/engine/suggestion_engine.dart';
import '../../../game_rules/domain/models/attribute.dart';
import '../../../onboarding/presentation/widgets/avatar_2d_preview.dart';
import '../state/home_controller.dart';

/// Main Home screen designed to be readable in under 5 seconds.
class HomePage extends StatelessWidget {
  const HomePage({super.key, this.controller, this.onOpenSettings});

  final HomeController? controller;
  final VoidCallback? onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final ctrl = controller;
    if (ctrl == null) {
      return const _HomeThemePreview();
    }

    return ListenableBuilder(
      listenable: ctrl,
      builder: (context, _) {
        if (ctrl.isLoading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final state = ctrl.playerState;
        if (state == null) {
          return const Scaffold(
            body: Center(child: Text('Profil introuvable')),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('MyJourney'),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: AppSpacing.sm),
                child: Center(
                  child: Text(
                    '${ctrl.xpEarnedToday} / ${ctrl.dailyXpCap} XP',
                    style: AppTypography.statSmall.copyWith(
                      color: ctrl.isDailyCapReached
                          ? AppColors.victoryGreen
                          : AppColors.electricBlue,
                    ),
                  ),
                ),
              ),
              if (onOpenSettings != null)
                IconButton(
                  tooltip: 'Paramètres',
                  icon: const Icon(Icons.settings_outlined),
                  onPressed: onOpenSettings,
                ),
            ],
          ),
          body: ListView(
            padding: AppSpacing.screen.add(
              const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            ),
            children: [
              _PlayerHeaderCard(controller: ctrl, state: state),
              AppSpacing.gapSm,
              if (ctrl.suggestions != null) ...[
                _BuildSuggestionsCard(
                  suggestions: ctrl.suggestions!,
                  onAccept: ctrl.acceptSuggestion,
                ),
                AppSpacing.gapSm,
              ],
              _DailyQuestsSection(controller: ctrl),
              AppSpacing.gapSm,
              _AttributesCompactGrid(state: state),
              AppSpacing.gapSm,
              _NextBadgeCard(
                nextBadge: ctrl.nextBadge,
                unlockedCount: state.unlockedBadges.length,
                totalBadges: ctrl.badges.badges.length,
              ),
            ],
          ),
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// 1. Player Header Card (2D portrait, archetype, bold Rajdhani OVR, Tier, XP)
// ---------------------------------------------------------------------------

class _PlayerHeaderCard extends StatelessWidget {
  const _PlayerHeaderCard({required this.controller, required this.state});

  final HomeController controller;
  final ReplayedPlayerState state;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final motion = AppMotion.of(context);
    final profile = state.profile;
    final layers = AvatarLayersConfig(
      baseLayer: profile.avatarBaseLayer,
      hairLayer: profile.avatarHairLayer,
      outfitLayer: profile.avatarOutfitLayer,
      accessoryLayer: profile.avatarAccessoryLayer,
      auraLayer: profile.avatarAuraLayer,
      backgroundLayer: profile.avatarBackgroundLayer,
    );
    final dailyProgress = (controller.xpEarnedToday / controller.dailyXpCap)
        .clamp(0.0, 1.0);

    return Card(
      child: Padding(
        padding: AppSpacing.card,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Avatar2DPreview(layers: layers, size: 72),
                AppSpacing.gapSm,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(state.archetype.name, style: textTheme.titleLarge),
                      AppSpacing.gapXs,
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xs,
                          vertical: AppSpacing.xxs,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.electricBlue.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(AppRadius.chip),
                          border: Border.all(
                            color: AppColors.electricBlue.withValues(
                              alpha: 0.6,
                            ),
                          ),
                        ),
                        child: Text(
                          state.progression.ovrTier.label,
                          style: textTheme.labelMedium?.copyWith(
                            color: AppColors.electricBlue,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'OVR',
                      style: textTheme.labelSmall?.copyWith(letterSpacing: 1.2),
                    ),
                    Text(
                      '${state.progression.ovr}',
                      style: AppTypography.ovr.copyWith(fontSize: 48),
                    ),
                  ],
                ),
              ],
            ),
            AppSpacing.gapSm,
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'XP globale · ${controller.totalCumulativeXp} XP',
                  style: textTheme.bodySmall,
                ),
                Text(
                  'Aujourd\'hui : ${controller.xpEarnedToday}/${controller.dailyXpCap} XP',
                  style: AppTypography.statSmall.copyWith(
                    fontSize: 13,
                    color: AppColors.electricBlue,
                  ),
                ),
              ],
            ),
            AppSpacing.gapXs,
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: dailyProgress),
              duration: motion.medium,
              curve: motion.curve,
              builder: (context, value, _) => LinearProgressIndicator(
                value: value,
                minHeight: AppSpacing.xs,
                borderRadius: AppRadius.buttonBorder,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 2. Build Suggestions Card (daily + monthly recommended, 1-click accept)
// ---------------------------------------------------------------------------

class _BuildSuggestionsCard extends StatelessWidget {
  const _BuildSuggestionsCard({
    required this.suggestions,
    required this.onAccept,
  });

  final QuestSuggestions suggestions;
  final Future<void> Function(ScoredQuest) onAccept;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final items = [
      if (suggestions.daily != null) ('Quête du jour', suggestions.daily!),
      if (suggestions.monthly != null) ('Quête du mois', suggestions.monthly!),
    ];
    if (items.isEmpty) return const SizedBox.shrink();

    return Card(
      child: Padding(
        padding: AppSpacing.card,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Suggestions du Build', style: textTheme.titleMedium),
            AppSpacing.gapSm,
            for (var i = 0; i < items.length; i++) ...[
              if (i > 0) const Divider(),
              _SuggestionRow(
                badgeLabel: items[i].$1,
                scored: items[i].$2,
                onAccept: () => onAccept(items[i].$2),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SuggestionRow extends StatelessWidget {
  const _SuggestionRow({
    required this.badgeLabel,
    required this.scored,
    required this.onAccept,
  });

  final String badgeLabel;
  final ScoredQuest scored;
  final VoidCallback onAccept;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$badgeLabel · ${scored.quest.attribute.code}',
                style: textTheme.labelSmall?.copyWith(
                  color: AppColors.electricBlue,
                ),
              ),
              AppSpacing.gapXs,
              Text(scored.quest.title, style: textTheme.bodyMedium),
            ],
          ),
        ),
        AppSpacing.gapXs,
        FilledButton(
          onPressed: onAccept,
          style: FilledButton.styleFrom(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.xs,
            ),
          ),
          child: const Text('Accepter'),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// 3. Active Daily Quests (1-tap validation, +XP Victory Green micro-anim,
//    empty state & daily cap banner)
// ---------------------------------------------------------------------------

class _DailyQuestsSection extends StatelessWidget {
  const _DailyQuestsSection({required this.controller});

  final HomeController controller;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final motion = AppMotion.of(context);
    final quests = controller.activeDailyQuests;
    final gain = controller.lastXpGain;

    return Card(
      child: Padding(
        padding: AppSpacing.card,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Quêtes quotidiennes actives',
                    style: textTheme.titleMedium,
                  ),
                ),
                AnimatedSwitcher(
                  duration: motion.fast,
                  transitionBuilder: (child, animation) =>
                      FadeTransition(opacity: animation, child: child),
                  child: gain == null
                      ? const SizedBox.shrink(key: ValueKey('no_gain'))
                      : Container(
                          key: ValueKey('gain_${gain.sequence}'),
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.xs,
                            vertical: AppSpacing.xxs,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.victoryGreen.withValues(
                              alpha: 0.18,
                            ),
                            borderRadius: BorderRadius.circular(AppRadius.chip),
                          ),
                          child: Text(
                            '+${gain.xpAwarded} XP',
                            style: AppTypography.statSmall.copyWith(
                              fontSize: 14,
                              color: AppColors.victoryGreen,
                            ),
                          ),
                        ),
                ),
              ],
            ),
            if (controller.isDailyCapReached) ...[
              AppSpacing.gapSm,
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.xs),
                decoration: BoxDecoration(
                  color: AppColors.victoryGreen.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(AppRadius.chip),
                  border: Border.all(
                    color: AppColors.victoryGreen.withValues(alpha: 0.5),
                  ),
                ),
                child: Text(
                  'Plafond quotidien atteint (${controller.dailyXpCap} / '
                  '${controller.dailyXpCap} XP) — belle régularité !',
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.victoryGreen,
                  ),
                ),
              ),
            ],
            AppSpacing.gapSm,
            if (quests.isEmpty)
              Text(
                'Aucune quête quotidienne active. Accepte une suggestion '
                'ci-dessus pour démarrer ta journée.',
                style: textTheme.bodyMedium?.copyWith(
                  color: AppColors.textMuted,
                ),
              )
            else
              for (var i = 0; i < quests.length; i++) ...[
                if (i > 0) const Divider(),
                _DailyQuestRow(
                  item: quests[i],
                  onValidate: () => controller.validateDailyQuest(quests[i]),
                ),
              ],
          ],
        ),
      ),
    );
  }
}

class _DailyQuestRow extends StatelessWidget {
  const _DailyQuestRow({required this.item, required this.onValidate});

  final HomeDailyQuestItem item;
  final VoidCallback onValidate;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${item.attribute.code} · +${item.baseXp} XP',
                style: AppTypography.statSmall.copyWith(
                  fontSize: 13,
                  color: AppColors.textMuted,
                ),
              ),
              Text(
                item.title,
                style: textTheme.bodyMedium?.copyWith(
                  decoration: item.isValidatedToday
                      ? TextDecoration.lineThrough
                      : null,
                  color: item.isValidatedToday
                      ? AppColors.textMuted
                      : AppColors.iceWhite,
                ),
              ),
            ],
          ),
        ),
        AppSpacing.gapXs,
        if (item.isValidatedToday)
          const Icon(Icons.check_circle, color: AppColors.victoryGreen)
        else
          FilledButton(
            onPressed: onValidate,
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xs,
              ),
            ),
            child: const Text('Valider'),
          ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// 4. Compact 6-Attribute Grid
// ---------------------------------------------------------------------------

class _AttributesCompactGrid extends StatelessWidget {
  const _AttributesCompactGrid({required this.state});

  final ReplayedPlayerState state;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: AppSpacing.card,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Attributs', style: textTheme.titleMedium),
            AppSpacing.gapSm,
            GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: AppSpacing.xs,
              crossAxisSpacing: AppSpacing.xs,
              childAspectRatio: 1.6,
              children: [
                for (final attr in AttributeId.values)
                  _AttributeCell(
                    code: attr.code,
                    level: state.progression.of(attr).level,
                    rating: state.progression.of(attr).rating,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AttributeCell extends StatelessWidget {
  const _AttributeCell({
    required this.code,
    required this.level,
    required this.rating,
  });

  final String code;
  final int level;
  final int rating;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xs),
      decoration: BoxDecoration(
        color: AppColors.midnightNavy,
        borderRadius: BorderRadius.circular(AppRadius.chip),
        border: Border.all(color: AppColors.outline),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            code,
            style: textTheme.labelMedium?.copyWith(color: AppColors.textMuted),
          ),
          Text('LVL $level', style: AppTypography.level.copyWith(fontSize: 16)),
          Text('$rating / 99', style: textTheme.labelSmall),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 5. Next Badge Progress Card
// ---------------------------------------------------------------------------

class _NextBadgeCard extends StatelessWidget {
  const _NextBadgeCard({
    required this.nextBadge,
    required this.unlockedCount,
    required this.totalBadges,
  });

  final NextBadgeProgress? nextBadge;
  final int unlockedCount;
  final int totalBadges;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final motion = AppMotion.of(context);
    final next = nextBadge;

    return Card(
      child: Padding(
        padding: AppSpacing.card,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Prochain badge', style: textTheme.titleMedium),
                Text(
                  '$unlockedCount / $totalBadges',
                  style: AppTypography.statSmall.copyWith(fontSize: 14),
                ),
              ],
            ),
            AppSpacing.gapSm,
            if (next == null)
              Text(
                'Tous les 50 badges sont débloqués !',
                style: textTheme.bodyMedium?.copyWith(
                  color: AppColors.victoryGreen,
                ),
              )
            else ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      '${next.badge.id} · ${next.badge.name}',
                      style: textTheme.bodyMedium,
                    ),
                  ),
                  Text(
                    '${next.currentPoints.round()} / ${next.badge.requiredPoints} pts ${next.badge.sphere.code}',
                    style: AppTypography.statSmall.copyWith(
                      fontSize: 13,
                      color: AppColors.electricBlue,
                    ),
                  ),
                ],
              ),
              AppSpacing.gapXs,
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: next.ratio),
                duration: motion.medium,
                curve: motion.curve,
                builder: (context, value, _) => LinearProgressIndicator(
                  value: value,
                  minHeight: AppSpacing.xs,
                  borderRadius: AppRadius.buttonBorder,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Lightweight fallback when [HomePage] is rendered without a [HomeController]
/// (e.g. standalone theme token tests).
class _HomeThemePreview extends StatelessWidget {
  const _HomeThemePreview();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final motion = AppMotion.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('MyJourney')),
      body: ListView(
        padding: AppSpacing.screen.add(
          const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        ),
        children: [
          Card(
            child: Padding(
              padding: AppSpacing.card,
              child: Row(
                children: [
                  const Text('78', style: AppTypography.ovr),
                  AppSpacing.gapSm,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('LVL 12', style: AppTypography.level),
                        AppSpacing.gapXs,
                        TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: 0.64),
                          duration: motion.slow,
                          curve: motion.curve,
                          builder: (context, value, _) =>
                              LinearProgressIndicator(
                                value: value,
                                minHeight: AppSpacing.xs,
                                borderRadius: AppRadius.buttonBorder,
                              ),
                        ),
                        AppSpacing.gapXs,
                        Text('640 / 1000 XP', style: textTheme.bodySmall),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
