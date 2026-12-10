import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myjourney/data/database/app_database.dart';
import 'package:myjourney/data/database/tables.dart';
import 'package:myjourney/features/game_rules/domain/models/archetype.dart';
import 'package:myjourney/features/game_rules/domain/models/badge.dart';
import 'package:myjourney/features/game_rules/domain/models/game_rules.dart';
import 'package:myjourney/features/home/presentation/pages/home_page.dart';
import 'package:myjourney/features/onboarding/presentation/pages/onboarding_flow_page.dart';
import 'package:myjourney/features/onboarding/presentation/state/onboarding_controller.dart';
import 'package:myjourney/main.dart';

void main() {
  late GameRules rules;
  late ArchetypeCatalog catalog;
  late BadgeCatalog badges;
  late AppDatabase db;

  setUpAll(() {
    rules = GameRules.fromJsonString(
      File('assets/config/rules.json').readAsStringSync(),
    );
    catalog = ArchetypeCatalog.fromJsonString(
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

  group('OnboardingController unit rules', () {
    test('enforces 1 to 3 initial quests and persists profile + events + active_quests', () async {
      final controller = OnboardingController(catalog: catalog, database: db);
      addTearDown(controller.dispose);

      controller.chooseDirectSelection();
      expect(controller.step, OnboardingStep.archetypeSelection);

      controller.selectArchetype(ArchetypeId.entrepreneur);
      controller.confirmArchetypeSelection();
      expect(controller.step, OnboardingStep.avatarAndQuests);

      // 0 quests -> cannot complete.
      expect(controller.canCompleteOnboarding, isFalse);

      final quests = catalog.byId(ArchetypeId.entrepreneur).quests;
      controller.toggleInitialQuest(quests[0].id);
      expect(controller.canCompleteOnboarding, isTrue);

      controller.toggleInitialQuest(quests[1].id);
      controller.toggleInitialQuest(quests[2].id);
      // 4th quest is ignored (capped at 3).
      controller.toggleInitialQuest(quests[3].id);
      expect(controller.selectedQuestIds.length, 3);

      controller.updateAvatarLayers(
        outfitLayer: 'outfit_blazer',
        accessoryLayer: 'glasses',
      );

      final ok = await controller.completeOnboarding(
        now: DateTime.utc(2026, 12, 10, 20, 0),
      );
      expect(ok, isTrue);

      final profile = await db.getPlayerProfile();
      expect(profile, isNotNull);
      expect(profile!.archetypeId, 'entrepreneur');
      expect(profile.avatarOutfitLayer, 'outfit_blazer');
      expect(profile.avatarAccessoryLayer, 'glasses');

      final active = await db.getActiveQuests();
      expect(active.length, 3);

      final events = await db.getAllEvents();
      expect(events.where((e) => e.type == EventTypes.avatarCreated).length, 1);
      expect(
        events.where((e) => e.type == EventTypes.questActivated).length,
        3,
      );
    });

    test('personality quiz runs 10 questions and lets user validate or browse all 5', () {
      final controller = OnboardingController(catalog: catalog, database: db);
      addTearDown(controller.dispose);

      controller.startPersonalityQuiz();
      expect(controller.step, OnboardingStep.personalityQuiz);

      for (var i = 0; i < 10; i++) {
        expect(controller.quizIndex, i);
        controller.answerCurrentQuizQuestion(ArchetypeId.sage);
      }
      expect(controller.isQuizCompleted, isTrue);
      expect(controller.quizRecommendation!.recommended, ArchetypeId.sage);

      // Option B: browse all 5 archetypes.
      controller.viewAllArchetypesFromQuiz();
      expect(controller.step, OnboardingStep.archetypeSelection);
      expect(controller.selectedArchetype, ArchetypeId.sage);

      // Going back returns to quiz result, then Option A validates directly.
      controller.goBackFromSelection();
      expect(controller.step, OnboardingStep.personalityQuiz);
      controller.acceptQuizRecommendation();
      expect(controller.step, OnboardingStep.avatarAndQuests);
      expect(controller.selectedArchetype, ArchetypeId.sage);
    });
  });

  group('OnboardingFlowPage & onboarding gate widgets', () {
    testWidgets(
      'shows onboarding when player_profile is empty and skips it once created',
      (tester) async {
        await tester.pumpWidget(
          MyJourneyApp(
            database: db,
            gameRules: rules,
            archetypeCatalog: catalog,
            badgeCatalog: badges,
          ),
        );
        await tester.pumpAndSettle();

        // Step 1: two clear buttons.
        expect(find.byType(OnboardingFlowPage), findsOneWidget);
        expect(find.text('Choisir directement mon archétype'), findsOneWidget);
        expect(
          find.text('Passer le test d\'affinité (10 questions · 1 min)'),
          findsOneWidget,
        );

        // Go to Step 3 (direct selection).
        await tester.tap(find.text('Choisir directement mon archétype'));
        await tester.pumpAndSettle();

        expect(find.textContaining('définitif'), findsOneWidget);
        expect(
          find.textContaining('ne bloque aucun badge ni aucun attribut'),
          findsOneWidget,
        );
        expect(find.text('Athlète'), findsOneWidget);
        expect(find.text('100 % Native'), findsWidgets);

        // Select Athlète and confirm.
        await tester.tap(find.text('Athlète'));
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.text('Confirmer Athlète'),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(find.text('Confirmer Athlète'));
        await tester.pumpAndSettle();

        // Step 4: select 1 quest and complete onboarding.
        final firstQuest = catalog.byId(ArchetypeId.athlete).quests.first.title;
        await tester.scrollUntilVisible(
          find.text(firstQuest),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(find.text(firstQuest));
        await tester.pumpAndSettle();

        await tester.scrollUntilVisible(
          find.text('Créer mon avatar et commencer'),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(find.text('Créer mon avatar et commencer'));
        await tester.pumpAndSettle();

        // Now on HomePage!
        expect(find.byType(HomePage), findsOneWidget);
        expect(find.byType(OnboardingFlowPage), findsNothing);
      },
    );

    testWidgets(
      'skips onboarding on startup when player_profile already exists',
      (tester) async {
        await db.createPlayerProfile(
          archetype: ArchetypeId.student,
          avatarLayers: const AvatarLayersConfig(
            baseLayer: 'body_01',
            hairLayer: 'hair_short',
            outfitLayer: 'outfit_scholar',
          ),
          now: DateTime.utc(2026, 12, 10),
        );

        await tester.pumpWidget(
          MyJourneyApp(
            database: db,
            gameRules: rules,
            archetypeCatalog: catalog,
            badgeCatalog: badges,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(HomePage), findsOneWidget);
        expect(find.byType(OnboardingFlowPage), findsNothing);
      },
    );

    testWidgets(
      'quiz UI displays 10 questions one by one then recommendation actions',
      (tester) async {
        await tester.pumpWidget(
          MyJourneyApp(
            database: db,
            gameRules: rules,
            archetypeCatalog: catalog,
            badgeCatalog: badges,
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(
          find.text('Passer le test d\'affinité (10 questions · 1 min)'),
        );
        await tester.pumpAndSettle();

        for (var i = 0; i < 10; i++) {
          expect(find.text('Question ${i + 1} / 10'), findsOneWidget);
          expect(find.byType(LinearProgressIndicator), findsOneWidget);
          final firstChoice = catalog.personalityQuiz[i].choices.first.label;
          await tester.tap(find.text(firstChoice));
          await tester.pumpAndSettle();
        }

        // Recommendation screen with both actions.
        expect(find.text('Archétype recommandé'), findsOneWidget);
        expect(find.text('Athlète'), findsOneWidget);
        await tester.scrollUntilVisible(
          find.text('Voir et choisir parmi les 5 archétypes'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('Valider cet archétype'), findsOneWidget);
        expect(
          find.text('Voir et choisir parmi les 5 archétypes'),
          findsOneWidget,
        );
      },
    );
  });
}
