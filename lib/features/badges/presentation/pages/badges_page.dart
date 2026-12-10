import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../game_rules/domain/models/archetype.dart';
import '../../../game_rules/domain/models/badge.dart';
import '../state/badges_controller.dart';

/// Shows the celebratory modal revealing a newly unlocked badge.
Future<void> showBadgeUnlockRevealDialog(
  BuildContext context, {
  required BadgeDefinition badge,
  required BadgeCategory category,
}) => showDialog<void>(
  context: context,
  builder: (context) {
    final textTheme = Theme.of(context).textTheme;
    return AlertDialog(
      title: Row(
        children: [
          const Icon(Icons.emoji_events, color: AppColors.victoryGreen),
          AppSpacing.gapXs,
          Expanded(
            child: Text('Badge débloqué !', style: textTheme.titleLarge),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            badge.id,
            style: AppTypography.level.copyWith(color: AppColors.victoryGreen),
          ),
          AppSpacing.gapXs,
          Text(badge.name, style: textTheme.headlineSmall),
          AppSpacing.gapXs,
          Text(badge.description, style: textTheme.bodyMedium),
          AppSpacing.gapSm,
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.xs),
            decoration: BoxDecoration(
              color: AppColors.electricBlue.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(AppRadius.chip),
            ),
            child: Text(
              'Bonus équipé : ${category.bonusDescription}',
              style: textTheme.bodySmall?.copyWith(color: AppColors.iceWhite),
            ),
          ),
        ],
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Continuer'),
        ),
      ],
    );
  },
);

/// Badges screen: grid of all 50 badges across the 5 spheres with progress
/// bars on locked badges and unlock reveal modal.
class BadgesPage extends StatefulWidget {
  const BadgesPage({super.key, required this.controller});

  final BadgesController controller;

  @override
  State<BadgesPage> createState() => _BadgesPageState();
}

class _BadgesPageState extends State<BadgesPage> {
  bool _dialogOpen = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_checkPendingReveals);
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkPendingReveals());
  }

  @override
  void dispose() {
    widget.controller.removeListener(_checkPendingReveals);
    super.dispose();
  }

  Future<void> _checkPendingReveals() async {
    if (!mounted || _dialogOpen) return;
    final next = widget.controller.dequeueReveal();
    if (next == null) return;
    _dialogOpen = true;
    await showBadgeUnlockRevealDialog(
      context,
      badge: next,
      category: widget.controller.badges.category(next.sphere),
    );
    _dialogOpen = false;
    if (mounted && widget.controller.nextPendingReveal != null) {
      await _checkPendingReveals();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final state = widget.controller.playerState;
        final textTheme = Theme.of(context).textTheme;
        final unlockedCount = state?.unlockedBadges.length ?? 0;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Badges'),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: AppSpacing.sm),
                child: Center(
                  child: Text(
                    '$unlockedCount / ${widget.controller.badges.badges.length}',
                    style: AppTypography.statSmall.copyWith(
                      color: AppColors.victoryGreen,
                    ),
                  ),
                ),
              ),
            ],
          ),
          body: ListView(
            padding: AppSpacing.screen.add(
              const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            ),
            children: [
              for (final sphere in BadgeSphere.values) ...[
                _SphereBadgeSection(
                  controller: widget.controller,
                  category: widget.controller.badges.category(sphere),
                  badges: widget.controller.badges.bySphere(sphere),
                  currentPoints: widget.controller.pointsForSphere(sphere),
                  textTheme: textTheme,
                ),
                AppSpacing.gapMd,
              ],
            ],
          ),
        );
      },
    );
  }
}

class _SphereBadgeSection extends StatelessWidget {
  const _SphereBadgeSection({
    required this.controller,
    required this.category,
    required this.badges,
    required this.currentPoints,
    required this.textTheme,
  });

  final BadgesController controller;
  final BadgeCategory category;
  final List<BadgeDefinition> badges;
  final double currentPoints;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${category.sphere.code} — ${category.name}',
              style: textTheme.titleLarge,
            ),
            Text(
              '${currentPoints.round()} pts',
              style: AppTypography.statSmall.copyWith(
                fontSize: 14,
                color: AppColors.electricBlue,
              ),
            ),
          ],
        ),
        AppSpacing.gapXs,
        Text(category.bonusDescription, style: textTheme.bodySmall),
        AppSpacing.gapSm,
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: badges.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: AppSpacing.xs,
            crossAxisSpacing: AppSpacing.xs,
            childAspectRatio: 1.45,
          ),
          itemBuilder: (context, index) {
            final badge = badges[index];
            final unlocked = controller.isUnlocked(badge.id);
            final progress = (currentPoints / badge.requiredPoints).clamp(
              0.0,
              1.0,
            );
            return Card(
              shape: RoundedRectangleBorder(
                borderRadius: AppRadius.cardBorder,
                side: BorderSide(
                  color: unlocked ? AppColors.victoryGreen : AppColors.outline,
                  width: unlocked ? 1.5 : 1,
                ),
              ),
              child: InkWell(
                borderRadius: AppRadius.cardBorder,
                onTap: unlocked
                    ? () => showBadgeUnlockRevealDialog(
                        context,
                        badge: badge,
                        category: category,
                      )
                    : null,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.xs),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            badge.id,
                            style: AppTypography.statSmall.copyWith(
                              fontSize: 14,
                              color: unlocked
                                  ? AppColors.victoryGreen
                                  : AppColors.textMuted,
                            ),
                          ),
                          Icon(
                            unlocked ? Icons.verified : Icons.lock_outline,
                            size: 16,
                            color: unlocked
                                ? AppColors.victoryGreen
                                : AppColors.textMuted,
                          ),
                        ],
                      ),
                      Text(
                        badge.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodyMedium,
                      ),
                      if (unlocked)
                        Text(
                          'Débloqué · +${badge.xpBonusPercent}%',
                          style: textTheme.labelSmall?.copyWith(
                            color: AppColors.victoryGreen,
                          ),
                        )
                      else
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            LinearProgressIndicator(
                              value: progress,
                              minHeight: 6,
                              borderRadius: AppRadius.buttonBorder,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${currentPoints.round()}/${badge.requiredPoints}',
                              style: textTheme.labelSmall,
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
