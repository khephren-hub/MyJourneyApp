import 'package:flutter/services.dart';

import '../../domain/models/archetype.dart';

/// Loads the bundled archetype catalog from `assets/config/archetypes.json`
/// (local asset only — no network).
class ArchetypesAssetSource {
  const ArchetypesAssetSource({this.bundle});

  static const String assetPath = 'assets/config/archetypes.json';

  /// Bundle to read from; defaults to [rootBundle].
  final AssetBundle? bundle;

  Future<ArchetypeCatalog> load() async {
    final raw = await (bundle ?? rootBundle).loadString(assetPath);
    return ArchetypeCatalog.fromJsonString(raw);
  }
}
