import 'package:material_ui/material_ui.dart';

import 'core/theme/app_theme.dart';
import 'data/database/app_database.dart';
import 'data/repositories/data_portability_repository.dart';
import 'data/repositories/local_notification_scheduler.dart';
import 'data/repositories/player_state_repository.dart';
import 'data/services/flutter_local_notification_scheduler.dart';
import 'features/badges/presentation/pages/badges_page.dart';
import 'features/badges/presentation/state/badges_controller.dart';
import 'features/game_rules/data/datasources/archetypes_asset_source.dart';
import 'features/game_rules/data/datasources/badges_asset_source.dart';
import 'features/game_rules/data/datasources/game_rules_asset_source.dart';
import 'features/game_rules/domain/models/archetype.dart';
import 'features/game_rules/domain/models/badge.dart';
import 'features/game_rules/domain/models/game_rules.dart';
import 'features/home/presentation/pages/home_page.dart';
import 'features/home/presentation/state/home_controller.dart';
import 'features/onboarding/presentation/pages/onboarding_flow_page.dart';
import 'features/onboarding/presentation/state/onboarding_controller.dart';
import 'features/player/presentation/pages/player_page.dart';
import 'features/player/presentation/state/player_controller.dart';
import 'features/progress/presentation/pages/progress_page.dart';
import 'features/progress/presentation/state/progress_controller.dart';
import 'features/quests/presentation/pages/quests_page.dart';
import 'features/quests/presentation/state/quests_controller.dart';
import 'features/settings/presentation/pages/settings_page.dart';
import 'features/settings/presentation/state/daily_reminder_coordinator.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    MyJourneyApp(
      database: AppDatabase(),
      notificationScheduler: FlutterLocalNotificationScheduler(),
    ),
  );
}

class MyJourneyApp extends StatelessWidget {
  const MyJourneyApp({
    super.key,
    this.database,
    this.gameRules,
    this.archetypeCatalog,
    this.badgeCatalog,
    this.notificationScheduler,
    this.clock,
  });

  final AppDatabase? database;
  final GameRules? gameRules;
  final ArchetypeCatalog? archetypeCatalog;
  final BadgeCatalog? badgeCatalog;
  final LocalNotificationScheduler? notificationScheduler;
  final DateTime Function()? clock;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: AppAccessibility.reduceAnimations,
      builder: (context, reduceAnimations, _) => MaterialApp(
        title: 'MyJourney',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dark(reduceAnimations: reduceAnimations),
        themeMode: ThemeMode.dark,
        themeAnimationDuration: reduceAnimations
            ? Duration.zero
            : kThemeAnimationDuration,
        home: database == null
            ? const HomePage()
            : _OnboardingGate(
                database: database!,
                gameRules: gameRules,
                archetypeCatalog: archetypeCatalog,
                badgeCatalog: badgeCatalog,
                notificationScheduler:
                    notificationScheduler ??
                    const NoOpLocalNotificationScheduler(),
                clock: clock,
              ),
      ),
    );
  }
}

/// Shows [OnboardingFlowPage] strictly when `player_profile` is empty;
/// otherwise shows the 5-tab main shell (Home, Quêtes, Joueur, Badges, Progrès)
/// with access to [SettingsPage].
class _OnboardingGate extends StatefulWidget {
  const _OnboardingGate({
    required this.database,
    required this.notificationScheduler,
    this.gameRules,
    this.archetypeCatalog,
    this.badgeCatalog,
    this.clock,
  });

  final AppDatabase database;
  final LocalNotificationScheduler notificationScheduler;
  final GameRules? gameRules;
  final ArchetypeCatalog? archetypeCatalog;
  final BadgeCatalog? badgeCatalog;
  final DateTime Function()? clock;

  @override
  State<_OnboardingGate> createState() => _OnboardingGateState();
}

class _OnboardingGateState extends State<_OnboardingGate> {
  bool _loading = true;
  bool _needsOnboarding = false;
  int _selectedTab = 0;

  OnboardingController? _onboardingController;
  HomeController? _homeController;
  QuestsController? _questsController;
  PlayerController? _playerController;
  BadgesController? _badgesController;
  ProgressController? _progressController;
  DailyReminderCoordinator? _reminderCoordinator;
  DataPortabilityRepository? _portabilityRepository;

  late GameRules _rules;
  late ArchetypeCatalog _archetypes;
  late BadgeCatalog _badges;

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    _rules = widget.gameRules ?? await const GameRulesAssetSource().load();
    _archetypes =
        widget.archetypeCatalog ?? await const ArchetypesAssetSource().load();
    _badges = widget.badgeCatalog ?? await const BadgesAssetSource().load();

    final profile = await widget.database.getPlayerProfile();
    if (!mounted) return;

    if (profile != null) {
      await _initMainShell();
      return;
    }

    _enterOnboarding();
  }

  void _enterOnboarding() {
    _disposeShellControllers();
    setState(() {
      _selectedTab = 0;
      _onboardingController?.dispose();
      _onboardingController = OnboardingController(
        catalog: _archetypes,
        database: widget.database,
      );
      _needsOnboarding = true;
      _loading = false;
    });
  }

  Future<void> _refreshAllTabs() async {
    await Future.wait([
      ?_homeController?.load(),
      ?_questsController?.load(),
      ?_playerController?.load(),
      ?_badgesController?.load(),
      ?_progressController?.load(),
    ]);
  }

  Future<void> _initMainShell() async {
    final stateRepo = PlayerStateRepository(
      database: widget.database,
      rules: _rules,
      archetypes: _archetypes,
      badges: _badges,
    );
    final reminder = DailyReminderCoordinator(
      database: widget.database,
      scheduler: widget.notificationScheduler,
      clock: widget.clock,
    );
    final portability = DataPortabilityRepository(
      database: widget.database,
      playerStateRepository: stateRepo,
      notificationScheduler: widget.notificationScheduler,
    );

    final home = HomeController(
      database: widget.database,
      playerStateRepository: stateRepo,
      rules: _rules,
      archetypes: _archetypes,
      badges: _badges,
      clock: widget.clock,
      onDailyQuestChanged: reminder.reconcile,
    );
    final quests = QuestsController(
      database: widget.database,
      rules: _rules,
      archetypes: _archetypes,
      clock: widget.clock,
      onDataChanged: () {
        _refreshAllTabs();
        reminder.reconcile();
      },
    );
    final player = PlayerController(
      database: widget.database,
      playerStateRepository: stateRepo,
      badges: _badges,
      clock: widget.clock,
      onDataChanged: () => _refreshAllTabs(),
    );
    final badges = BadgesController(
      playerStateRepository: stateRepo,
      badges: _badges,
    );
    final progress = ProgressController(
      database: widget.database,
      playerStateRepository: stateRepo,
      rules: _rules,
      archetypes: _archetypes,
      clock: widget.clock,
    );

    await Future.wait([
      home.load(),
      quests.load(),
      player.load(),
      badges.load(),
      progress.load(),
    ]);

    if (!mounted) {
      home.dispose();
      quests.dispose();
      player.dispose();
      badges.dispose();
      progress.dispose();
      reminder.dispose();
      return;
    }

    _disposeShellControllers();
    setState(() {
      _homeController = home;
      _questsController = quests;
      _playerController = player;
      _badgesController = badges;
      _progressController = progress;
      _reminderCoordinator = reminder;
      _portabilityRepository = portability;
      _needsOnboarding = false;
      _loading = false;
    });
  }

  void _disposeShellControllers() {
    _homeController?.dispose();
    _questsController?.dispose();
    _playerController?.dispose();
    _badgesController?.dispose();
    _progressController?.dispose();
    _reminderCoordinator?.dispose();
    _homeController = null;
    _questsController = null;
    _playerController = null;
    _badgesController = null;
    _progressController = null;
    _reminderCoordinator = null;
    _portabilityRepository = null;
  }

  void _openSettings() {
    final reminder = _reminderCoordinator;
    final portability = _portabilityRepository;
    if (reminder == null || portability == null) return;

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SettingsPage(
          reminderCoordinator: reminder,
          portabilityRepository: portability,
          onDataWiped: _enterOnboarding,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _onboardingController?.dispose();
    _disposeShellControllers();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_needsOnboarding && _onboardingController != null) {
      return OnboardingFlowPage(
        controller: _onboardingController!,
        onCompleted: _initMainShell,
      );
    }

    final pages = [
      HomePage(controller: _homeController, onOpenSettings: _openSettings),
      QuestsPage(controller: _questsController!),
      PlayerPage(controller: _playerController!),
      BadgesPage(controller: _badgesController!),
      ProgressPage(controller: _progressController!),
    ];

    return Scaffold(
      body: pages[_selectedTab],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedTab,
        onDestinationSelected: (index) {
          setState(() => _selectedTab = index);
          _refreshAllTabs();
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.flag_outlined),
            selectedIcon: Icon(Icons.flag),
            label: 'Quêtes',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Joueur',
          ),
          NavigationDestination(
            icon: Icon(Icons.emoji_events_outlined),
            selectedIcon: Icon(Icons.emoji_events),
            label: 'Badges',
          ),
          NavigationDestination(
            icon: Icon(Icons.insights_outlined),
            selectedIcon: Icon(Icons.insights),
            label: 'Progrès',
          ),
        ],
      ),
    );
  }
}
