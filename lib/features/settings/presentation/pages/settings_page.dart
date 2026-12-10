import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../data/repositories/data_portability_repository.dart';
import '../../../../data/services/export/export_service.dart';
import '../state/daily_reminder_coordinator.dart';

/// Settings screen:
/// - « Rappel quotidien » toggle (off by default, 19:00 default, neutral copy;
///   disabled with explanatory notice on Web)
/// - « Réduire les animations » accessibility toggle
/// - « Exporter mes données (JSON) » (cross-platform IO share / Web Blob download)
/// - « Effacer toutes mes données » (GDPR wipe back to onboarding)
class SettingsPage extends StatelessWidget {
  const SettingsPage({
    super.key,
    required this.reminderCoordinator,
    required this.portabilityRepository,
    required this.onDataWiped,
    this.exportService,
  });

  final DailyReminderCoordinator reminderCoordinator;
  final DataPortabilityRepository portabilityRepository;
  final VoidCallback onDataWiped;
  final ExportService? exportService;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Paramètres')),
      body: ListView(
        padding: AppSpacing.screen.add(
          const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        ),
        children: [
          // 1. Daily reminder section
          ListenableBuilder(
            listenable: reminderCoordinator,
            builder: (context, _) {
              final supported = reminderCoordinator.isSupportedOnPlatform;
              return Card(
                child: Padding(
                  padding: AppSpacing.card,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Notifications locales',
                        style: textTheme.titleMedium,
                      ),
                      AppSpacing.gapXs,
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Rappel quotidien'),
                        subtitle: Text(
                          supported
                              ? DailyReminderCoordinator.fixedNeutralBody
                              : DailyReminderCoordinator.webUnsupportedMessage,
                        ),
                        value: supported && reminderCoordinator.enabled,
                        onChanged: supported
                            ? (value) async {
                                final ok = await reminderCoordinator.setEnabled(
                                  value,
                                );
                                if (value && !ok && context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Permission de notification refusée.',
                                      ),
                                    ),
                                  );
                                }
                              }
                            : null,
                      ),
                      if (supported)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Heure du rappel'),
                          trailing: Text(
                            reminderCoordinator.formattedTime,
                            style: AppTypography.statSmall.copyWith(
                              color: AppColors.electricBlue,
                            ),
                          ),
                          onTap: () async {
                            final picked = await showTimePicker(
                              context: context,
                              initialTime: TimeOfDay(
                                hour: reminderCoordinator.hour,
                                minute: reminderCoordinator.minute,
                              ),
                            );
                            if (picked != null) {
                              await reminderCoordinator.setTime(
                                hour: picked.hour,
                                minute: picked.minute,
                              );
                            }
                          },
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
          AppSpacing.gapSm,

          // 2. Accessibility section
          Card(
            child: Padding(
              padding: AppSpacing.card,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Accessibilité', style: textTheme.titleMedium),
                  AppSpacing.gapXs,
                  ValueListenableBuilder<bool>(
                    valueListenable: AppAccessibility.reduceAnimations,
                    builder: (context, reduce, _) => SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Réduire les animations'),
                      value: reduce,
                      onChanged: (value) =>
                          AppAccessibility.reduceAnimations.value = value,
                    ),
                  ),
                ],
              ),
            ),
          ),
          AppSpacing.gapSm,

          // 3. GDPR Data portability & full erasure
          Card(
            child: Padding(
              padding: AppSpacing.card,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Mes données (100 % locales)',
                    style: textTheme.titleMedium,
                  ),
                  AppSpacing.gapSm,
                  OutlinedButton.icon(
                    onPressed: () => _exportJson(context),
                    icon: const Icon(Icons.download_outlined),
                    label: const Text('Exporter mes données (JSON)'),
                  ),
                  AppSpacing.gapSm,
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.error,
                      foregroundColor: AppColors.midnightNavy,
                    ),
                    onPressed: () => _confirmWipe(context),
                    icon: const Icon(Icons.delete_forever_outlined),
                    label: const Text('Effacer toutes mes données'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _exportJson(BuildContext context) async {
    final jsonText = await portabilityRepository.exportDataToJson();
    final exporter = exportService ?? createExportService();
    await exporter.exportJson(
      jsonText,
      fileName: ExportService.defaultFileName,
    );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Export prêt (${ExportService.defaultFileName}).'),
      ),
    );
  }

  Future<void> _confirmWipe(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Effacer toutes mes données ?'),
        content: const Text(
          'Cette action supprime définitivement ton profil, ton journal '
          'd\'événements, tes quêtes personnalisées et annule les rappels '
          'locaux pour revenir à l\'onboarding.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: AppColors.midnightNavy,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Effacer définitivement'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    await portabilityRepository.wipeAllData();
    reminderCoordinator.resetOnWipe();
    if (context.mounted) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
    onDataWiped();
  }
}
