import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../game_rules/domain/models/attribute.dart';
import '../state/progress_controller.dart';
import '../widgets/simple_line_chart.dart';

/// Progress screen: simple charts (cumulative XP, OVR evolution, 6-attribute
/// distribution), filterable validation timeline, and neutral constructive
/// weekly summary.
class ProgressPage extends StatelessWidget {
  const ProgressPage({super.key, required this.controller});

  final ProgressController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final textTheme = Theme.of(context).textTheme;
        final summary = controller.weeklySummary;
        final series = controller.series;
        final validations = controller.filteredValidations;

        return Scaffold(
          appBar: AppBar(title: const Text('Progrès')),
          body: ListView(
            padding: AppSpacing.screen.add(
              const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            ),
            children: [
              // 1. Neutral & constructive weekly summary
              _WeeklySummaryCard(summary: summary, textTheme: textTheme),
              AppSpacing.gapSm,

              // 2. Cumulative XP chart
              Card(
                child: Padding(
                  padding: AppSpacing.card,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('XP cumulés', style: textTheme.titleMedium),
                          Text(
                            '${controller.totalXp} XP',
                            style: AppTypography.statSmall.copyWith(
                              color: AppColors.electricBlue,
                            ),
                          ),
                        ],
                      ),
                      AppSpacing.gapSm,
                      SimpleLineChart(
                        values: series
                            .map((p) => p.cumulativeXp.toDouble())
                            .toList(),
                        lineColor: AppColors.electricBlue,
                      ),
                    ],
                  ),
                ),
              ),
              AppSpacing.gapSm,

              // 3. OVR evolution chart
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
                            'Évolution de l\'OVR',
                            style: textTheme.titleMedium,
                          ),
                          Text(
                            'OVR ${series.isEmpty ? 0 : series.last.ovr}',
                            style: AppTypography.statSmall.copyWith(
                              color: AppColors.victoryGreen,
                            ),
                          ),
                        ],
                      ),
                      AppSpacing.gapSm,
                      SimpleLineChart(
                        values: series.map((p) => p.ovr.toDouble()).toList(),
                        lineColor: AppColors.victoryGreen,
                        maxY: 99,
                      ),
                    ],
                  ),
                ),
              ),
              AppSpacing.gapSm,

              // 4. 6-attribute distribution
              _AttributeDistributionCard(
                xpByAttribute: controller.xpByAttribute,
                totalXp: controller.totalXp,
                textTheme: textTheme,
              ),
              AppSpacing.gapSm,

              // 5. Filterable validation timeline
              Card(
                child: Padding(
                  padding: AppSpacing.card,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Chronologie des validations',
                        style: textTheme.titleMedium,
                      ),
                      AppSpacing.gapSm,
                      Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        children: [
                          ChoiceChip(
                            label: const Text('Tous'),
                            selected: controller.attributeFilter == null,
                            onSelected: (_) =>
                                controller.setAttributeFilter(null),
                          ),
                          for (final attr in AttributeId.values)
                            ChoiceChip(
                              label: Text(attr.code),
                              selected: controller.attributeFilter == attr,
                              onSelected: (_) =>
                                  controller.setAttributeFilter(attr),
                            ),
                        ],
                      ),
                      AppSpacing.gapSm,
                      if (validations.isEmpty)
                        Text(
                          'Aucune validation pour ce filtre.',
                          style: textTheme.bodySmall,
                        )
                      else
                        for (var i = 0; i < validations.length; i++) ...[
                          if (i > 0) const Divider(),
                          _TimelineRow(
                            entry: validations[i],
                            textTheme: textTheme,
                          ),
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

class _WeeklySummaryCard extends StatelessWidget {
  const _WeeklySummaryCard({required this.summary, required this.textTheme});

  final WeeklySummary summary;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: AppSpacing.card,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Bilan hebdomadaire', style: textTheme.titleMedium),
            AppSpacing.gapSm,
            Row(
              children: [
                Expanded(
                  child: _MetricTile(
                    label: 'Jours actifs cumulés',
                    value: '${summary.cumulativeActiveDays}',
                    color: AppColors.electricBlue,
                  ),
                ),
                AppSpacing.gapXs,
                Expanded(
                  child: _MetricTile(
                    label: 'Taux de réalisation',
                    value: '${summary.completionRatePercent} %',
                    color: AppColors.victoryGreen,
                  ),
                ),
                AppSpacing.gapXs,
                Expanded(
                  child: _MetricTile(
                    label: 'XP (7 jours)',
                    value: '+${summary.xpThisWeek}',
                    color: AppColors.performanceOrange,
                  ),
                ),
              ],
            ),
            AppSpacing.gapSm,
            Text(
              summary.constructiveMessage,
              style: textTheme.bodyMedium?.copyWith(color: AppColors.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xs),
      decoration: BoxDecoration(
        color: AppColors.midnightNavy,
        borderRadius: BorderRadius.circular(AppRadius.chip),
        border: Border.all(color: AppColors.outline),
      ),
      child: Column(
        children: [
          Text(value, style: AppTypography.level.copyWith(color: color)),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelSmall,
          ),
        ],
      ),
    );
  }
}

class _AttributeDistributionCard extends StatelessWidget {
  const _AttributeDistributionCard({
    required this.xpByAttribute,
    required this.totalXp,
    required this.textTheme,
  });

  final Map<AttributeId, int> xpByAttribute;
  final int totalXp;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: AppSpacing.card,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Répartition sur les 6 attributs',
              style: textTheme.titleMedium,
            ),
            AppSpacing.gapSm,
            for (final attr in AttributeId.values) ...[
              _AttributeBarRow(
                code: attr.code,
                xp: xpByAttribute[attr] ?? 0,
                ratio: totalXp == 0
                    ? 0.0
                    : (xpByAttribute[attr] ?? 0) / totalXp,
                textTheme: textTheme,
              ),
              AppSpacing.gapXs,
            ],
          ],
        ),
      ),
    );
  }
}

class _AttributeBarRow extends StatelessWidget {
  const _AttributeBarRow({
    required this.code,
    required this.xp,
    required this.ratio,
    required this.textTheme,
  });

  final String code;
  final int xp;
  final double ratio;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    final pct = (ratio * 100).round();
    return Row(
      children: [
        SizedBox(width: 40, child: Text(code, style: textTheme.labelLarge)),
        Expanded(
          child: LinearProgressIndicator(
            value: ratio.clamp(0.0, 1.0),
            minHeight: AppSpacing.xs,
            borderRadius: AppRadius.buttonBorder,
          ),
        ),
        AppSpacing.gapXs,
        SizedBox(
          width: 84,
          child: Text(
            '$xp XP ($pct%)',
            textAlign: TextAlign.end,
            style: textTheme.labelSmall,
          ),
        ),
      ],
    );
  }
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({required this.entry, required this.textTheme});

  final ValidationTimelineEntry entry;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(entry.title, style: textTheme.bodyMedium),
              Text(
                '${entry.attribute.code} · ${entry.logicalDate}',
                style: textTheme.bodySmall,
              ),
            ],
          ),
        ),
        Text(
          '+${entry.xpCredited} XP',
          style: AppTypography.statSmall.copyWith(
            fontSize: 14,
            color: AppColors.victoryGreen,
          ),
        ),
      ],
    );
  }
}
