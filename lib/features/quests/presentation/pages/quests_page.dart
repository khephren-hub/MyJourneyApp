import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../data/database/app_database.dart';
import '../../../game_rules/domain/models/archetype.dart';
import '../../../game_rules/domain/models/game_rules.dart';
import '../state/quests_controller.dart';

/// Quests screen: Daily / Weekly / Monthly tabs, full 90-quest filterable
/// catalog, and custom quest creation form (capped at Easy/Medium, max 6 active).
class QuestsPage extends StatelessWidget {
  const QuestsPage({super.key, required this.controller});

  final QuestsController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => DefaultTabController(
        length: 4,
        child: Scaffold(
          appBar: AppBar(
            title: const Text('Quêtes'),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: AppSpacing.sm),
                child: Center(
                  child: Text(
                    '${controller.activeQuestCount} / ${controller.maxActiveQuests}',
                    style: AppTypography.statSmall.copyWith(
                      color: AppColors.electricBlue,
                    ),
                  ),
                ),
              ),
            ],
            bottom: const TabBar(
              isScrollable: true,
              tabs: [
                Tab(text: 'Quotidiennes'),
                Tab(text: 'Hebdomadaires'),
                Tab(text: 'Mensuelles'),
                Tab(text: 'Catalogue (90)'),
              ],
            ),
          ),
          body: TabBarView(
            children: [
              _ActiveCadenceTab(
                controller: controller,
                cadence: QuestCadence.daily,
              ),
              _ActiveCadenceTab(
                controller: controller,
                cadence: QuestCadence.weekly,
              ),
              _ActiveCadenceTab(
                controller: controller,
                cadence: QuestCadence.monthly,
              ),
              _CatalogTab(controller: controller),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: controller.canCreateCustomQuest
                ? () => _openCustomQuestDialog(context)
                : null,
            icon: const Icon(Icons.add),
            label: Text(
              'Quête perso (${controller.activeCustomQuestCount}/${controller.maxActiveCustomQuests})',
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openCustomQuestDialog(BuildContext context) async {
    await showDialog<void>(
      context: context,
      builder: (_) => _CustomQuestDialog(controller: controller),
    );
  }
}

class _ActiveCadenceTab extends StatelessWidget {
  const _ActiveCadenceTab({required this.controller, required this.cadence});

  final QuestsController controller;
  final QuestCadence cadence;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final items = controller.activeForCadence(cadence);

    if (items.isEmpty) {
      return Center(
        child: Padding(
          padding: AppSpacing.screen,
          child: Text(
            'Aucune quête active dans cet onglet. '
            'Explore le Catalogue (90) ou crée une quête personnalisée.',
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(color: AppColors.textMuted),
          ),
        ),
      );
    }

    return ListView.separated(
      padding: AppSpacing.screen.add(
        const EdgeInsets.fromLTRB(0, AppSpacing.sm, 0, AppSpacing.xxl * 2),
      ),
      itemCount: items.length,
      separatorBuilder: (_, _) => AppSpacing.gapXs,
      itemBuilder: (context, index) {
        final row = items[index];
        return _ActiveQuestCard(
          row: row,
          title: controller.titleFor(row),
          xp: controller.rules.xpFor(XpDifficulty.fromCode(row.difficulty)),
          onDeactivate: () => controller.deactivateQuest(row),
        );
      },
    );
  }
}

class _ActiveQuestCard extends StatelessWidget {
  const _ActiveQuestCard({
    required this.row,
    required this.title,
    required this.xp,
    required this.onDeactivate,
  });

  final ActiveQuestRow row;
  final String title;
  final int xp;
  final VoidCallback onDeactivate;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      child: ListTile(
        title: Text(title, style: textTheme.bodyLarge),
        subtitle: Text(
          '${row.attribute} · +$xp XP · ${row.source == 'custom' ? 'Personnalisée' : 'Catalogue'}',
          style: textTheme.bodySmall,
        ),
        trailing: IconButton(
          tooltip: 'Désactiver',
          icon: const Icon(Icons.close, color: AppColors.textMuted),
          onPressed: onDeactivate,
        ),
      ),
    );
  }
}

class _CatalogTab extends StatelessWidget {
  const _CatalogTab({required this.controller});

  final QuestsController controller;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final filtered = controller.filteredCatalog;
    final activeIds = controller.activeQuestIds;

    return ListView(
      padding: AppSpacing.screen.add(
        const EdgeInsets.fromLTRB(0, AppSpacing.sm, 0, AppSpacing.xxl * 2),
      ),
      children: [
        Text('Filtrer par attribut', style: textTheme.labelLarge),
        AppSpacing.gapXs,
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            ChoiceChip(
              label: const Text('Tous'),
              selected: controller.attributeFilter == null,
              onSelected: (_) => controller.setAttributeFilter(null),
            ),
            for (final attr in AttributeId.values)
              ChoiceChip(
                label: Text(attr.code),
                selected: controller.attributeFilter == attr,
                onSelected: (_) => controller.setAttributeFilter(attr),
              ),
          ],
        ),
        AppSpacing.gapSm,
        Text('Filtrer par archétype', style: textTheme.labelLarge),
        AppSpacing.gapXs,
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            ChoiceChip(
              label: const Text('Tous'),
              selected: controller.archetypeFilter == null,
              onSelected: (_) => controller.setArchetypeFilter(null),
            ),
            for (final arch in controller.archetypes.archetypes)
              ChoiceChip(
                label: Text(arch.name),
                selected: controller.archetypeFilter == arch.id,
                onSelected: (_) => controller.setArchetypeFilter(arch.id),
              ),
          ],
        ),
        AppSpacing.gapSm,
        Text('${filtered.length} quêtes', style: textTheme.bodySmall),
        AppSpacing.gapXs,
        for (final (arch, quest) in filtered) ...[
          Card(
            child: ListTile(
              title: Text(quest.title, style: textTheme.bodyMedium),
              subtitle: Text(
                '${arch.name} · ${quest.attribute.code} · '
                '${_cadenceLabel(quest.cadence)} · '
                '+${controller.rules.xpFor(quest.difficulty)} XP',
                style: textTheme.bodySmall,
              ),
              trailing: activeIds.contains(quest.id)
                  ? OutlinedButton(
                      onPressed: () => controller.toggleNativeQuest(quest),
                      child: const Text('Active'),
                    )
                  : FilledButton(
                      onPressed: controller.canActivateMoreQuests
                          ? () => controller.toggleNativeQuest(quest)
                          : null,
                      child: const Text('Activer'),
                    ),
            ),
          ),
          AppSpacing.gapXs,
        ],
      ],
    );
  }

  String _cadenceLabel(QuestCadence cadence) => switch (cadence) {
    QuestCadence.daily => 'Quotidienne',
    QuestCadence.weekly => 'Hebdomadaire',
    QuestCadence.monthly => 'Mensuelle',
  };
}

class _CustomQuestDialog extends StatefulWidget {
  const _CustomQuestDialog({required this.controller});

  final QuestsController controller;

  @override
  State<_CustomQuestDialog> createState() => _CustomQuestDialogState();
}

class _CustomQuestDialogState extends State<_CustomQuestDialog> {
  final _titleController = TextEditingController();
  AttributeId _attribute = AttributeId.vig;
  XpDifficulty _difficulty = XpDifficulty.easy;
  QuestCadence _frequency = QuestCadence.daily;
  String? _error;

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final err = await widget.controller.createCustomQuest(
      title: _titleController.text,
      attribute: _attribute,
      difficulty: _difficulty,
      frequency: _frequency,
    );
    if (!mounted) return;
    if (err != null) {
      setState(() => _error = err);
      return;
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return AlertDialog(
      title: const Text('Nouvelle quête personnalisée'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _titleController,
              maxLength: 60,
              decoration: const InputDecoration(
                labelText: 'Titre (3 à 60 caractères)',
              ),
            ),
            AppSpacing.gapSm,
            Text('Attribut', style: textTheme.labelLarge),
            AppSpacing.gapXs,
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                for (final attr in AttributeId.values)
                  ChoiceChip(
                    label: Text(attr.code),
                    selected: _attribute == attr,
                    onSelected: (_) => setState(() => _attribute = attr),
                  ),
              ],
            ),
            AppSpacing.gapSm,
            Text('Difficulté (Facile ou Moyenne)', style: textTheme.labelLarge),
            AppSpacing.gapXs,
            Wrap(
              spacing: AppSpacing.xs,
              children: [
                ChoiceChip(
                  label: const Text('Facile (10 XP)'),
                  selected: _difficulty == XpDifficulty.easy,
                  onSelected: (_) =>
                      setState(() => _difficulty = XpDifficulty.easy),
                ),
                ChoiceChip(
                  label: const Text('Moyenne (20 XP)'),
                  selected: _difficulty == XpDifficulty.medium,
                  onSelected: (_) =>
                      setState(() => _difficulty = XpDifficulty.medium),
                ),
              ],
            ),
            AppSpacing.gapSm,
            Text('Fréquence', style: textTheme.labelLarge),
            AppSpacing.gapXs,
            Wrap(
              spacing: AppSpacing.xs,
              children: [
                ChoiceChip(
                  label: const Text('Quotidienne'),
                  selected: _frequency == QuestCadence.daily,
                  onSelected: (_) =>
                      setState(() => _frequency = QuestCadence.daily),
                ),
                ChoiceChip(
                  label: const Text('Hebdomadaire'),
                  selected: _frequency == QuestCadence.weekly,
                  onSelected: (_) =>
                      setState(() => _frequency = QuestCadence.weekly),
                ),
              ],
            ),
            if (_error != null) ...[
              AppSpacing.gapSm,
              Text(
                _error!,
                style: textTheme.bodySmall?.copyWith(color: AppColors.error),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Annuler'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Créer')),
      ],
    );
  }
}
