/// Thrown when a bundled config asset (`rules.json`, `archetypes.json`) is
/// malformed or violates a domain invariant.
final class RulesFormatException implements Exception {
  const RulesFormatException(this.message);

  final String message;

  @override
  String toString() => 'RulesFormatException: $message';
}

/// Strongly-typed accessors for decoded JSON objects.
extension type const JsonObject(Map<String, Object?> _json) {
  /// Casts [value] to a JSON object or throws [RulesFormatException].
  factory JsonObject.of(Object? value, String context) {
    if (value is Map<String, Object?>) return JsonObject(value);
    throw RulesFormatException('$context: expected an object.');
  }

  T _read<T>(String key) {
    final value = _json[key];
    if (value is T) return value;
    throw RulesFormatException(
      'Field "$key": expected $T, got ${value.runtimeType}.',
    );
  }

  int integer(String key) => _read<int>(key);

  double decimal(String key) {
    final value = _read<num>(key).toDouble();
    if (!value.isFinite) {
      throw RulesFormatException('Field "$key": must be finite.');
    }
    return value;
  }

  String string(String key) => _read<String>(key);

  String? optionalString(String key) {
    final value = _json[key];
    if (value == null) return null;
    if (value is String) return value;
    throw RulesFormatException(
      'Field "$key": expected String?, got ${value.runtimeType}.',
    );
  }

  bool boolean(String key) => _read<bool>(key);

  Iterable<String> get keys => _json.keys;

  JsonObject object(String key) => JsonObject.of(_json[key], 'Field "$key"');

  List<JsonObject> objects(String key) =>
      _read<List<Object?>>(key)
          .map((e) => JsonObject.of(e, 'Item of "$key"'))
          .toList(growable: false);

  List<String> strings(String key) => _read<List<Object?>>(key)
      .map((e) {
        if (e is String) return e;
        throw RulesFormatException(
          'Item of "$key": expected String, got ${e.runtimeType}.',
        );
      })
      .toList(growable: false);

  List<int> integers(String key) => _read<List<Object?>>(key)
      .map((e) {
        if (e is int) return e;
        throw RulesFormatException(
          'Item of "$key": expected int, got ${e.runtimeType}.',
        );
      })
      .toList(growable: false);
}

/// Element-wise list equality (pure Dart, no Flutter dependency).
bool listEquals<T>(List<T> a, List<T> b) {
  if (identical(a, b)) return true;
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

/// Entry-wise map equality (pure Dart, no Flutter dependency).
bool mapEquals<K, V>(Map<K, V> a, Map<K, V> b) {
  if (identical(a, b)) return true;
  if (a.length != b.length) return false;
  for (final entry in a.entries) {
    if (!b.containsKey(entry.key) || b[entry.key] != entry.value) {
      return false;
    }
  }
  return true;
}
