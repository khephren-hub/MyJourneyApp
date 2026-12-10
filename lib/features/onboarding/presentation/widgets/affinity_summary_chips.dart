import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../game_rules/domain/models/archetype.dart';

/// Displays an archetype's Affinity Circle breakdown:
/// native sphere (100 %), adjacent spheres (60 %) and distant spheres (40 %).
class AffinitySummaryChips extends StatelessWidget {
  const AffinitySummaryChips({super.key, required this.archetype});

  final Archetype archetype;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final native = archetype.nativeSphere;
    final adjacent = BadgeSphere.values
        .where((s) => native.circleDistanceTo(s) == 1)
        .toList();
    final distant = BadgeSphere.values
        .where((s) => native.circleDistanceTo(s) == 2)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _tierRow(
          context,
          label: '100 % Native',
          spheres: [native],
          accent: AppColors.victoryGreen,
          textTheme: textTheme,
        ),
        AppSpacing.gapXs,
        _tierRow(
          context,
          label: '60 % Voisines',
          spheres: adjacent,
          accent: AppColors.electricBlue,
          textTheme: textTheme,
        ),
        AppSpacing.gapXs,
        _tierRow(
          context,
          label: '40 % Éloignées',
          spheres: distant,
          accent: AppColors.textMuted,
          textTheme: textTheme,
        ),
      ],
    );
  }

  Widget _tierRow(
    BuildContext context, {
    required String label,
    required List<BadgeSphere> spheres,
    required Color accent,
    required TextTheme textTheme,
  }) {
    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xxs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        SizedBox(
          width: 112,
          child: Text(
            label,
            style: textTheme.labelMedium?.copyWith(color: accent),
          ),
        ),
        for (final sphere in spheres)
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xs,
              vertical: AppSpacing.xxs,
            ),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(AppRadius.chip),
              border: Border.all(color: accent.withValues(alpha: 0.5)),
            ),
            child: Text(
              sphere.code,
              style: AppTypography.statSmall.copyWith(
                fontSize: 13,
                color: AppColors.iceWhite,
              ),
            ),
          ),
      ],
    );
  }
}
