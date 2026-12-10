import 'package:material_ui/material_ui.dart';

import '../../../../data/database/app_database.dart';
import '../../../../data/database/tables.dart';
import '../../../game_rules/domain/models/archetype.dart';
import '../widgets/avatar_2d_preview.dart';

/// The 4 steps of the onboarding flow.
enum OnboardingStep {
  modeChoice,
  personalityQuiz,
  archetypeSelection,
  avatarAndQuests,
}

/// ViewModel driving the 4-step onboarding flow.
///
/// Persists the player's permanent archetype, 2D avatar layers and 1–3 initial
/// quests into [AppDatabase] upon completion.
class OnboardingController extends ChangeNotifier {
  OnboardingController({required this.catalog, required this.database});

  static const int minInitialQuests = 1;
  static const int maxInitialQuests = 3;

  final ArchetypeCatalog catalog;
  final AppDatabase database;

  OnboardingStep _step = OnboardingStep.modeChoice;
  OnboardingStep get step => _step;

  // Step 2: Optional 10-question personality quiz.
  int _quizIndex = 0;
  int get quizIndex => _quizIndex;
  final Map<String, ArchetypeId> _quizAnswers = {};
  QuizRecommendation? _quizRecommendation;
  QuizRecommendation? get quizRecommendation => _quizRecommendation;

  bool get isQuizCompleted => _quizRecommendation != null;
  int get totalQuizQuestions => catalog.personalityQuiz.length;
  PersonalityQuizQuestion get currentQuestion =>
      catalog.personalityQuiz[_quizIndex];

  // Step 3: Archetype selection & definitive confirmation.
  ArchetypeId? _selectedArchetype;
  ArchetypeId? get selectedArchetype => _selectedArchetype;

  // Step 4: 2D avatar customization & 1–3 initial quests.
  AvatarLayersConfig _avatarLayers = AvatarLayerPresets.defaultConfig;
  AvatarLayersConfig get avatarLayers => _avatarLayers;

  final Set<String> _selectedQuestIds = {};
  Set<String> get selectedQuestIds => Set.unmodifiable(_selectedQuestIds);

  bool _isSubmitting = false;
  bool get isSubmitting => _isSubmitting;

  bool get canCompleteOnboarding =>
      !_isSubmitting &&
      _selectedArchetype != null &&
      _selectedQuestIds.length >= minInitialQuests &&
      _selectedQuestIds.length <= maxInitialQuests;

  // ---------------------------------------------------------------------------
  // Navigation & actions
  // ---------------------------------------------------------------------------

  void chooseDirectSelection() {
    _step = OnboardingStep.archetypeSelection;
    notifyListeners();
  }

  void startPersonalityQuiz() {
    _quizIndex = 0;
    _quizAnswers.clear();
    _quizRecommendation = null;
    _step = OnboardingStep.personalityQuiz;
    notifyListeners();
  }

  void answerCurrentQuizQuestion(ArchetypeId archetype) {
    final question = currentQuestion;
    _quizAnswers[question.id] = archetype;
    if (_quizIndex + 1 < totalQuizQuestions) {
      _quizIndex++;
    } else {
      _quizRecommendation = catalog.evaluateQuiz(_quizAnswers);
    }
    notifyListeners();
  }

  void previousQuizQuestion() {
    if (_quizRecommendation != null) {
      _quizRecommendation = null;
      _quizIndex = totalQuizQuestions - 1;
    } else if (_quizIndex > 0) {
      _quizIndex--;
    } else {
      _step = OnboardingStep.modeChoice;
    }
    notifyListeners();
  }

  /// Validates the quiz-recommended archetype and advances to Step 4.
  void acceptQuizRecommendation() {
    final rec = _quizRecommendation;
    if (rec == null) return;
    _selectArchetypeInternal(rec.recommended);
    _step = OnboardingStep.avatarAndQuests;
    notifyListeners();
  }

  /// Opens Step 3 to compare and pick freely among all 5 archetypes.
  void viewAllArchetypesFromQuiz() {
    final rec = _quizRecommendation;
    if (rec != null && _selectedArchetype == null) {
      _selectArchetypeInternal(rec.recommended);
    }
    _step = OnboardingStep.archetypeSelection;
    notifyListeners();
  }

  void selectArchetype(ArchetypeId id) {
    _selectArchetypeInternal(id);
    notifyListeners();
  }

  void _selectArchetypeInternal(ArchetypeId id) {
    if (_selectedArchetype != id) {
      _selectedArchetype = id;
      _selectedQuestIds.clear();
    }
  }

  void confirmArchetypeSelection() {
    if (_selectedArchetype == null) return;
    _step = OnboardingStep.avatarAndQuests;
    notifyListeners();
  }

  void goBackFromSelection() {
    _step = _quizRecommendation != null
        ? OnboardingStep.personalityQuiz
        : OnboardingStep.modeChoice;
    notifyListeners();
  }

  void goBackFromAvatarAndQuests() {
    _step = OnboardingStep.archetypeSelection;
    notifyListeners();
  }

  void updateAvatarLayers({
    String? baseLayer,
    String? hairLayer,
    String? outfitLayer,
    String? accessoryLayer,
    String? backgroundLayer,
  }) {
    _avatarLayers = AvatarLayersConfig(
      baseLayer: baseLayer ?? _avatarLayers.baseLayer,
      hairLayer: hairLayer ?? _avatarLayers.hairLayer,
      outfitLayer: outfitLayer ?? _avatarLayers.outfitLayer,
      accessoryLayer: accessoryLayer ?? _avatarLayers.accessoryLayer,
      auraLayer: _avatarLayers.auraLayer,
      backgroundLayer: backgroundLayer ?? _avatarLayers.backgroundLayer,
    );
    notifyListeners();
  }

  void toggleInitialQuest(String questId) {
    if (_selectedQuestIds.contains(questId)) {
      _selectedQuestIds.remove(questId);
      notifyListeners();
    } else if (_selectedQuestIds.length < maxInitialQuests) {
      _selectedQuestIds.add(questId);
      notifyListeners();
    }
  }

  /// Persists the permanent archetype, 2D avatar layers and 1–3 initial quests.
  Future<bool> completeOnboarding({DateTime? now}) async {
    if (!canCompleteOnboarding) return false;
    final archetypeId = _selectedArchetype!;
    final archetype = catalog.byId(archetypeId);
    final timestamp = (now ?? DateTime.now()).toUtc();
    final logicalDate = _formatLogicalDate(timestamp);

    _isSubmitting = true;
    notifyListeners();

    try {
      await database.createPlayerProfile(
        archetype: archetypeId,
        avatarLayers: _avatarLayers,
        now: timestamp,
      );
      await database.appendEvent(
        type: EventTypes.avatarCreated,
        entityId: archetypeId.code,
        xpCredited: 0,
        logicalDate: logicalDate,
        createdAt: timestamp,
        idemKey: 'avatar_created:${archetypeId.code}',
      );

      final questsById = {for (final q in archetype.quests) q.id: q};
      for (final questId in _selectedQuestIds) {
        final quest = questsById[questId]!;
        await database.upsertActiveQuest(
          questId: quest.id,
          source: QuestSource.native,
          attribute: quest.attribute,
          cadence: quest.cadence,
          difficulty: quest.difficulty,
          serFocus: quest.serFocus,
          activatedAt: timestamp,
        );
        await database.appendEvent(
          type: EventTypes.questActivated,
          entityId: quest.id,
          xpCredited: 0,
          logicalDate: logicalDate,
          createdAt: timestamp,
          idemKey: 'quest_activated:${quest.id}:$logicalDate',
        );
      }
      return true;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  static String _formatLogicalDate(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
}
