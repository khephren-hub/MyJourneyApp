import 'package:flutter/services.dart';

import '../../domain/models/game_rules.dart';

/// Loads the bundled game rules from `assets/config/rules.json`
/// (local asset only — no network).
class GameRulesAssetSource {
  const GameRulesAssetSource({this.bundle});

  static const String assetPath = 'assets/config/rules.json';

  /// Bundle to read from; defaults to [rootBundle].
  final AssetBundle? bundle;

  Future<GameRules> load() async {
    final raw = await (bundle ?? rootBundle).loadString(assetPath);
    return GameRules.fromJsonString(raw);
  }
}
