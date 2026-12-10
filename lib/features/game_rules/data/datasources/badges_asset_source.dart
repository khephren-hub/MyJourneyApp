import 'package:flutter/services.dart';

import '../../domain/models/badge.dart';

/// Loads the bundled badge catalog from `assets/config/badges.json`
/// (local asset only — no network).
class BadgesAssetSource {
  const BadgesAssetSource({this.bundle});

  static const String assetPath = 'assets/config/badges.json';

  /// Bundle to read from; defaults to [rootBundle].
  final AssetBundle? bundle;

  Future<BadgeCatalog> load() async {
    final raw = await (bundle ?? rootBundle).loadString(assetPath);
    return BadgeCatalog.fromJsonString(raw);
  }
}
