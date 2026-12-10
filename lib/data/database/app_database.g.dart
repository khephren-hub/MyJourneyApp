// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $PlayerProfilesTable extends PlayerProfiles
    with TableInfo<$PlayerProfilesTable, PlayerProfileRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlayerProfilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    check: () => id.equals(1),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _archetypeIdMeta = const VerificationMeta(
    'archetypeId',
  );
  @override
  late final GeneratedColumn<String> archetypeId = GeneratedColumn<String>(
    'archetype_id',
    aliasedName,
    false,
    check: () => archetypeId.isIn(const [
      'athlete',
      'student',
      'entrepreneur',
      'federator',
      'sage',
    ]),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _avatarBaseLayerMeta = const VerificationMeta(
    'avatarBaseLayer',
  );
  @override
  late final GeneratedColumn<String> avatarBaseLayer = GeneratedColumn<String>(
    'avatar_base_layer',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _avatarHairLayerMeta = const VerificationMeta(
    'avatarHairLayer',
  );
  @override
  late final GeneratedColumn<String> avatarHairLayer = GeneratedColumn<String>(
    'avatar_hair_layer',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _avatarOutfitLayerMeta = const VerificationMeta(
    'avatarOutfitLayer',
  );
  @override
  late final GeneratedColumn<String> avatarOutfitLayer =
      GeneratedColumn<String>(
        'avatar_outfit_layer',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _avatarAccessoryLayerMeta =
      const VerificationMeta('avatarAccessoryLayer');
  @override
  late final GeneratedColumn<String> avatarAccessoryLayer =
      GeneratedColumn<String>(
        'avatar_accessory_layer',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('none'),
      );
  static const VerificationMeta _avatarAuraLayerMeta = const VerificationMeta(
    'avatarAuraLayer',
  );
  @override
  late final GeneratedColumn<String> avatarAuraLayer = GeneratedColumn<String>(
    'avatar_aura_layer',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('none'),
  );
  static const VerificationMeta _avatarBackgroundLayerMeta =
      const VerificationMeta('avatarBackgroundLayer');
  @override
  late final GeneratedColumn<String> avatarBackgroundLayer =
      GeneratedColumn<String>(
        'avatar_background_layer',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('midnight_navy'),
      );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    archetypeId,
    avatarBaseLayer,
    avatarHairLayer,
    avatarOutfitLayer,
    avatarAccessoryLayer,
    avatarAuraLayer,
    avatarBackgroundLayer,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'player_profile';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlayerProfileRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('archetype_id')) {
      context.handle(
        _archetypeIdMeta,
        archetypeId.isAcceptableOrUnknown(
          data['archetype_id']!,
          _archetypeIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_archetypeIdMeta);
    }
    if (data.containsKey('avatar_base_layer')) {
      context.handle(
        _avatarBaseLayerMeta,
        avatarBaseLayer.isAcceptableOrUnknown(
          data['avatar_base_layer']!,
          _avatarBaseLayerMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_avatarBaseLayerMeta);
    }
    if (data.containsKey('avatar_hair_layer')) {
      context.handle(
        _avatarHairLayerMeta,
        avatarHairLayer.isAcceptableOrUnknown(
          data['avatar_hair_layer']!,
          _avatarHairLayerMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_avatarHairLayerMeta);
    }
    if (data.containsKey('avatar_outfit_layer')) {
      context.handle(
        _avatarOutfitLayerMeta,
        avatarOutfitLayer.isAcceptableOrUnknown(
          data['avatar_outfit_layer']!,
          _avatarOutfitLayerMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_avatarOutfitLayerMeta);
    }
    if (data.containsKey('avatar_accessory_layer')) {
      context.handle(
        _avatarAccessoryLayerMeta,
        avatarAccessoryLayer.isAcceptableOrUnknown(
          data['avatar_accessory_layer']!,
          _avatarAccessoryLayerMeta,
        ),
      );
    }
    if (data.containsKey('avatar_aura_layer')) {
      context.handle(
        _avatarAuraLayerMeta,
        avatarAuraLayer.isAcceptableOrUnknown(
          data['avatar_aura_layer']!,
          _avatarAuraLayerMeta,
        ),
      );
    }
    if (data.containsKey('avatar_background_layer')) {
      context.handle(
        _avatarBackgroundLayerMeta,
        avatarBackgroundLayer.isAcceptableOrUnknown(
          data['avatar_background_layer']!,
          _avatarBackgroundLayerMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PlayerProfileRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlayerProfileRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      archetypeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}archetype_id'],
      )!,
      avatarBaseLayer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}avatar_base_layer'],
      )!,
      avatarHairLayer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}avatar_hair_layer'],
      )!,
      avatarOutfitLayer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}avatar_outfit_layer'],
      )!,
      avatarAccessoryLayer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}avatar_accessory_layer'],
      )!,
      avatarAuraLayer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}avatar_aura_layer'],
      )!,
      avatarBackgroundLayer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}avatar_background_layer'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $PlayerProfilesTable createAlias(String alias) {
    return $PlayerProfilesTable(attachedDatabase, alias);
  }
}

class PlayerProfileRow extends DataClass
    implements Insertable<PlayerProfileRow> {
  /// Singleton primary key constrained to `1`.
  final int id;

  /// Fixed archetype ID (`athlete`, `student`, `entrepreneur`, `federator`, `sage`).
  final String archetypeId;

  /// 2D avatar layer configuration (asset/layer IDs, never free user text).
  final String avatarBaseLayer;
  final String avatarHairLayer;
  final String avatarOutfitLayer;
  final String avatarAccessoryLayer;
  final String avatarAuraLayer;
  final String avatarBackgroundLayer;
  final DateTime createdAt;
  final DateTime updatedAt;
  const PlayerProfileRow({
    required this.id,
    required this.archetypeId,
    required this.avatarBaseLayer,
    required this.avatarHairLayer,
    required this.avatarOutfitLayer,
    required this.avatarAccessoryLayer,
    required this.avatarAuraLayer,
    required this.avatarBackgroundLayer,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['archetype_id'] = Variable<String>(archetypeId);
    map['avatar_base_layer'] = Variable<String>(avatarBaseLayer);
    map['avatar_hair_layer'] = Variable<String>(avatarHairLayer);
    map['avatar_outfit_layer'] = Variable<String>(avatarOutfitLayer);
    map['avatar_accessory_layer'] = Variable<String>(avatarAccessoryLayer);
    map['avatar_aura_layer'] = Variable<String>(avatarAuraLayer);
    map['avatar_background_layer'] = Variable<String>(avatarBackgroundLayer);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  PlayerProfilesCompanion toCompanion(bool nullToAbsent) {
    return PlayerProfilesCompanion(
      id: Value(id),
      archetypeId: Value(archetypeId),
      avatarBaseLayer: Value(avatarBaseLayer),
      avatarHairLayer: Value(avatarHairLayer),
      avatarOutfitLayer: Value(avatarOutfitLayer),
      avatarAccessoryLayer: Value(avatarAccessoryLayer),
      avatarAuraLayer: Value(avatarAuraLayer),
      avatarBackgroundLayer: Value(avatarBackgroundLayer),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory PlayerProfileRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlayerProfileRow(
      id: serializer.fromJson<int>(json['id']),
      archetypeId: serializer.fromJson<String>(json['archetypeId']),
      avatarBaseLayer: serializer.fromJson<String>(json['avatarBaseLayer']),
      avatarHairLayer: serializer.fromJson<String>(json['avatarHairLayer']),
      avatarOutfitLayer: serializer.fromJson<String>(json['avatarOutfitLayer']),
      avatarAccessoryLayer: serializer.fromJson<String>(
        json['avatarAccessoryLayer'],
      ),
      avatarAuraLayer: serializer.fromJson<String>(json['avatarAuraLayer']),
      avatarBackgroundLayer: serializer.fromJson<String>(
        json['avatarBackgroundLayer'],
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'archetypeId': serializer.toJson<String>(archetypeId),
      'avatarBaseLayer': serializer.toJson<String>(avatarBaseLayer),
      'avatarHairLayer': serializer.toJson<String>(avatarHairLayer),
      'avatarOutfitLayer': serializer.toJson<String>(avatarOutfitLayer),
      'avatarAccessoryLayer': serializer.toJson<String>(avatarAccessoryLayer),
      'avatarAuraLayer': serializer.toJson<String>(avatarAuraLayer),
      'avatarBackgroundLayer': serializer.toJson<String>(avatarBackgroundLayer),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  PlayerProfileRow copyWith({
    int? id,
    String? archetypeId,
    String? avatarBaseLayer,
    String? avatarHairLayer,
    String? avatarOutfitLayer,
    String? avatarAccessoryLayer,
    String? avatarAuraLayer,
    String? avatarBackgroundLayer,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => PlayerProfileRow(
    id: id ?? this.id,
    archetypeId: archetypeId ?? this.archetypeId,
    avatarBaseLayer: avatarBaseLayer ?? this.avatarBaseLayer,
    avatarHairLayer: avatarHairLayer ?? this.avatarHairLayer,
    avatarOutfitLayer: avatarOutfitLayer ?? this.avatarOutfitLayer,
    avatarAccessoryLayer: avatarAccessoryLayer ?? this.avatarAccessoryLayer,
    avatarAuraLayer: avatarAuraLayer ?? this.avatarAuraLayer,
    avatarBackgroundLayer: avatarBackgroundLayer ?? this.avatarBackgroundLayer,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  PlayerProfileRow copyWithCompanion(PlayerProfilesCompanion data) {
    return PlayerProfileRow(
      id: data.id.present ? data.id.value : this.id,
      archetypeId: data.archetypeId.present
          ? data.archetypeId.value
          : this.archetypeId,
      avatarBaseLayer: data.avatarBaseLayer.present
          ? data.avatarBaseLayer.value
          : this.avatarBaseLayer,
      avatarHairLayer: data.avatarHairLayer.present
          ? data.avatarHairLayer.value
          : this.avatarHairLayer,
      avatarOutfitLayer: data.avatarOutfitLayer.present
          ? data.avatarOutfitLayer.value
          : this.avatarOutfitLayer,
      avatarAccessoryLayer: data.avatarAccessoryLayer.present
          ? data.avatarAccessoryLayer.value
          : this.avatarAccessoryLayer,
      avatarAuraLayer: data.avatarAuraLayer.present
          ? data.avatarAuraLayer.value
          : this.avatarAuraLayer,
      avatarBackgroundLayer: data.avatarBackgroundLayer.present
          ? data.avatarBackgroundLayer.value
          : this.avatarBackgroundLayer,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlayerProfileRow(')
          ..write('id: $id, ')
          ..write('archetypeId: $archetypeId, ')
          ..write('avatarBaseLayer: $avatarBaseLayer, ')
          ..write('avatarHairLayer: $avatarHairLayer, ')
          ..write('avatarOutfitLayer: $avatarOutfitLayer, ')
          ..write('avatarAccessoryLayer: $avatarAccessoryLayer, ')
          ..write('avatarAuraLayer: $avatarAuraLayer, ')
          ..write('avatarBackgroundLayer: $avatarBackgroundLayer, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    archetypeId,
    avatarBaseLayer,
    avatarHairLayer,
    avatarOutfitLayer,
    avatarAccessoryLayer,
    avatarAuraLayer,
    avatarBackgroundLayer,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlayerProfileRow &&
          other.id == this.id &&
          other.archetypeId == this.archetypeId &&
          other.avatarBaseLayer == this.avatarBaseLayer &&
          other.avatarHairLayer == this.avatarHairLayer &&
          other.avatarOutfitLayer == this.avatarOutfitLayer &&
          other.avatarAccessoryLayer == this.avatarAccessoryLayer &&
          other.avatarAuraLayer == this.avatarAuraLayer &&
          other.avatarBackgroundLayer == this.avatarBackgroundLayer &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class PlayerProfilesCompanion extends UpdateCompanion<PlayerProfileRow> {
  final Value<int> id;
  final Value<String> archetypeId;
  final Value<String> avatarBaseLayer;
  final Value<String> avatarHairLayer;
  final Value<String> avatarOutfitLayer;
  final Value<String> avatarAccessoryLayer;
  final Value<String> avatarAuraLayer;
  final Value<String> avatarBackgroundLayer;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const PlayerProfilesCompanion({
    this.id = const Value.absent(),
    this.archetypeId = const Value.absent(),
    this.avatarBaseLayer = const Value.absent(),
    this.avatarHairLayer = const Value.absent(),
    this.avatarOutfitLayer = const Value.absent(),
    this.avatarAccessoryLayer = const Value.absent(),
    this.avatarAuraLayer = const Value.absent(),
    this.avatarBackgroundLayer = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  PlayerProfilesCompanion.insert({
    this.id = const Value.absent(),
    required String archetypeId,
    required String avatarBaseLayer,
    required String avatarHairLayer,
    required String avatarOutfitLayer,
    this.avatarAccessoryLayer = const Value.absent(),
    this.avatarAuraLayer = const Value.absent(),
    this.avatarBackgroundLayer = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : archetypeId = Value(archetypeId),
       avatarBaseLayer = Value(avatarBaseLayer),
       avatarHairLayer = Value(avatarHairLayer),
       avatarOutfitLayer = Value(avatarOutfitLayer),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<PlayerProfileRow> custom({
    Expression<int>? id,
    Expression<String>? archetypeId,
    Expression<String>? avatarBaseLayer,
    Expression<String>? avatarHairLayer,
    Expression<String>? avatarOutfitLayer,
    Expression<String>? avatarAccessoryLayer,
    Expression<String>? avatarAuraLayer,
    Expression<String>? avatarBackgroundLayer,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (archetypeId != null) 'archetype_id': archetypeId,
      if (avatarBaseLayer != null) 'avatar_base_layer': avatarBaseLayer,
      if (avatarHairLayer != null) 'avatar_hair_layer': avatarHairLayer,
      if (avatarOutfitLayer != null) 'avatar_outfit_layer': avatarOutfitLayer,
      if (avatarAccessoryLayer != null)
        'avatar_accessory_layer': avatarAccessoryLayer,
      if (avatarAuraLayer != null) 'avatar_aura_layer': avatarAuraLayer,
      if (avatarBackgroundLayer != null)
        'avatar_background_layer': avatarBackgroundLayer,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  PlayerProfilesCompanion copyWith({
    Value<int>? id,
    Value<String>? archetypeId,
    Value<String>? avatarBaseLayer,
    Value<String>? avatarHairLayer,
    Value<String>? avatarOutfitLayer,
    Value<String>? avatarAccessoryLayer,
    Value<String>? avatarAuraLayer,
    Value<String>? avatarBackgroundLayer,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return PlayerProfilesCompanion(
      id: id ?? this.id,
      archetypeId: archetypeId ?? this.archetypeId,
      avatarBaseLayer: avatarBaseLayer ?? this.avatarBaseLayer,
      avatarHairLayer: avatarHairLayer ?? this.avatarHairLayer,
      avatarOutfitLayer: avatarOutfitLayer ?? this.avatarOutfitLayer,
      avatarAccessoryLayer: avatarAccessoryLayer ?? this.avatarAccessoryLayer,
      avatarAuraLayer: avatarAuraLayer ?? this.avatarAuraLayer,
      avatarBackgroundLayer:
          avatarBackgroundLayer ?? this.avatarBackgroundLayer,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (archetypeId.present) {
      map['archetype_id'] = Variable<String>(archetypeId.value);
    }
    if (avatarBaseLayer.present) {
      map['avatar_base_layer'] = Variable<String>(avatarBaseLayer.value);
    }
    if (avatarHairLayer.present) {
      map['avatar_hair_layer'] = Variable<String>(avatarHairLayer.value);
    }
    if (avatarOutfitLayer.present) {
      map['avatar_outfit_layer'] = Variable<String>(avatarOutfitLayer.value);
    }
    if (avatarAccessoryLayer.present) {
      map['avatar_accessory_layer'] = Variable<String>(
        avatarAccessoryLayer.value,
      );
    }
    if (avatarAuraLayer.present) {
      map['avatar_aura_layer'] = Variable<String>(avatarAuraLayer.value);
    }
    if (avatarBackgroundLayer.present) {
      map['avatar_background_layer'] = Variable<String>(
        avatarBackgroundLayer.value,
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlayerProfilesCompanion(')
          ..write('id: $id, ')
          ..write('archetypeId: $archetypeId, ')
          ..write('avatarBaseLayer: $avatarBaseLayer, ')
          ..write('avatarHairLayer: $avatarHairLayer, ')
          ..write('avatarOutfitLayer: $avatarOutfitLayer, ')
          ..write('avatarAccessoryLayer: $avatarAccessoryLayer, ')
          ..write('avatarAuraLayer: $avatarAuraLayer, ')
          ..write('avatarBackgroundLayer: $avatarBackgroundLayer, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $EventsTable extends Events with TableInfo<$EventsTable, EventRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _eventIdMeta = const VerificationMeta(
    'eventId',
  );
  @override
  late final GeneratedColumn<int> eventId = GeneratedColumn<int>(
    'event_id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    check: () => type.isIn(EventTypes.all),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entityIdMeta = const VerificationMeta(
    'entityId',
  );
  @override
  late final GeneratedColumn<String> entityId = GeneratedColumn<String>(
    'entity_id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 120,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _xpCreditedMeta = const VerificationMeta(
    'xpCredited',
  );
  @override
  late final GeneratedColumn<int> xpCredited = GeneratedColumn<int>(
    'xp_credited',
    aliasedName,
    false,
    check: () => ComparableExpr(xpCredited).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _logicalDateMeta = const VerificationMeta(
    'logicalDate',
  );
  @override
  late final GeneratedColumn<String> logicalDate = GeneratedColumn<String>(
    'logical_date',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 10,
      maxTextLength: 10,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _idemKeyMeta = const VerificationMeta(
    'idemKey',
  );
  @override
  late final GeneratedColumn<String> idemKey = GeneratedColumn<String>(
    'idem_key',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 128,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    eventId,
    type,
    entityId,
    xpCredited,
    logicalDate,
    createdAt,
    idemKey,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'events';
  @override
  VerificationContext validateIntegrity(
    Insertable<EventRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('event_id')) {
      context.handle(
        _eventIdMeta,
        eventId.isAcceptableOrUnknown(data['event_id']!, _eventIdMeta),
      );
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('entity_id')) {
      context.handle(
        _entityIdMeta,
        entityId.isAcceptableOrUnknown(data['entity_id']!, _entityIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entityIdMeta);
    }
    if (data.containsKey('xp_credited')) {
      context.handle(
        _xpCreditedMeta,
        xpCredited.isAcceptableOrUnknown(data['xp_credited']!, _xpCreditedMeta),
      );
    }
    if (data.containsKey('logical_date')) {
      context.handle(
        _logicalDateMeta,
        logicalDate.isAcceptableOrUnknown(
          data['logical_date']!,
          _logicalDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_logicalDateMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('idem_key')) {
      context.handle(
        _idemKeyMeta,
        idemKey.isAcceptableOrUnknown(data['idem_key']!, _idemKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_idemKeyMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {eventId};
  @override
  EventRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EventRow(
      eventId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}event_id'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      entityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_id'],
      )!,
      xpCredited: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}xp_credited'],
      )!,
      logicalDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}logical_date'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      idemKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}idem_key'],
      )!,
    );
  }

  @override
  $EventsTable createAlias(String alias) {
    return $EventsTable(attachedDatabase, alias);
  }
}

class EventRow extends DataClass implements Insertable<EventRow> {
  final int eventId;
  final String type;

  /// Stable entity identifier (quest ID, badge ID, archetype ID, custom_id).
  /// Never user-entered free text.
  final String entityId;

  /// Non-negative XP credited by this event (zero-punishment invariant).
  final int xpCredited;

  /// Logical calendar date (`YYYY-MM-DD`) to which the event is attributed
  /// (supports J-1 catch-up credited to the previous day).
  final String logicalDate;
  final DateTime createdAt;

  /// Unique idempotency key preventing duplicate event writes.
  final String idemKey;
  const EventRow({
    required this.eventId,
    required this.type,
    required this.entityId,
    required this.xpCredited,
    required this.logicalDate,
    required this.createdAt,
    required this.idemKey,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['event_id'] = Variable<int>(eventId);
    map['type'] = Variable<String>(type);
    map['entity_id'] = Variable<String>(entityId);
    map['xp_credited'] = Variable<int>(xpCredited);
    map['logical_date'] = Variable<String>(logicalDate);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['idem_key'] = Variable<String>(idemKey);
    return map;
  }

  EventsCompanion toCompanion(bool nullToAbsent) {
    return EventsCompanion(
      eventId: Value(eventId),
      type: Value(type),
      entityId: Value(entityId),
      xpCredited: Value(xpCredited),
      logicalDate: Value(logicalDate),
      createdAt: Value(createdAt),
      idemKey: Value(idemKey),
    );
  }

  factory EventRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EventRow(
      eventId: serializer.fromJson<int>(json['eventId']),
      type: serializer.fromJson<String>(json['type']),
      entityId: serializer.fromJson<String>(json['entityId']),
      xpCredited: serializer.fromJson<int>(json['xpCredited']),
      logicalDate: serializer.fromJson<String>(json['logicalDate']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      idemKey: serializer.fromJson<String>(json['idemKey']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'eventId': serializer.toJson<int>(eventId),
      'type': serializer.toJson<String>(type),
      'entityId': serializer.toJson<String>(entityId),
      'xpCredited': serializer.toJson<int>(xpCredited),
      'logicalDate': serializer.toJson<String>(logicalDate),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'idemKey': serializer.toJson<String>(idemKey),
    };
  }

  EventRow copyWith({
    int? eventId,
    String? type,
    String? entityId,
    int? xpCredited,
    String? logicalDate,
    DateTime? createdAt,
    String? idemKey,
  }) => EventRow(
    eventId: eventId ?? this.eventId,
    type: type ?? this.type,
    entityId: entityId ?? this.entityId,
    xpCredited: xpCredited ?? this.xpCredited,
    logicalDate: logicalDate ?? this.logicalDate,
    createdAt: createdAt ?? this.createdAt,
    idemKey: idemKey ?? this.idemKey,
  );
  EventRow copyWithCompanion(EventsCompanion data) {
    return EventRow(
      eventId: data.eventId.present ? data.eventId.value : this.eventId,
      type: data.type.present ? data.type.value : this.type,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      xpCredited: data.xpCredited.present
          ? data.xpCredited.value
          : this.xpCredited,
      logicalDate: data.logicalDate.present
          ? data.logicalDate.value
          : this.logicalDate,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      idemKey: data.idemKey.present ? data.idemKey.value : this.idemKey,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EventRow(')
          ..write('eventId: $eventId, ')
          ..write('type: $type, ')
          ..write('entityId: $entityId, ')
          ..write('xpCredited: $xpCredited, ')
          ..write('logicalDate: $logicalDate, ')
          ..write('createdAt: $createdAt, ')
          ..write('idemKey: $idemKey')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    eventId,
    type,
    entityId,
    xpCredited,
    logicalDate,
    createdAt,
    idemKey,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EventRow &&
          other.eventId == this.eventId &&
          other.type == this.type &&
          other.entityId == this.entityId &&
          other.xpCredited == this.xpCredited &&
          other.logicalDate == this.logicalDate &&
          other.createdAt == this.createdAt &&
          other.idemKey == this.idemKey);
}

class EventsCompanion extends UpdateCompanion<EventRow> {
  final Value<int> eventId;
  final Value<String> type;
  final Value<String> entityId;
  final Value<int> xpCredited;
  final Value<String> logicalDate;
  final Value<DateTime> createdAt;
  final Value<String> idemKey;
  const EventsCompanion({
    this.eventId = const Value.absent(),
    this.type = const Value.absent(),
    this.entityId = const Value.absent(),
    this.xpCredited = const Value.absent(),
    this.logicalDate = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.idemKey = const Value.absent(),
  });
  EventsCompanion.insert({
    this.eventId = const Value.absent(),
    required String type,
    required String entityId,
    this.xpCredited = const Value.absent(),
    required String logicalDate,
    required DateTime createdAt,
    required String idemKey,
  }) : type = Value(type),
       entityId = Value(entityId),
       logicalDate = Value(logicalDate),
       createdAt = Value(createdAt),
       idemKey = Value(idemKey);
  static Insertable<EventRow> custom({
    Expression<int>? eventId,
    Expression<String>? type,
    Expression<String>? entityId,
    Expression<int>? xpCredited,
    Expression<String>? logicalDate,
    Expression<DateTime>? createdAt,
    Expression<String>? idemKey,
  }) {
    return RawValuesInsertable({
      if (eventId != null) 'event_id': eventId,
      if (type != null) 'type': type,
      if (entityId != null) 'entity_id': entityId,
      if (xpCredited != null) 'xp_credited': xpCredited,
      if (logicalDate != null) 'logical_date': logicalDate,
      if (createdAt != null) 'created_at': createdAt,
      if (idemKey != null) 'idem_key': idemKey,
    });
  }

  EventsCompanion copyWith({
    Value<int>? eventId,
    Value<String>? type,
    Value<String>? entityId,
    Value<int>? xpCredited,
    Value<String>? logicalDate,
    Value<DateTime>? createdAt,
    Value<String>? idemKey,
  }) {
    return EventsCompanion(
      eventId: eventId ?? this.eventId,
      type: type ?? this.type,
      entityId: entityId ?? this.entityId,
      xpCredited: xpCredited ?? this.xpCredited,
      logicalDate: logicalDate ?? this.logicalDate,
      createdAt: createdAt ?? this.createdAt,
      idemKey: idemKey ?? this.idemKey,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (eventId.present) {
      map['event_id'] = Variable<int>(eventId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (entityId.present) {
      map['entity_id'] = Variable<String>(entityId.value);
    }
    if (xpCredited.present) {
      map['xp_credited'] = Variable<int>(xpCredited.value);
    }
    if (logicalDate.present) {
      map['logical_date'] = Variable<String>(logicalDate.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (idemKey.present) {
      map['idem_key'] = Variable<String>(idemKey.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EventsCompanion(')
          ..write('eventId: $eventId, ')
          ..write('type: $type, ')
          ..write('entityId: $entityId, ')
          ..write('xpCredited: $xpCredited, ')
          ..write('logicalDate: $logicalDate, ')
          ..write('createdAt: $createdAt, ')
          ..write('idemKey: $idemKey')
          ..write(')'))
        .toString();
  }
}

class $CustomQuestsTable extends CustomQuests
    with TableInfo<$CustomQuestsTable, CustomQuestRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CustomQuestsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _customIdMeta = const VerificationMeta(
    'customId',
  );
  @override
  late final GeneratedColumn<String> customId = GeneratedColumn<String>(
    'custom_id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 64,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(trim(title)) BETWEEN 3 AND 60)',
  );
  static const VerificationMeta _attributeMeta = const VerificationMeta(
    'attribute',
  );
  @override
  late final GeneratedColumn<String> attribute = GeneratedColumn<String>(
    'attribute',
    aliasedName,
    false,
    check: () =>
        attribute.isIn(const ['VIG', 'NUT', 'REC', 'SAV', 'STR', 'SER']),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _difficultyMeta = const VerificationMeta(
    'difficulty',
  );
  @override
  late final GeneratedColumn<String> difficulty = GeneratedColumn<String>(
    'difficulty',
    aliasedName,
    false,
    check: () => difficulty.isIn(const ['easy', 'medium']),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _frequencyMeta = const VerificationMeta(
    'frequency',
  );
  @override
  late final GeneratedColumn<String> frequency = GeneratedColumn<String>(
    'frequency',
    aliasedName,
    false,
    check: () => frequency.isIn(const ['daily', 'weekly']),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    customId,
    title,
    attribute,
    difficulty,
    frequency,
    isActive,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'custom_quests';
  @override
  VerificationContext validateIntegrity(
    Insertable<CustomQuestRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('custom_id')) {
      context.handle(
        _customIdMeta,
        customId.isAcceptableOrUnknown(data['custom_id']!, _customIdMeta),
      );
    } else if (isInserting) {
      context.missing(_customIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('attribute')) {
      context.handle(
        _attributeMeta,
        attribute.isAcceptableOrUnknown(data['attribute']!, _attributeMeta),
      );
    } else if (isInserting) {
      context.missing(_attributeMeta);
    }
    if (data.containsKey('difficulty')) {
      context.handle(
        _difficultyMeta,
        difficulty.isAcceptableOrUnknown(data['difficulty']!, _difficultyMeta),
      );
    } else if (isInserting) {
      context.missing(_difficultyMeta);
    }
    if (data.containsKey('frequency')) {
      context.handle(
        _frequencyMeta,
        frequency.isAcceptableOrUnknown(data['frequency']!, _frequencyMeta),
      );
    } else if (isInserting) {
      context.missing(_frequencyMeta);
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {customId};
  @override
  CustomQuestRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CustomQuestRow(
      customId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}custom_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      attribute: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}attribute'],
      )!,
      difficulty: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}difficulty'],
      )!,
      frequency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}frequency'],
      )!,
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $CustomQuestsTable createAlias(String alias) {
    return $CustomQuestsTable(attachedDatabase, alias);
  }
}

class CustomQuestRow extends DataClass implements Insertable<CustomQuestRow> {
  final String customId;
  final String title;
  final String attribute;
  final String difficulty;
  final String frequency;
  final bool isActive;
  final DateTime createdAt;
  const CustomQuestRow({
    required this.customId,
    required this.title,
    required this.attribute,
    required this.difficulty,
    required this.frequency,
    required this.isActive,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['custom_id'] = Variable<String>(customId);
    map['title'] = Variable<String>(title);
    map['attribute'] = Variable<String>(attribute);
    map['difficulty'] = Variable<String>(difficulty);
    map['frequency'] = Variable<String>(frequency);
    map['is_active'] = Variable<bool>(isActive);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  CustomQuestsCompanion toCompanion(bool nullToAbsent) {
    return CustomQuestsCompanion(
      customId: Value(customId),
      title: Value(title),
      attribute: Value(attribute),
      difficulty: Value(difficulty),
      frequency: Value(frequency),
      isActive: Value(isActive),
      createdAt: Value(createdAt),
    );
  }

  factory CustomQuestRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CustomQuestRow(
      customId: serializer.fromJson<String>(json['customId']),
      title: serializer.fromJson<String>(json['title']),
      attribute: serializer.fromJson<String>(json['attribute']),
      difficulty: serializer.fromJson<String>(json['difficulty']),
      frequency: serializer.fromJson<String>(json['frequency']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'customId': serializer.toJson<String>(customId),
      'title': serializer.toJson<String>(title),
      'attribute': serializer.toJson<String>(attribute),
      'difficulty': serializer.toJson<String>(difficulty),
      'frequency': serializer.toJson<String>(frequency),
      'isActive': serializer.toJson<bool>(isActive),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  CustomQuestRow copyWith({
    String? customId,
    String? title,
    String? attribute,
    String? difficulty,
    String? frequency,
    bool? isActive,
    DateTime? createdAt,
  }) => CustomQuestRow(
    customId: customId ?? this.customId,
    title: title ?? this.title,
    attribute: attribute ?? this.attribute,
    difficulty: difficulty ?? this.difficulty,
    frequency: frequency ?? this.frequency,
    isActive: isActive ?? this.isActive,
    createdAt: createdAt ?? this.createdAt,
  );
  CustomQuestRow copyWithCompanion(CustomQuestsCompanion data) {
    return CustomQuestRow(
      customId: data.customId.present ? data.customId.value : this.customId,
      title: data.title.present ? data.title.value : this.title,
      attribute: data.attribute.present ? data.attribute.value : this.attribute,
      difficulty: data.difficulty.present
          ? data.difficulty.value
          : this.difficulty,
      frequency: data.frequency.present ? data.frequency.value : this.frequency,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CustomQuestRow(')
          ..write('customId: $customId, ')
          ..write('title: $title, ')
          ..write('attribute: $attribute, ')
          ..write('difficulty: $difficulty, ')
          ..write('frequency: $frequency, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    customId,
    title,
    attribute,
    difficulty,
    frequency,
    isActive,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CustomQuestRow &&
          other.customId == this.customId &&
          other.title == this.title &&
          other.attribute == this.attribute &&
          other.difficulty == this.difficulty &&
          other.frequency == this.frequency &&
          other.isActive == this.isActive &&
          other.createdAt == this.createdAt);
}

class CustomQuestsCompanion extends UpdateCompanion<CustomQuestRow> {
  final Value<String> customId;
  final Value<String> title;
  final Value<String> attribute;
  final Value<String> difficulty;
  final Value<String> frequency;
  final Value<bool> isActive;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const CustomQuestsCompanion({
    this.customId = const Value.absent(),
    this.title = const Value.absent(),
    this.attribute = const Value.absent(),
    this.difficulty = const Value.absent(),
    this.frequency = const Value.absent(),
    this.isActive = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CustomQuestsCompanion.insert({
    required String customId,
    required String title,
    required String attribute,
    required String difficulty,
    required String frequency,
    this.isActive = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : customId = Value(customId),
       title = Value(title),
       attribute = Value(attribute),
       difficulty = Value(difficulty),
       frequency = Value(frequency),
       createdAt = Value(createdAt);
  static Insertable<CustomQuestRow> custom({
    Expression<String>? customId,
    Expression<String>? title,
    Expression<String>? attribute,
    Expression<String>? difficulty,
    Expression<String>? frequency,
    Expression<bool>? isActive,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (customId != null) 'custom_id': customId,
      if (title != null) 'title': title,
      if (attribute != null) 'attribute': attribute,
      if (difficulty != null) 'difficulty': difficulty,
      if (frequency != null) 'frequency': frequency,
      if (isActive != null) 'is_active': isActive,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CustomQuestsCompanion copyWith({
    Value<String>? customId,
    Value<String>? title,
    Value<String>? attribute,
    Value<String>? difficulty,
    Value<String>? frequency,
    Value<bool>? isActive,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return CustomQuestsCompanion(
      customId: customId ?? this.customId,
      title: title ?? this.title,
      attribute: attribute ?? this.attribute,
      difficulty: difficulty ?? this.difficulty,
      frequency: frequency ?? this.frequency,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (customId.present) {
      map['custom_id'] = Variable<String>(customId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (attribute.present) {
      map['attribute'] = Variable<String>(attribute.value);
    }
    if (difficulty.present) {
      map['difficulty'] = Variable<String>(difficulty.value);
    }
    if (frequency.present) {
      map['frequency'] = Variable<String>(frequency.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CustomQuestsCompanion(')
          ..write('customId: $customId, ')
          ..write('title: $title, ')
          ..write('attribute: $attribute, ')
          ..write('difficulty: $difficulty, ')
          ..write('frequency: $frequency, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ActiveQuestsTable extends ActiveQuests
    with TableInfo<$ActiveQuestsTable, ActiveQuestRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ActiveQuestsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _questIdMeta = const VerificationMeta(
    'questId',
  );
  @override
  late final GeneratedColumn<String> questId = GeneratedColumn<String>(
    'quest_id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 120,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    check: () => source.isIn(QuestSource.all),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _attributeMeta = const VerificationMeta(
    'attribute',
  );
  @override
  late final GeneratedColumn<String> attribute = GeneratedColumn<String>(
    'attribute',
    aliasedName,
    false,
    check: () =>
        attribute.isIn(const ['VIG', 'NUT', 'REC', 'SAV', 'STR', 'SER']),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cadenceMeta = const VerificationMeta(
    'cadence',
  );
  @override
  late final GeneratedColumn<String> cadence = GeneratedColumn<String>(
    'cadence',
    aliasedName,
    false,
    check: () => cadence.isIn(const ['daily', 'weekly', 'monthly']),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _difficultyMeta = const VerificationMeta(
    'difficulty',
  );
  @override
  late final GeneratedColumn<String> difficulty = GeneratedColumn<String>(
    'difficulty',
    aliasedName,
    false,
    check: () => difficulty.isIn(const [
      'easy',
      'medium',
      'hard',
      'epic',
      'monthly_challenge',
    ]),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _serFocusMeta = const VerificationMeta(
    'serFocus',
  );
  @override
  late final GeneratedColumn<String> serFocus = GeneratedColumn<String>(
    'ser_focus',
    aliasedName,
    true,
    check: () =>
        serFocus.isNull() |
        serFocus.isIn(const ['relational', 'inner_balance']),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _activatedAtMeta = const VerificationMeta(
    'activatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> activatedAt = GeneratedColumn<DateTime>(
    'activated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    questId,
    source,
    attribute,
    cadence,
    difficulty,
    serFocus,
    activatedAt,
    isActive,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'active_quests';
  @override
  VerificationContext validateIntegrity(
    Insertable<ActiveQuestRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('quest_id')) {
      context.handle(
        _questIdMeta,
        questId.isAcceptableOrUnknown(data['quest_id']!, _questIdMeta),
      );
    } else if (isInserting) {
      context.missing(_questIdMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('attribute')) {
      context.handle(
        _attributeMeta,
        attribute.isAcceptableOrUnknown(data['attribute']!, _attributeMeta),
      );
    } else if (isInserting) {
      context.missing(_attributeMeta);
    }
    if (data.containsKey('cadence')) {
      context.handle(
        _cadenceMeta,
        cadence.isAcceptableOrUnknown(data['cadence']!, _cadenceMeta),
      );
    } else if (isInserting) {
      context.missing(_cadenceMeta);
    }
    if (data.containsKey('difficulty')) {
      context.handle(
        _difficultyMeta,
        difficulty.isAcceptableOrUnknown(data['difficulty']!, _difficultyMeta),
      );
    } else if (isInserting) {
      context.missing(_difficultyMeta);
    }
    if (data.containsKey('ser_focus')) {
      context.handle(
        _serFocusMeta,
        serFocus.isAcceptableOrUnknown(data['ser_focus']!, _serFocusMeta),
      );
    }
    if (data.containsKey('activated_at')) {
      context.handle(
        _activatedAtMeta,
        activatedAt.isAcceptableOrUnknown(
          data['activated_at']!,
          _activatedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_activatedAtMeta);
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {questId};
  @override
  ActiveQuestRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ActiveQuestRow(
      questId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}quest_id'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      attribute: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}attribute'],
      )!,
      cadence: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cadence'],
      )!,
      difficulty: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}difficulty'],
      )!,
      serFocus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ser_focus'],
      ),
      activatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}activated_at'],
      )!,
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
    );
  }

  @override
  $ActiveQuestsTable createAlias(String alias) {
    return $ActiveQuestsTable(attachedDatabase, alias);
  }
}

class ActiveQuestRow extends DataClass implements Insertable<ActiveQuestRow> {
  final String questId;
  final String source;
  final String attribute;
  final String cadence;
  final String difficulty;
  final String? serFocus;
  final DateTime activatedAt;
  final bool isActive;
  const ActiveQuestRow({
    required this.questId,
    required this.source,
    required this.attribute,
    required this.cadence,
    required this.difficulty,
    this.serFocus,
    required this.activatedAt,
    required this.isActive,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['quest_id'] = Variable<String>(questId);
    map['source'] = Variable<String>(source);
    map['attribute'] = Variable<String>(attribute);
    map['cadence'] = Variable<String>(cadence);
    map['difficulty'] = Variable<String>(difficulty);
    if (!nullToAbsent || serFocus != null) {
      map['ser_focus'] = Variable<String>(serFocus);
    }
    map['activated_at'] = Variable<DateTime>(activatedAt);
    map['is_active'] = Variable<bool>(isActive);
    return map;
  }

  ActiveQuestsCompanion toCompanion(bool nullToAbsent) {
    return ActiveQuestsCompanion(
      questId: Value(questId),
      source: Value(source),
      attribute: Value(attribute),
      cadence: Value(cadence),
      difficulty: Value(difficulty),
      serFocus: serFocus == null && nullToAbsent
          ? const Value.absent()
          : Value(serFocus),
      activatedAt: Value(activatedAt),
      isActive: Value(isActive),
    );
  }

  factory ActiveQuestRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ActiveQuestRow(
      questId: serializer.fromJson<String>(json['questId']),
      source: serializer.fromJson<String>(json['source']),
      attribute: serializer.fromJson<String>(json['attribute']),
      cadence: serializer.fromJson<String>(json['cadence']),
      difficulty: serializer.fromJson<String>(json['difficulty']),
      serFocus: serializer.fromJson<String?>(json['serFocus']),
      activatedAt: serializer.fromJson<DateTime>(json['activatedAt']),
      isActive: serializer.fromJson<bool>(json['isActive']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'questId': serializer.toJson<String>(questId),
      'source': serializer.toJson<String>(source),
      'attribute': serializer.toJson<String>(attribute),
      'cadence': serializer.toJson<String>(cadence),
      'difficulty': serializer.toJson<String>(difficulty),
      'serFocus': serializer.toJson<String?>(serFocus),
      'activatedAt': serializer.toJson<DateTime>(activatedAt),
      'isActive': serializer.toJson<bool>(isActive),
    };
  }

  ActiveQuestRow copyWith({
    String? questId,
    String? source,
    String? attribute,
    String? cadence,
    String? difficulty,
    Value<String?> serFocus = const Value.absent(),
    DateTime? activatedAt,
    bool? isActive,
  }) => ActiveQuestRow(
    questId: questId ?? this.questId,
    source: source ?? this.source,
    attribute: attribute ?? this.attribute,
    cadence: cadence ?? this.cadence,
    difficulty: difficulty ?? this.difficulty,
    serFocus: serFocus.present ? serFocus.value : this.serFocus,
    activatedAt: activatedAt ?? this.activatedAt,
    isActive: isActive ?? this.isActive,
  );
  ActiveQuestRow copyWithCompanion(ActiveQuestsCompanion data) {
    return ActiveQuestRow(
      questId: data.questId.present ? data.questId.value : this.questId,
      source: data.source.present ? data.source.value : this.source,
      attribute: data.attribute.present ? data.attribute.value : this.attribute,
      cadence: data.cadence.present ? data.cadence.value : this.cadence,
      difficulty: data.difficulty.present
          ? data.difficulty.value
          : this.difficulty,
      serFocus: data.serFocus.present ? data.serFocus.value : this.serFocus,
      activatedAt: data.activatedAt.present
          ? data.activatedAt.value
          : this.activatedAt,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ActiveQuestRow(')
          ..write('questId: $questId, ')
          ..write('source: $source, ')
          ..write('attribute: $attribute, ')
          ..write('cadence: $cadence, ')
          ..write('difficulty: $difficulty, ')
          ..write('serFocus: $serFocus, ')
          ..write('activatedAt: $activatedAt, ')
          ..write('isActive: $isActive')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    questId,
    source,
    attribute,
    cadence,
    difficulty,
    serFocus,
    activatedAt,
    isActive,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ActiveQuestRow &&
          other.questId == this.questId &&
          other.source == this.source &&
          other.attribute == this.attribute &&
          other.cadence == this.cadence &&
          other.difficulty == this.difficulty &&
          other.serFocus == this.serFocus &&
          other.activatedAt == this.activatedAt &&
          other.isActive == this.isActive);
}

class ActiveQuestsCompanion extends UpdateCompanion<ActiveQuestRow> {
  final Value<String> questId;
  final Value<String> source;
  final Value<String> attribute;
  final Value<String> cadence;
  final Value<String> difficulty;
  final Value<String?> serFocus;
  final Value<DateTime> activatedAt;
  final Value<bool> isActive;
  final Value<int> rowid;
  const ActiveQuestsCompanion({
    this.questId = const Value.absent(),
    this.source = const Value.absent(),
    this.attribute = const Value.absent(),
    this.cadence = const Value.absent(),
    this.difficulty = const Value.absent(),
    this.serFocus = const Value.absent(),
    this.activatedAt = const Value.absent(),
    this.isActive = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ActiveQuestsCompanion.insert({
    required String questId,
    required String source,
    required String attribute,
    required String cadence,
    required String difficulty,
    this.serFocus = const Value.absent(),
    required DateTime activatedAt,
    this.isActive = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : questId = Value(questId),
       source = Value(source),
       attribute = Value(attribute),
       cadence = Value(cadence),
       difficulty = Value(difficulty),
       activatedAt = Value(activatedAt);
  static Insertable<ActiveQuestRow> custom({
    Expression<String>? questId,
    Expression<String>? source,
    Expression<String>? attribute,
    Expression<String>? cadence,
    Expression<String>? difficulty,
    Expression<String>? serFocus,
    Expression<DateTime>? activatedAt,
    Expression<bool>? isActive,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (questId != null) 'quest_id': questId,
      if (source != null) 'source': source,
      if (attribute != null) 'attribute': attribute,
      if (cadence != null) 'cadence': cadence,
      if (difficulty != null) 'difficulty': difficulty,
      if (serFocus != null) 'ser_focus': serFocus,
      if (activatedAt != null) 'activated_at': activatedAt,
      if (isActive != null) 'is_active': isActive,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ActiveQuestsCompanion copyWith({
    Value<String>? questId,
    Value<String>? source,
    Value<String>? attribute,
    Value<String>? cadence,
    Value<String>? difficulty,
    Value<String?>? serFocus,
    Value<DateTime>? activatedAt,
    Value<bool>? isActive,
    Value<int>? rowid,
  }) {
    return ActiveQuestsCompanion(
      questId: questId ?? this.questId,
      source: source ?? this.source,
      attribute: attribute ?? this.attribute,
      cadence: cadence ?? this.cadence,
      difficulty: difficulty ?? this.difficulty,
      serFocus: serFocus ?? this.serFocus,
      activatedAt: activatedAt ?? this.activatedAt,
      isActive: isActive ?? this.isActive,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (questId.present) {
      map['quest_id'] = Variable<String>(questId.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (attribute.present) {
      map['attribute'] = Variable<String>(attribute.value);
    }
    if (cadence.present) {
      map['cadence'] = Variable<String>(cadence.value);
    }
    if (difficulty.present) {
      map['difficulty'] = Variable<String>(difficulty.value);
    }
    if (serFocus.present) {
      map['ser_focus'] = Variable<String>(serFocus.value);
    }
    if (activatedAt.present) {
      map['activated_at'] = Variable<DateTime>(activatedAt.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ActiveQuestsCompanion(')
          ..write('questId: $questId, ')
          ..write('source: $source, ')
          ..write('attribute: $attribute, ')
          ..write('cadence: $cadence, ')
          ..write('difficulty: $difficulty, ')
          ..write('serFocus: $serFocus, ')
          ..write('activatedAt: $activatedAt, ')
          ..write('isActive: $isActive, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DailySuggestionsTable extends DailySuggestions
    with TableInfo<$DailySuggestionsTable, DailySuggestionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DailySuggestionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _suggestionIdMeta = const VerificationMeta(
    'suggestionId',
  );
  @override
  late final GeneratedColumn<int> suggestionId = GeneratedColumn<int>(
    'suggestion_id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _logicalDateMeta = const VerificationMeta(
    'logicalDate',
  );
  @override
  late final GeneratedColumn<String> logicalDate = GeneratedColumn<String>(
    'logical_date',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 10,
      maxTextLength: 10,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cadenceMeta = const VerificationMeta(
    'cadence',
  );
  @override
  late final GeneratedColumn<String> cadence = GeneratedColumn<String>(
    'cadence',
    aliasedName,
    false,
    check: () => cadence.isIn(const ['daily', 'monthly']),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _questIdMeta = const VerificationMeta(
    'questId',
  );
  @override
  late final GeneratedColumn<String> questId = GeneratedColumn<String>(
    'quest_id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 120,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _scoreMeta = const VerificationMeta('score');
  @override
  late final GeneratedColumn<double> score = GeneratedColumn<double>(
    'score',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    check: () => status.isIn(SuggestionStatus.all),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(SuggestionStatus.proposed),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _respondedAtMeta = const VerificationMeta(
    'respondedAt',
  );
  @override
  late final GeneratedColumn<DateTime> respondedAt = GeneratedColumn<DateTime>(
    'responded_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    suggestionId,
    logicalDate,
    cadence,
    questId,
    score,
    status,
    createdAt,
    respondedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'daily_suggestions';
  @override
  VerificationContext validateIntegrity(
    Insertable<DailySuggestionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('suggestion_id')) {
      context.handle(
        _suggestionIdMeta,
        suggestionId.isAcceptableOrUnknown(
          data['suggestion_id']!,
          _suggestionIdMeta,
        ),
      );
    }
    if (data.containsKey('logical_date')) {
      context.handle(
        _logicalDateMeta,
        logicalDate.isAcceptableOrUnknown(
          data['logical_date']!,
          _logicalDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_logicalDateMeta);
    }
    if (data.containsKey('cadence')) {
      context.handle(
        _cadenceMeta,
        cadence.isAcceptableOrUnknown(data['cadence']!, _cadenceMeta),
      );
    } else if (isInserting) {
      context.missing(_cadenceMeta);
    }
    if (data.containsKey('quest_id')) {
      context.handle(
        _questIdMeta,
        questId.isAcceptableOrUnknown(data['quest_id']!, _questIdMeta),
      );
    } else if (isInserting) {
      context.missing(_questIdMeta);
    }
    if (data.containsKey('score')) {
      context.handle(
        _scoreMeta,
        score.isAcceptableOrUnknown(data['score']!, _scoreMeta),
      );
    } else if (isInserting) {
      context.missing(_scoreMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('responded_at')) {
      context.handle(
        _respondedAtMeta,
        respondedAt.isAcceptableOrUnknown(
          data['responded_at']!,
          _respondedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {suggestionId};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {logicalDate, cadence},
  ];
  @override
  DailySuggestionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DailySuggestionRow(
      suggestionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}suggestion_id'],
      )!,
      logicalDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}logical_date'],
      )!,
      cadence: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cadence'],
      )!,
      questId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}quest_id'],
      )!,
      score: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}score'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      respondedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}responded_at'],
      ),
    );
  }

  @override
  $DailySuggestionsTable createAlias(String alias) {
    return $DailySuggestionsTable(attachedDatabase, alias);
  }
}

class DailySuggestionRow extends DataClass
    implements Insertable<DailySuggestionRow> {
  final int suggestionId;
  final String logicalDate;
  final String cadence;
  final String questId;
  final double score;
  final String status;
  final DateTime createdAt;
  final DateTime? respondedAt;
  const DailySuggestionRow({
    required this.suggestionId,
    required this.logicalDate,
    required this.cadence,
    required this.questId,
    required this.score,
    required this.status,
    required this.createdAt,
    this.respondedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['suggestion_id'] = Variable<int>(suggestionId);
    map['logical_date'] = Variable<String>(logicalDate);
    map['cadence'] = Variable<String>(cadence);
    map['quest_id'] = Variable<String>(questId);
    map['score'] = Variable<double>(score);
    map['status'] = Variable<String>(status);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || respondedAt != null) {
      map['responded_at'] = Variable<DateTime>(respondedAt);
    }
    return map;
  }

  DailySuggestionsCompanion toCompanion(bool nullToAbsent) {
    return DailySuggestionsCompanion(
      suggestionId: Value(suggestionId),
      logicalDate: Value(logicalDate),
      cadence: Value(cadence),
      questId: Value(questId),
      score: Value(score),
      status: Value(status),
      createdAt: Value(createdAt),
      respondedAt: respondedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(respondedAt),
    );
  }

  factory DailySuggestionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DailySuggestionRow(
      suggestionId: serializer.fromJson<int>(json['suggestionId']),
      logicalDate: serializer.fromJson<String>(json['logicalDate']),
      cadence: serializer.fromJson<String>(json['cadence']),
      questId: serializer.fromJson<String>(json['questId']),
      score: serializer.fromJson<double>(json['score']),
      status: serializer.fromJson<String>(json['status']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      respondedAt: serializer.fromJson<DateTime?>(json['respondedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'suggestionId': serializer.toJson<int>(suggestionId),
      'logicalDate': serializer.toJson<String>(logicalDate),
      'cadence': serializer.toJson<String>(cadence),
      'questId': serializer.toJson<String>(questId),
      'score': serializer.toJson<double>(score),
      'status': serializer.toJson<String>(status),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'respondedAt': serializer.toJson<DateTime?>(respondedAt),
    };
  }

  DailySuggestionRow copyWith({
    int? suggestionId,
    String? logicalDate,
    String? cadence,
    String? questId,
    double? score,
    String? status,
    DateTime? createdAt,
    Value<DateTime?> respondedAt = const Value.absent(),
  }) => DailySuggestionRow(
    suggestionId: suggestionId ?? this.suggestionId,
    logicalDate: logicalDate ?? this.logicalDate,
    cadence: cadence ?? this.cadence,
    questId: questId ?? this.questId,
    score: score ?? this.score,
    status: status ?? this.status,
    createdAt: createdAt ?? this.createdAt,
    respondedAt: respondedAt.present ? respondedAt.value : this.respondedAt,
  );
  DailySuggestionRow copyWithCompanion(DailySuggestionsCompanion data) {
    return DailySuggestionRow(
      suggestionId: data.suggestionId.present
          ? data.suggestionId.value
          : this.suggestionId,
      logicalDate: data.logicalDate.present
          ? data.logicalDate.value
          : this.logicalDate,
      cadence: data.cadence.present ? data.cadence.value : this.cadence,
      questId: data.questId.present ? data.questId.value : this.questId,
      score: data.score.present ? data.score.value : this.score,
      status: data.status.present ? data.status.value : this.status,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      respondedAt: data.respondedAt.present
          ? data.respondedAt.value
          : this.respondedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DailySuggestionRow(')
          ..write('suggestionId: $suggestionId, ')
          ..write('logicalDate: $logicalDate, ')
          ..write('cadence: $cadence, ')
          ..write('questId: $questId, ')
          ..write('score: $score, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt, ')
          ..write('respondedAt: $respondedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    suggestionId,
    logicalDate,
    cadence,
    questId,
    score,
    status,
    createdAt,
    respondedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DailySuggestionRow &&
          other.suggestionId == this.suggestionId &&
          other.logicalDate == this.logicalDate &&
          other.cadence == this.cadence &&
          other.questId == this.questId &&
          other.score == this.score &&
          other.status == this.status &&
          other.createdAt == this.createdAt &&
          other.respondedAt == this.respondedAt);
}

class DailySuggestionsCompanion extends UpdateCompanion<DailySuggestionRow> {
  final Value<int> suggestionId;
  final Value<String> logicalDate;
  final Value<String> cadence;
  final Value<String> questId;
  final Value<double> score;
  final Value<String> status;
  final Value<DateTime> createdAt;
  final Value<DateTime?> respondedAt;
  const DailySuggestionsCompanion({
    this.suggestionId = const Value.absent(),
    this.logicalDate = const Value.absent(),
    this.cadence = const Value.absent(),
    this.questId = const Value.absent(),
    this.score = const Value.absent(),
    this.status = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.respondedAt = const Value.absent(),
  });
  DailySuggestionsCompanion.insert({
    this.suggestionId = const Value.absent(),
    required String logicalDate,
    required String cadence,
    required String questId,
    required double score,
    this.status = const Value.absent(),
    required DateTime createdAt,
    this.respondedAt = const Value.absent(),
  }) : logicalDate = Value(logicalDate),
       cadence = Value(cadence),
       questId = Value(questId),
       score = Value(score),
       createdAt = Value(createdAt);
  static Insertable<DailySuggestionRow> custom({
    Expression<int>? suggestionId,
    Expression<String>? logicalDate,
    Expression<String>? cadence,
    Expression<String>? questId,
    Expression<double>? score,
    Expression<String>? status,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? respondedAt,
  }) {
    return RawValuesInsertable({
      if (suggestionId != null) 'suggestion_id': suggestionId,
      if (logicalDate != null) 'logical_date': logicalDate,
      if (cadence != null) 'cadence': cadence,
      if (questId != null) 'quest_id': questId,
      if (score != null) 'score': score,
      if (status != null) 'status': status,
      if (createdAt != null) 'created_at': createdAt,
      if (respondedAt != null) 'responded_at': respondedAt,
    });
  }

  DailySuggestionsCompanion copyWith({
    Value<int>? suggestionId,
    Value<String>? logicalDate,
    Value<String>? cadence,
    Value<String>? questId,
    Value<double>? score,
    Value<String>? status,
    Value<DateTime>? createdAt,
    Value<DateTime?>? respondedAt,
  }) {
    return DailySuggestionsCompanion(
      suggestionId: suggestionId ?? this.suggestionId,
      logicalDate: logicalDate ?? this.logicalDate,
      cadence: cadence ?? this.cadence,
      questId: questId ?? this.questId,
      score: score ?? this.score,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      respondedAt: respondedAt ?? this.respondedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (suggestionId.present) {
      map['suggestion_id'] = Variable<int>(suggestionId.value);
    }
    if (logicalDate.present) {
      map['logical_date'] = Variable<String>(logicalDate.value);
    }
    if (cadence.present) {
      map['cadence'] = Variable<String>(cadence.value);
    }
    if (questId.present) {
      map['quest_id'] = Variable<String>(questId.value);
    }
    if (score.present) {
      map['score'] = Variable<double>(score.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (respondedAt.present) {
      map['responded_at'] = Variable<DateTime>(respondedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DailySuggestionsCompanion(')
          ..write('suggestionId: $suggestionId, ')
          ..write('logicalDate: $logicalDate, ')
          ..write('cadence: $cadence, ')
          ..write('questId: $questId, ')
          ..write('score: $score, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt, ')
          ..write('respondedAt: $respondedAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $PlayerProfilesTable playerProfiles = $PlayerProfilesTable(this);
  late final $EventsTable events = $EventsTable(this);
  late final $CustomQuestsTable customQuests = $CustomQuestsTable(this);
  late final $ActiveQuestsTable activeQuests = $ActiveQuestsTable(this);
  late final $DailySuggestionsTable dailySuggestions = $DailySuggestionsTable(
    this,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    playerProfiles,
    events,
    customQuests,
    activeQuests,
    dailySuggestions,
  ];
}

typedef $$PlayerProfilesTableCreateCompanionBuilder =
    PlayerProfilesCompanion Function({
      Value<int> id,
      required String archetypeId,
      required String avatarBaseLayer,
      required String avatarHairLayer,
      required String avatarOutfitLayer,
      Value<String> avatarAccessoryLayer,
      Value<String> avatarAuraLayer,
      Value<String> avatarBackgroundLayer,
      required DateTime createdAt,
      required DateTime updatedAt,
    });
typedef $$PlayerProfilesTableUpdateCompanionBuilder =
    PlayerProfilesCompanion Function({
      Value<int> id,
      Value<String> archetypeId,
      Value<String> avatarBaseLayer,
      Value<String> avatarHairLayer,
      Value<String> avatarOutfitLayer,
      Value<String> avatarAccessoryLayer,
      Value<String> avatarAuraLayer,
      Value<String> avatarBackgroundLayer,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

class $$PlayerProfilesTableFilterComposer
    extends Composer<_$AppDatabase, $PlayerProfilesTable> {
  $$PlayerProfilesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get archetypeId => $composableBuilder(
    column: $table.archetypeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get avatarBaseLayer => $composableBuilder(
    column: $table.avatarBaseLayer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get avatarHairLayer => $composableBuilder(
    column: $table.avatarHairLayer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get avatarOutfitLayer => $composableBuilder(
    column: $table.avatarOutfitLayer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get avatarAccessoryLayer => $composableBuilder(
    column: $table.avatarAccessoryLayer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get avatarAuraLayer => $composableBuilder(
    column: $table.avatarAuraLayer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get avatarBackgroundLayer => $composableBuilder(
    column: $table.avatarBackgroundLayer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PlayerProfilesTableOrderingComposer
    extends Composer<_$AppDatabase, $PlayerProfilesTable> {
  $$PlayerProfilesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get archetypeId => $composableBuilder(
    column: $table.archetypeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get avatarBaseLayer => $composableBuilder(
    column: $table.avatarBaseLayer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get avatarHairLayer => $composableBuilder(
    column: $table.avatarHairLayer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get avatarOutfitLayer => $composableBuilder(
    column: $table.avatarOutfitLayer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get avatarAccessoryLayer => $composableBuilder(
    column: $table.avatarAccessoryLayer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get avatarAuraLayer => $composableBuilder(
    column: $table.avatarAuraLayer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get avatarBackgroundLayer => $composableBuilder(
    column: $table.avatarBackgroundLayer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PlayerProfilesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlayerProfilesTable> {
  $$PlayerProfilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get archetypeId => $composableBuilder(
    column: $table.archetypeId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get avatarBaseLayer => $composableBuilder(
    column: $table.avatarBaseLayer,
    builder: (column) => column,
  );

  GeneratedColumn<String> get avatarHairLayer => $composableBuilder(
    column: $table.avatarHairLayer,
    builder: (column) => column,
  );

  GeneratedColumn<String> get avatarOutfitLayer => $composableBuilder(
    column: $table.avatarOutfitLayer,
    builder: (column) => column,
  );

  GeneratedColumn<String> get avatarAccessoryLayer => $composableBuilder(
    column: $table.avatarAccessoryLayer,
    builder: (column) => column,
  );

  GeneratedColumn<String> get avatarAuraLayer => $composableBuilder(
    column: $table.avatarAuraLayer,
    builder: (column) => column,
  );

  GeneratedColumn<String> get avatarBackgroundLayer => $composableBuilder(
    column: $table.avatarBackgroundLayer,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$PlayerProfilesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlayerProfilesTable,
          PlayerProfileRow,
          $$PlayerProfilesTableFilterComposer,
          $$PlayerProfilesTableOrderingComposer,
          $$PlayerProfilesTableAnnotationComposer,
          $$PlayerProfilesTableCreateCompanionBuilder,
          $$PlayerProfilesTableUpdateCompanionBuilder,
          (
            PlayerProfileRow,
            BaseReferences<
              _$AppDatabase,
              $PlayerProfilesTable,
              PlayerProfileRow
            >,
          ),
          PlayerProfileRow,
          PrefetchHooks Function()
        > {
  $$PlayerProfilesTableTableManager(
    _$AppDatabase db,
    $PlayerProfilesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlayerProfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlayerProfilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlayerProfilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> archetypeId = const Value.absent(),
                Value<String> avatarBaseLayer = const Value.absent(),
                Value<String> avatarHairLayer = const Value.absent(),
                Value<String> avatarOutfitLayer = const Value.absent(),
                Value<String> avatarAccessoryLayer = const Value.absent(),
                Value<String> avatarAuraLayer = const Value.absent(),
                Value<String> avatarBackgroundLayer = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => PlayerProfilesCompanion(
                id: id,
                archetypeId: archetypeId,
                avatarBaseLayer: avatarBaseLayer,
                avatarHairLayer: avatarHairLayer,
                avatarOutfitLayer: avatarOutfitLayer,
                avatarAccessoryLayer: avatarAccessoryLayer,
                avatarAuraLayer: avatarAuraLayer,
                avatarBackgroundLayer: avatarBackgroundLayer,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String archetypeId,
                required String avatarBaseLayer,
                required String avatarHairLayer,
                required String avatarOutfitLayer,
                Value<String> avatarAccessoryLayer = const Value.absent(),
                Value<String> avatarAuraLayer = const Value.absent(),
                Value<String> avatarBackgroundLayer = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
              }) => PlayerProfilesCompanion.insert(
                id: id,
                archetypeId: archetypeId,
                avatarBaseLayer: avatarBaseLayer,
                avatarHairLayer: avatarHairLayer,
                avatarOutfitLayer: avatarOutfitLayer,
                avatarAccessoryLayer: avatarAccessoryLayer,
                avatarAuraLayer: avatarAuraLayer,
                avatarBackgroundLayer: avatarBackgroundLayer,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PlayerProfilesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlayerProfilesTable,
      PlayerProfileRow,
      $$PlayerProfilesTableFilterComposer,
      $$PlayerProfilesTableOrderingComposer,
      $$PlayerProfilesTableAnnotationComposer,
      $$PlayerProfilesTableCreateCompanionBuilder,
      $$PlayerProfilesTableUpdateCompanionBuilder,
      (
        PlayerProfileRow,
        BaseReferences<_$AppDatabase, $PlayerProfilesTable, PlayerProfileRow>,
      ),
      PlayerProfileRow,
      PrefetchHooks Function()
    >;
typedef $$EventsTableCreateCompanionBuilder = EventsCompanion Function({
  Value<int> eventId,
  required String type,
  required String entityId,
  Value<int> xpCredited,
  required String logicalDate,
  required DateTime createdAt,
  required String idemKey,
});
typedef $$EventsTableUpdateCompanionBuilder = EventsCompanion Function({
  Value<int> eventId,
  Value<String> type,
  Value<String> entityId,
  Value<int> xpCredited,
  Value<String> logicalDate,
  Value<DateTime> createdAt,
  Value<String> idemKey,
});

class $$EventsTableFilterComposer
    extends Composer<_$AppDatabase, $EventsTable> {
  $$EventsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get eventId => $composableBuilder(
    column: $table.eventId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get xpCredited => $composableBuilder(
    column: $table.xpCredited,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get logicalDate => $composableBuilder(
    column: $table.logicalDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get idemKey => $composableBuilder(
    column: $table.idemKey,
    builder: (column) => ColumnFilters(column),
  );
}

class $$EventsTableOrderingComposer
    extends Composer<_$AppDatabase, $EventsTable> {
  $$EventsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get eventId => $composableBuilder(
    column: $table.eventId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get xpCredited => $composableBuilder(
    column: $table.xpCredited,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get logicalDate => $composableBuilder(
    column: $table.logicalDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get idemKey => $composableBuilder(
    column: $table.idemKey,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$EventsTableAnnotationComposer
    extends Composer<_$AppDatabase, $EventsTable> {
  $$EventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get eventId =>
      $composableBuilder(column: $table.eventId, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumn<int> get xpCredited => $composableBuilder(
    column: $table.xpCredited,
    builder: (column) => column,
  );

  GeneratedColumn<String> get logicalDate => $composableBuilder(
    column: $table.logicalDate,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get idemKey =>
      $composableBuilder(column: $table.idemKey, builder: (column) => column);
}

class $$EventsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EventsTable,
          EventRow,
          $$EventsTableFilterComposer,
          $$EventsTableOrderingComposer,
          $$EventsTableAnnotationComposer,
          $$EventsTableCreateCompanionBuilder,
          $$EventsTableUpdateCompanionBuilder,
          (EventRow, BaseReferences<_$AppDatabase, $EventsTable, EventRow>),
          EventRow,
          PrefetchHooks Function()
        > {
  $$EventsTableTableManager(_$AppDatabase db, $EventsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> eventId = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> entityId = const Value.absent(),
                Value<int> xpCredited = const Value.absent(),
                Value<String> logicalDate = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String> idemKey = const Value.absent(),
              }) => EventsCompanion(
                eventId: eventId,
                type: type,
                entityId: entityId,
                xpCredited: xpCredited,
                logicalDate: logicalDate,
                createdAt: createdAt,
                idemKey: idemKey,
              ),
          createCompanionCallback:
              ({
                Value<int> eventId = const Value.absent(),
                required String type,
                required String entityId,
                Value<int> xpCredited = const Value.absent(),
                required String logicalDate,
                required DateTime createdAt,
                required String idemKey,
              }) => EventsCompanion.insert(
                eventId: eventId,
                type: type,
                entityId: entityId,
                xpCredited: xpCredited,
                logicalDate: logicalDate,
                createdAt: createdAt,
                idemKey: idemKey,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$EventsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EventsTable,
      EventRow,
      $$EventsTableFilterComposer,
      $$EventsTableOrderingComposer,
      $$EventsTableAnnotationComposer,
      $$EventsTableCreateCompanionBuilder,
      $$EventsTableUpdateCompanionBuilder,
      (EventRow, BaseReferences<_$AppDatabase, $EventsTable, EventRow>),
      EventRow,
      PrefetchHooks Function()
    >;
typedef $$CustomQuestsTableCreateCompanionBuilder =
    CustomQuestsCompanion Function({
      required String customId,
      required String title,
      required String attribute,
      required String difficulty,
      required String frequency,
      Value<bool> isActive,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$CustomQuestsTableUpdateCompanionBuilder =
    CustomQuestsCompanion Function({
      Value<String> customId,
      Value<String> title,
      Value<String> attribute,
      Value<String> difficulty,
      Value<String> frequency,
      Value<bool> isActive,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$CustomQuestsTableFilterComposer
    extends Composer<_$AppDatabase, $CustomQuestsTable> {
  $$CustomQuestsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get customId => $composableBuilder(
    column: $table.customId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get attribute => $composableBuilder(
    column: $table.attribute,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get frequency => $composableBuilder(
    column: $table.frequency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CustomQuestsTableOrderingComposer
    extends Composer<_$AppDatabase, $CustomQuestsTable> {
  $$CustomQuestsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get customId => $composableBuilder(
    column: $table.customId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get attribute => $composableBuilder(
    column: $table.attribute,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get frequency => $composableBuilder(
    column: $table.frequency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CustomQuestsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CustomQuestsTable> {
  $$CustomQuestsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get customId =>
      $composableBuilder(column: $table.customId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get attribute =>
      $composableBuilder(column: $table.attribute, builder: (column) => column);

  GeneratedColumn<String> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => column,
  );

  GeneratedColumn<String> get frequency =>
      $composableBuilder(column: $table.frequency, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$CustomQuestsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CustomQuestsTable,
          CustomQuestRow,
          $$CustomQuestsTableFilterComposer,
          $$CustomQuestsTableOrderingComposer,
          $$CustomQuestsTableAnnotationComposer,
          $$CustomQuestsTableCreateCompanionBuilder,
          $$CustomQuestsTableUpdateCompanionBuilder,
          (
            CustomQuestRow,
            BaseReferences<_$AppDatabase, $CustomQuestsTable, CustomQuestRow>,
          ),
          CustomQuestRow,
          PrefetchHooks Function()
        > {
  $$CustomQuestsTableTableManager(_$AppDatabase db, $CustomQuestsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CustomQuestsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CustomQuestsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CustomQuestsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> customId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> attribute = const Value.absent(),
                Value<String> difficulty = const Value.absent(),
                Value<String> frequency = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CustomQuestsCompanion(
                customId: customId,
                title: title,
                attribute: attribute,
                difficulty: difficulty,
                frequency: frequency,
                isActive: isActive,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String customId,
                required String title,
                required String attribute,
                required String difficulty,
                required String frequency,
                Value<bool> isActive = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => CustomQuestsCompanion.insert(
                customId: customId,
                title: title,
                attribute: attribute,
                difficulty: difficulty,
                frequency: frequency,
                isActive: isActive,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CustomQuestsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CustomQuestsTable,
      CustomQuestRow,
      $$CustomQuestsTableFilterComposer,
      $$CustomQuestsTableOrderingComposer,
      $$CustomQuestsTableAnnotationComposer,
      $$CustomQuestsTableCreateCompanionBuilder,
      $$CustomQuestsTableUpdateCompanionBuilder,
      (
        CustomQuestRow,
        BaseReferences<_$AppDatabase, $CustomQuestsTable, CustomQuestRow>,
      ),
      CustomQuestRow,
      PrefetchHooks Function()
    >;
typedef $$ActiveQuestsTableCreateCompanionBuilder =
    ActiveQuestsCompanion Function({
      required String questId,
      required String source,
      required String attribute,
      required String cadence,
      required String difficulty,
      Value<String?> serFocus,
      required DateTime activatedAt,
      Value<bool> isActive,
      Value<int> rowid,
    });
typedef $$ActiveQuestsTableUpdateCompanionBuilder =
    ActiveQuestsCompanion Function({
      Value<String> questId,
      Value<String> source,
      Value<String> attribute,
      Value<String> cadence,
      Value<String> difficulty,
      Value<String?> serFocus,
      Value<DateTime> activatedAt,
      Value<bool> isActive,
      Value<int> rowid,
    });

class $$ActiveQuestsTableFilterComposer
    extends Composer<_$AppDatabase, $ActiveQuestsTable> {
  $$ActiveQuestsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get questId => $composableBuilder(
    column: $table.questId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get attribute => $composableBuilder(
    column: $table.attribute,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cadence => $composableBuilder(
    column: $table.cadence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get serFocus => $composableBuilder(
    column: $table.serFocus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get activatedAt => $composableBuilder(
    column: $table.activatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ActiveQuestsTableOrderingComposer
    extends Composer<_$AppDatabase, $ActiveQuestsTable> {
  $$ActiveQuestsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get questId => $composableBuilder(
    column: $table.questId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get attribute => $composableBuilder(
    column: $table.attribute,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cadence => $composableBuilder(
    column: $table.cadence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get serFocus => $composableBuilder(
    column: $table.serFocus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get activatedAt => $composableBuilder(
    column: $table.activatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ActiveQuestsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ActiveQuestsTable> {
  $$ActiveQuestsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get questId =>
      $composableBuilder(column: $table.questId, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get attribute =>
      $composableBuilder(column: $table.attribute, builder: (column) => column);

  GeneratedColumn<String> get cadence =>
      $composableBuilder(column: $table.cadence, builder: (column) => column);

  GeneratedColumn<String> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => column,
  );

  GeneratedColumn<String> get serFocus =>
      $composableBuilder(column: $table.serFocus, builder: (column) => column);

  GeneratedColumn<DateTime> get activatedAt => $composableBuilder(
    column: $table.activatedAt,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);
}

class $$ActiveQuestsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ActiveQuestsTable,
          ActiveQuestRow,
          $$ActiveQuestsTableFilterComposer,
          $$ActiveQuestsTableOrderingComposer,
          $$ActiveQuestsTableAnnotationComposer,
          $$ActiveQuestsTableCreateCompanionBuilder,
          $$ActiveQuestsTableUpdateCompanionBuilder,
          (
            ActiveQuestRow,
            BaseReferences<_$AppDatabase, $ActiveQuestsTable, ActiveQuestRow>,
          ),
          ActiveQuestRow,
          PrefetchHooks Function()
        > {
  $$ActiveQuestsTableTableManager(_$AppDatabase db, $ActiveQuestsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ActiveQuestsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ActiveQuestsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ActiveQuestsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> questId = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String> attribute = const Value.absent(),
                Value<String> cadence = const Value.absent(),
                Value<String> difficulty = const Value.absent(),
                Value<String?> serFocus = const Value.absent(),
                Value<DateTime> activatedAt = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ActiveQuestsCompanion(
                questId: questId,
                source: source,
                attribute: attribute,
                cadence: cadence,
                difficulty: difficulty,
                serFocus: serFocus,
                activatedAt: activatedAt,
                isActive: isActive,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String questId,
                required String source,
                required String attribute,
                required String cadence,
                required String difficulty,
                Value<String?> serFocus = const Value.absent(),
                required DateTime activatedAt,
                Value<bool> isActive = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ActiveQuestsCompanion.insert(
                questId: questId,
                source: source,
                attribute: attribute,
                cadence: cadence,
                difficulty: difficulty,
                serFocus: serFocus,
                activatedAt: activatedAt,
                isActive: isActive,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ActiveQuestsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ActiveQuestsTable,
      ActiveQuestRow,
      $$ActiveQuestsTableFilterComposer,
      $$ActiveQuestsTableOrderingComposer,
      $$ActiveQuestsTableAnnotationComposer,
      $$ActiveQuestsTableCreateCompanionBuilder,
      $$ActiveQuestsTableUpdateCompanionBuilder,
      (
        ActiveQuestRow,
        BaseReferences<_$AppDatabase, $ActiveQuestsTable, ActiveQuestRow>,
      ),
      ActiveQuestRow,
      PrefetchHooks Function()
    >;
typedef $$DailySuggestionsTableCreateCompanionBuilder =
    DailySuggestionsCompanion Function({
      Value<int> suggestionId,
      required String logicalDate,
      required String cadence,
      required String questId,
      required double score,
      Value<String> status,
      required DateTime createdAt,
      Value<DateTime?> respondedAt,
    });
typedef $$DailySuggestionsTableUpdateCompanionBuilder =
    DailySuggestionsCompanion Function({
      Value<int> suggestionId,
      Value<String> logicalDate,
      Value<String> cadence,
      Value<String> questId,
      Value<double> score,
      Value<String> status,
      Value<DateTime> createdAt,
      Value<DateTime?> respondedAt,
    });

class $$DailySuggestionsTableFilterComposer
    extends Composer<_$AppDatabase, $DailySuggestionsTable> {
  $$DailySuggestionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get suggestionId => $composableBuilder(
    column: $table.suggestionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get logicalDate => $composableBuilder(
    column: $table.logicalDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cadence => $composableBuilder(
    column: $table.cadence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get questId => $composableBuilder(
    column: $table.questId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get score => $composableBuilder(
    column: $table.score,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get respondedAt => $composableBuilder(
    column: $table.respondedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DailySuggestionsTableOrderingComposer
    extends Composer<_$AppDatabase, $DailySuggestionsTable> {
  $$DailySuggestionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get suggestionId => $composableBuilder(
    column: $table.suggestionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get logicalDate => $composableBuilder(
    column: $table.logicalDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cadence => $composableBuilder(
    column: $table.cadence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get questId => $composableBuilder(
    column: $table.questId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get score => $composableBuilder(
    column: $table.score,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get respondedAt => $composableBuilder(
    column: $table.respondedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DailySuggestionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DailySuggestionsTable> {
  $$DailySuggestionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get suggestionId => $composableBuilder(
    column: $table.suggestionId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get logicalDate => $composableBuilder(
    column: $table.logicalDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get cadence =>
      $composableBuilder(column: $table.cadence, builder: (column) => column);

  GeneratedColumn<String> get questId =>
      $composableBuilder(column: $table.questId, builder: (column) => column);

  GeneratedColumn<double> get score =>
      $composableBuilder(column: $table.score, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get respondedAt => $composableBuilder(
    column: $table.respondedAt,
    builder: (column) => column,
  );
}

class $$DailySuggestionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DailySuggestionsTable,
          DailySuggestionRow,
          $$DailySuggestionsTableFilterComposer,
          $$DailySuggestionsTableOrderingComposer,
          $$DailySuggestionsTableAnnotationComposer,
          $$DailySuggestionsTableCreateCompanionBuilder,
          $$DailySuggestionsTableUpdateCompanionBuilder,
          (
            DailySuggestionRow,
            BaseReferences<
              _$AppDatabase,
              $DailySuggestionsTable,
              DailySuggestionRow
            >,
          ),
          DailySuggestionRow,
          PrefetchHooks Function()
        > {
  $$DailySuggestionsTableTableManager(
    _$AppDatabase db,
    $DailySuggestionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DailySuggestionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DailySuggestionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DailySuggestionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> suggestionId = const Value.absent(),
                Value<String> logicalDate = const Value.absent(),
                Value<String> cadence = const Value.absent(),
                Value<String> questId = const Value.absent(),
                Value<double> score = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> respondedAt = const Value.absent(),
              }) => DailySuggestionsCompanion(
                suggestionId: suggestionId,
                logicalDate: logicalDate,
                cadence: cadence,
                questId: questId,
                score: score,
                status: status,
                createdAt: createdAt,
                respondedAt: respondedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> suggestionId = const Value.absent(),
                required String logicalDate,
                required String cadence,
                required String questId,
                required double score,
                Value<String> status = const Value.absent(),
                required DateTime createdAt,
                Value<DateTime?> respondedAt = const Value.absent(),
              }) => DailySuggestionsCompanion.insert(
                suggestionId: suggestionId,
                logicalDate: logicalDate,
                cadence: cadence,
                questId: questId,
                score: score,
                status: status,
                createdAt: createdAt,
                respondedAt: respondedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DailySuggestionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DailySuggestionsTable,
      DailySuggestionRow,
      $$DailySuggestionsTableFilterComposer,
      $$DailySuggestionsTableOrderingComposer,
      $$DailySuggestionsTableAnnotationComposer,
      $$DailySuggestionsTableCreateCompanionBuilder,
      $$DailySuggestionsTableUpdateCompanionBuilder,
      (
        DailySuggestionRow,
        BaseReferences<
          _$AppDatabase,
          $DailySuggestionsTable,
          DailySuggestionRow
        >,
      ),
      DailySuggestionRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$PlayerProfilesTableTableManager get playerProfiles =>
      $$PlayerProfilesTableTableManager(_db, _db.playerProfiles);
  $$EventsTableTableManager get events =>
      $$EventsTableTableManager(_db, _db.events);
  $$CustomQuestsTableTableManager get customQuests =>
      $$CustomQuestsTableTableManager(_db, _db.customQuests);
  $$ActiveQuestsTableTableManager get activeQuests =>
      $$ActiveQuestsTableTableManager(_db, _db.activeQuests);
  $$DailySuggestionsTableTableManager get dailySuggestions =>
      $$DailySuggestionsTableTableManager(_db, _db.dailySuggestions);
}
