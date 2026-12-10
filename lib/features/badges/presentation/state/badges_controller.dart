import 'dart:collection';

import 'package:material_ui/material_ui.dart';

import '../../../../data/repositories/player_state_repository.dart';
import '../../../game_rules/domain/models/archetype.dart';
import '../../../game_rules/domain/models/badge.dart';

/// ViewModel for the Badges screen (50 badges across 5 spheres + unlock reveal
/// modal queue).
class BadgesController extends ChangeNotifier {
  BadgesController({required this.playerStateRepository, required this.badges});

  final PlayerStateRepository playerStateRepository;
  final BadgeCatalog badges;

  ReplayedPlayerState? _playerState;
  ReplayedPlayerState? get playerState => _playerState;

  Set<String> _knownUnlockedIds = {};
  bool _initialized = false;
  final Queue<BadgeDefinition> _pendingReveals = Queue();

  BadgeDefinition? get nextPendingReveal =>
      _pendingReveals.isEmpty ? null : _pendingReveals.first;

  double pointsForSphere(BadgeSphere sphere) =>
      _playerState?.badgeSpherePoints[sphere] ?? 0.0;

  bool isUnlocked(String badgeId) =>
      _playerState?.unlockedBadges.any((b) => b.id == badgeId) ?? false;

  Future<void> load() async {
    final state = await playerStateRepository.replayPlayerState();
    _playerState = state;
    if (state != null) {
      final currentIds = state.unlockedBadges.map((b) => b.id).toSet();
      if (_initialized) {
        for (final badge in state.unlockedBadges) {
          if (!_knownUnlockedIds.contains(badge.id)) {
            _pendingReveals.add(badge);
          }
        }
      }
      _knownUnlockedIds = currentIds;
      _initialized = true;
    }
    notifyListeners();
  }

  /// Removes and returns the next newly unlocked badge to reveal in a modal.
  BadgeDefinition? dequeueReveal() {
    if (_pendingReveals.isEmpty) return null;
    final next = _pendingReveals.removeFirst();
    notifyListeners();
    return next;
  }
}
