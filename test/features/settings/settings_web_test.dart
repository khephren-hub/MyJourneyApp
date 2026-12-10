import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myjourney/core/theme/app_theme.dart';
import 'package:myjourney/data/database/app_database.dart';
import 'package:myjourney/data/repositories/data_portability_repository.dart';
import 'package:myjourney/data/repositories/local_notification_scheduler.dart';
import 'package:myjourney/data/repositories/player_state_repository.dart';
import 'package:myjourney/data/services/export/export_service.dart';
import 'package:myjourney/features/game_rules/domain/models/archetype.dart';
import 'package:myjourney/features/game_rules/domain/models/badge.dart';
import 'package:myjourney/features/game_rules/domain/models/game_rules.dart';
import 'package:myjourney/features/settings/presentation/pages/settings_page.dart';
import 'package:myjourney/features/settings/presentation/state/daily_reminder_coordinator.dart';

final class _FakeExportService implements ExportService {
  String? lastContent;
  String? lastFileName;

  @override
  Future<void> exportJson(
    String jsonContent, {
    String fileName = ExportService.defaultFileName,
  }) async {
    lastContent = jsonContent;
    lastFileName = fileName;
  }
}

void main() {
  late GameRules rules;
  late ArchetypeCatalog archetypes;
  late BadgeCatalog badges;
  late AppDatabase db;

  setUpAll(() {
    rules = GameRules.fromJsonString(
      File('assets/config/rules.json').readAsStringSync(),
    );
    archetypes = ArchetypeCatalog.fromJsonString(
      File('assets/config/archetypes.json').readAsStringSync(),
    );
    badges = BadgeCatalog.fromJsonString(
      File('assets/config/badges.json').readAsStringSync(),
    );
  });

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  testWidgets(
    'disables daily reminder on Web with exact message and exports via ExportService',
    (tester) async {
      final stateRepo = PlayerStateRepository(
        database: db,
        rules: rules,
        archetypes: archetypes,
        badges: badges,
      );
      final portability = DataPortabilityRepository(
        database: db,
        playerStateRepository: stateRepo,
      );
      final webReminder = DailyReminderCoordinator(
        database: db,
        scheduler: const NoOpLocalNotificationScheduler(),
        isWebOverride: true,
      );
      addTearDown(webReminder.dispose);
      final exporter = _FakeExportService();

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark(),
          home: SettingsPage(
            reminderCoordinator: webReminder,
            portabilityRepository: portability,
            onDataWiped: () {},
            exportService: exporter,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Les rappels quotidiens automatiques sont disponibles uniquement sur '
          'la version mobile installée (Android / iOS).',
        ),
        findsOneWidget,
      );

      final reminderSwitch = tester.widget<SwitchListTile>(
        find.widgetWithText(SwitchListTile, 'Rappel quotidien'),
      );
      expect(reminderSwitch.onChanged, isNull);
      expect(reminderSwitch.value, isFalse);

      // Export invokes ExportService with `myjourney_export.json`.
      await tester.scrollUntilVisible(
        find.text('Exporter mes données (JSON)'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Exporter mes données (JSON)'));
      await tester.pumpAndSettle();

      expect(exporter.lastFileName, 'myjourney_export.json');
      expect(exporter.lastContent, contains('"schemaVersion": 1'));
    },
  );
}
