import 'rules_json.dart';

/// The 6 exclusive attributes. Every quest belongs to exactly one of them.
///
/// [code] is the stable identifier persisted in storage and in the `events`
/// log: never rename it.
enum AttributeId {
  vig('VIG'),
  nut('NUT'),
  rec('REC'),
  sav('SAV'),
  str('STR'),
  ser('SER');

  const AttributeId(this.code);

  final String code;

  static AttributeId fromCode(String code) => values.firstWhere(
    (a) => a.code == code,
    orElse: () => throw RulesFormatException('Unknown attribute "$code".'),
  );
}

/// An attribute and its display name (e.g. `VIG` → "Vigueur").
final class Attribute {
  const Attribute({required this.id, required this.name});

  factory Attribute.fromJson(JsonObject json) => Attribute(
    id: AttributeId.fromCode(json.string('id')),
    name: json.string('name'),
  );

  final AttributeId id;
  final String name;

  String get code => id.code;

  @override
  bool operator ==(Object other) =>
      other is Attribute && other.id == id && other.name == name;

  @override
  int get hashCode => Object.hash(id, name);

  @override
  String toString() => 'Attribute(${id.code}, $name)';
}
