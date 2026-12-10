import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../game_rules/domain/models/archetype.dart';
import '../state/onboarding_controller.dart';
import '../widgets/affinity_summary_chips.dart';
import '../widgets/avatar_2d_preview.dart';

/// 4-step offline onboarding flow shown only when `player_profile` is empty.
class OnboardingFlowPage extends StatelessWidget {
  const OnboardingFlowPage({
    super.key,
    required this.controller,
    required this.onCompleted,
  });

  final OnboardingController controller;
  final VoidCallback onCompleted;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final motion = AppMotion.of(context);
        return Scaffold(
          appBar: AppBar(
            title: Text(_titleFor(controller.step)),
            leading: _buildBackButton(),
          ),
          body: SafeArea(
            child: AnimatedSwitcher(
              duration: motion.medium,
              switchInCurve: motion.curve,
              switchOutCurve: motion.curve,
              child: switch (controller.step) {
                OnboardingStep.modeChoice => _ModeChoiceStep(
                  key: const ValueKey('step_mode'),
                  controller: controller,
                ),
                OnboardingStep.personalityQuiz => _PersonalityQuizStep(
                  key: ValueKey(
                    controller.isQuizCompleted
                        ? 'step_quiz_result'
                        : 'step_quiz_${controller.quizIndex}',
                  ),
                  controller: controller,
                ),
                OnboardingStep.archetypeSelection => _ArchetypeSelectionStep(
                  key: const ValueKey('step_selection'),
                  controller: controller,
                ),
                OnboardingStep.avatarAndQuests => _AvatarAndQuestsStep(
                  key: const ValueKey('step_avatar_quests'),
                  controller: controller,
                  onCompleted: onCompleted,
                ),
              },
            ),
          ),
        );
      },
    );
  }

  String _titleFor(OnboardingStep step) => switch (step) {
    OnboardingStep.modeChoice => 'Bienvenue sur MyJourney',
    OnboardingStep.personalityQuiz => 'Test d\'affinité',
    OnboardingStep.archetypeSelection => 'Choisir ton archétype',
    OnboardingStep.avatarAndQuests => 'Ton avatar & premières quêtes',
  };

  Widget? _buildBackButton() => switch (controller.step) {
    OnboardingStep.modeChoice => null,
    OnboardingStep.personalityQuiz => IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: controller.previousQuizQuestion,
    ),
    OnboardingStep.archetypeSelection => IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: controller.goBackFromSelection,
    ),
    OnboardingStep.avatarAndQuests => IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: controller.goBackFromAvatarAndQuests,
    ),
  };
}

// ---------------------------------------------------------------------------
// Step 1: Mode choice
// ---------------------------------------------------------------------------

class _ModeChoiceStep extends StatelessWidget {
  const _ModeChoiceStep({super.key, required this.controller});

  final OnboardingController controller;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return ListView(
      padding: AppSpacing.screen.add(
        const EdgeInsets.symmetric(vertical: AppSpacing.md),
      ),
      children: [
        Text('Choisis ton point de départ', style: textTheme.headlineMedium),
        AppSpacing.gapSm,
        Text(
          'Ton archétype oriente ta progression de badges sur le Cercle '
          'd\'Affinité, 100 % hors ligne sur ton appareil.',
          style: textTheme.bodyLarge?.copyWith(color: AppColors.textMuted),
        ),
        AppSpacing.gapLg,
        FilledButton(
          onPressed: controller.startPersonalityQuiz,
          child: const Text(
            'Passer le test d\'affinité (10 questions · 1 min)',
          ),
        ),
        AppSpacing.gapSm,
        OutlinedButton(
          onPressed: controller.chooseDirectSelection,
          child: const Text('Choisir directement mon archétype'),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Step 2: Optional 10-question personality quiz + recommendation result
// ---------------------------------------------------------------------------

class _PersonalityQuizStep extends StatelessWidget {
  const _PersonalityQuizStep({super.key, required this.controller});

  final OnboardingController controller;

  @override
  Widget build(BuildContext context) {
    if (controller.isQuizCompleted) {
      return _QuizResultView(controller: controller);
    }

    final textTheme = Theme.of(context).textTheme;
    final question = controller.currentQuestion;
    final progress = (controller.quizIndex + 1) / controller.totalQuizQuestions;

    return ListView(
      padding: AppSpacing.screen.add(
        const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      ),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Question ${controller.quizIndex + 1} / ${controller.totalQuizQuestions}',
              style: AppTypography.statSmall.copyWith(
                color: AppColors.electricBlue,
              ),
            ),
            Text(
              '${(progress * 100).round()} %',
              style: AppTypography.statSmall,
            ),
          ],
        ),
        AppSpacing.gapXs,
        LinearProgressIndicator(
          value: progress,
          minHeight: AppSpacing.xs,
          borderRadius: AppRadius.buttonBorder,
        ),
        AppSpacing.gapMd,
        Text(question.prompt, style: textTheme.titleLarge),
        AppSpacing.gapMd,
        for (final choice in question.choices) ...[
          Card(
            child: InkWell(
              onTap: () =>
                  controller.answerCurrentQuizQuestion(choice.archetype),
              borderRadius: AppRadius.cardBorder,
              child: Padding(
                padding: AppSpacing.card,
                child: Row(
                  children: [
                    Expanded(
                      child: Text(choice.label, style: textTheme.bodyLarge),
                    ),
                    AppSpacing.gapXs,
                    const Icon(Icons.chevron_right, color: AppColors.textMuted),
                  ],
                ),
              ),
            ),
          ),
          AppSpacing.gapXs,
        ],
      ],
    );
  }
}

class _QuizResultView extends StatelessWidget {
  const _QuizResultView({required this.controller});

  final OnboardingController controller;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final recommendation = controller.quizRecommendation!;
    final archetype = controller.catalog.byId(recommendation.recommended);

    return ListView(
      padding: AppSpacing.screen.add(
        const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      ),
      children: [
        Text('Archétype recommandé', style: textTheme.labelLarge),
        AppSpacing.gapXs,
        Text(archetype.name, style: textTheme.headlineLarge),
        AppSpacing.gapXs,
        Text(
          archetype.orientation,
          style: textTheme.bodyMedium?.copyWith(color: AppColors.textMuted),
        ),
        AppSpacing.gapMd,
        Card(
          child: Padding(
            padding: AppSpacing.card,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Positionnement sur le Cercle d\'Affinité',
                  style: textTheme.titleMedium,
                ),
                AppSpacing.gapSm,
                AffinitySummaryChips(archetype: archetype),
              ],
            ),
          ),
        ),
        AppSpacing.gapSm,
        const _DefinitiveNoticeCard(),
        AppSpacing.gapMd,
        FilledButton(
          onPressed: controller.acceptQuizRecommendation,
          child: const Text('Valider cet archétype'),
        ),
        AppSpacing.gapSm,
        OutlinedButton(
          onPressed: controller.viewAllArchetypesFromQuiz,
          child: const Text('Voir et choisir parmi les 5 archétypes'),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Step 3: All 5 archetypes selection & definitive confirmation
// ---------------------------------------------------------------------------

class _ArchetypeSelectionStep extends StatelessWidget {
  const _ArchetypeSelectionStep({super.key, required this.controller});

  final OnboardingController controller;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final recommended = controller.quizRecommendation?.recommended;

    return ListView(
      padding: AppSpacing.screen.add(
        const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      ),
      children: [
        const _DefinitiveNoticeCard(),
        AppSpacing.gapSm,
        for (final archetype in controller.catalog.archetypes) ...[
          _ArchetypeCard(
            archetype: archetype,
            isSelected: controller.selectedArchetype == archetype.id,
            isRecommended: recommended == archetype.id,
            onTap: () => controller.selectArchetype(archetype.id),
          ),
          AppSpacing.gapSm,
        ],
        AppSpacing.gapXs,
        FilledButton(
          onPressed: controller.selectedArchetype == null
              ? null
              : controller.confirmArchetypeSelection,
          child: Text(
            controller.selectedArchetype == null
                ? 'Sélectionne un archétype'
                : 'Confirmer ${controller.catalog.byId(controller.selectedArchetype!).name}',
            style: textTheme.labelLarge,
          ),
        ),
      ],
    );
  }
}

class _ArchetypeCard extends StatelessWidget {
  const _ArchetypeCard({
    required this.archetype,
    required this.isSelected,
    required this.isRecommended,
    required this.onTap,
  });

  final Archetype archetype;
  final bool isSelected;
  final bool isRecommended;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.cardBorder,
        side: BorderSide(
          color: isSelected ? AppColors.performanceOrange : AppColors.outline,
          width: isSelected ? 2 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.cardBorder,
        child: Padding(
          padding: AppSpacing.card,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(archetype.name, style: textTheme.titleLarge),
                  ),
                  if (isRecommended)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xs,
                        vertical: AppSpacing.xxs,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.electricBlue.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(AppRadius.chip),
                      ),
                      child: Text(
                        'Recommandé',
                        style: textTheme.labelSmall?.copyWith(
                          color: AppColors.electricBlue,
                        ),
                      ),
                    ),
                  if (isSelected) ...[
                    AppSpacing.gapXs,
                    const Icon(
                      Icons.check_circle,
                      color: AppColors.victoryGreen,
                    ),
                  ],
                ],
              ),
              AppSpacing.gapXs,
              Text(archetype.orientation, style: textTheme.bodySmall),
              AppSpacing.gapSm,
              AffinitySummaryChips(archetype: archetype),
            ],
          ),
        ),
      ),
    );
  }
}

class _DefinitiveNoticeCard extends StatelessWidget {
  const _DefinitiveNoticeCard();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      color: AppColors.surfaceRaised,
      child: Padding(
        padding: AppSpacing.card,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.info_outline, color: AppColors.electricBlue),
            AppSpacing.gapSm,
            Expanded(
              child: Text(
                'Ton archétype est définitif une fois ton avatar créé, mais il '
                'ne bloque aucun badge ni aucun attribut : les 50 badges et '
                'les 6 attributs restent 100 % accessibles.',
                style: textTheme.bodyMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Step 4: 2D avatar layers customization & 1–3 initial quests
// ---------------------------------------------------------------------------

class _AvatarAndQuestsStep extends StatelessWidget {
  const _AvatarAndQuestsStep({
    super.key,
    required this.controller,
    required this.onCompleted,
  });

  final OnboardingController controller;
  final VoidCallback onCompleted;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final archetype = controller.catalog.byId(controller.selectedArchetype!);
    final layers = controller.avatarLayers;
    final selectedCount = controller.selectedQuestIds.length;

    return ListView(
      padding: AppSpacing.screen.add(
        const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      ),
      children: [
        Center(child: Avatar2DPreview(layers: layers)),
        AppSpacing.gapMd,
        Text('Personnalise ton avatar 2D', style: textTheme.titleLarge),
        AppSpacing.gapSm,
        _layerSelector(
          context,
          title: 'Silhouette',
          options: AvatarLayerPresets.bases,
          selected: layers.baseLayer,
          onSelect: (id) => controller.updateAvatarLayers(baseLayer: id),
        ),
        _layerSelector(
          context,
          title: 'Cheveux',
          options: AvatarLayerPresets.hairs,
          selected: layers.hairLayer,
          onSelect: (id) => controller.updateAvatarLayers(hairLayer: id),
        ),
        _layerSelector(
          context,
          title: 'Tenue',
          options: AvatarLayerPresets.outfits,
          selected: layers.outfitLayer,
          onSelect: (id) => controller.updateAvatarLayers(outfitLayer: id),
        ),
        _layerSelector(
          context,
          title: 'Accessoire',
          options: AvatarLayerPresets.accessories,
          selected: layers.accessoryLayer,
          onSelect: (id) => controller.updateAvatarLayers(accessoryLayer: id),
        ),
        _layerSelector(
          context,
          title: 'Fond',
          options: AvatarLayerPresets.backgrounds,
          selected: layers.backgroundLayer,
          onSelect: (id) => controller.updateAvatarLayers(backgroundLayer: id),
        ),
        AppSpacing.gapMd,
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'Choisis 1 à 3 quêtes initiales',
                style: textTheme.titleLarge,
              ),
            ),
            Text(
              '$selectedCount / ${OnboardingController.maxInitialQuests}',
              style: AppTypography.statSmall.copyWith(
                color: selectedCount >= OnboardingController.minInitialQuests
                    ? AppColors.victoryGreen
                    : AppColors.textMuted,
              ),
            ),
          ],
        ),
        AppSpacing.gapSm,
        for (final quest in archetype.quests) ...[
          _InitialQuestTile(
            quest: quest,
            selected: controller.selectedQuestIds.contains(quest.id),
            enabled:
                controller.selectedQuestIds.contains(quest.id) ||
                selectedCount < OnboardingController.maxInitialQuests,
            onTap: () => controller.toggleInitialQuest(quest.id),
          ),
          AppSpacing.gapXs,
        ],
        AppSpacing.gapMd,
        FilledButton(
          onPressed: controller.canCompleteOnboarding
              ? () async {
                  final ok = await controller.completeOnboarding();
                  if (ok) onCompleted();
                }
              : null,
          child: const Text('Créer mon avatar et commencer'),
        ),
      ],
    );
  }

  Widget _layerSelector(
    BuildContext context, {
    required String title,
    required List<(String id, String label)> options,
    required String selected,
    required ValueChanged<String> onSelect,
  }) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: textTheme.labelLarge),
          AppSpacing.gapXs,
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final (id, label) in options)
                ChoiceChip(
                  label: Text(label),
                  selected: selected == id,
                  onSelected: (_) => onSelect(id),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InitialQuestTile extends StatelessWidget {
  const _InitialQuestTile({
    required this.quest,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final NativeQuestTemplate quest;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  String get _cadenceLabel => switch (quest.cadence) {
    QuestCadence.daily => 'Quotidienne',
    QuestCadence.weekly => 'Hebdomadaire',
    QuestCadence.monthly => 'Mensuelle',
  };

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.cardBorder,
        side: BorderSide(
          color: selected ? AppColors.victoryGreen : AppColors.outline,
          width: selected ? 1.5 : 1,
        ),
      ),
      child: CheckboxListTile(
        value: selected,
        onChanged: enabled ? (_) => onTap() : null,
        title: Text(quest.title, style: textTheme.bodyMedium),
        subtitle: Text(
          '${quest.attribute.code} · $_cadenceLabel',
          style: textTheme.bodySmall,
        ),
        controlAffinity: ListTileControlAffinity.leading,
      ),
    );
  }
}
