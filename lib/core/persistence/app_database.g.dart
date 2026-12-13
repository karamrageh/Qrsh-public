// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $AccountsTableTable extends AccountsTable
    with TableInfo<$AccountsTableTable, AccountsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AccountsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _openingMinorUnitsMeta = const VerificationMeta(
    'openingMinorUnits',
  );
  @override
  late final GeneratedColumn<int> openingMinorUnits = GeneratedColumn<int>(
    'opening_minor_units',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _creditLimitMinorUnitsMeta =
      const VerificationMeta('creditLimitMinorUnits');
  @override
  late final GeneratedColumn<int> creditLimitMinorUnits = GeneratedColumn<int>(
    'credit_limit_minor_units',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _archivedMeta = const VerificationMeta(
    'archived',
  );
  @override
  late final GeneratedColumn<int> archived = GeneratedColumn<int>(
    'archived',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    type,
    kind,
    currency,
    openingMinorUnits,
    creditLimitMinorUnits,
    archived,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'accounts_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<AccountsTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    } else if (isInserting) {
      context.missing(_currencyMeta);
    }
    if (data.containsKey('opening_minor_units')) {
      context.handle(
        _openingMinorUnitsMeta,
        openingMinorUnits.isAcceptableOrUnknown(
          data['opening_minor_units']!,
          _openingMinorUnitsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_openingMinorUnitsMeta);
    }
    if (data.containsKey('credit_limit_minor_units')) {
      context.handle(
        _creditLimitMinorUnitsMeta,
        creditLimitMinorUnits.isAcceptableOrUnknown(
          data['credit_limit_minor_units']!,
          _creditLimitMinorUnitsMeta,
        ),
      );
    }
    if (data.containsKey('archived')) {
      context.handle(
        _archivedMeta,
        archived.isAcceptableOrUnknown(data['archived']!, _archivedMeta),
      );
    } else if (isInserting) {
      context.missing(_archivedMeta);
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
  AccountsTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AccountsTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      openingMinorUnits: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}opening_minor_units'],
      )!,
      creditLimitMinorUnits: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}credit_limit_minor_units'],
      ),
      archived: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}archived'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $AccountsTableTable createAlias(String alias) {
    return $AccountsTableTable(attachedDatabase, alias);
  }
}

class AccountsTableData extends DataClass
    implements Insertable<AccountsTableData> {
  final String id;
  final String name;
  final String type;
  final String kind;
  final String currency;
  final int openingMinorUnits;

  /// The borrowing ceiling on a credit or loan account. Null on accounts that
  /// have none, which is most of them.
  final int? creditLimitMinorUnits;
  final int archived;
  final int createdAt;
  final int updatedAt;
  const AccountsTableData({
    required this.id,
    required this.name,
    required this.type,
    required this.kind,
    required this.currency,
    required this.openingMinorUnits,
    this.creditLimitMinorUnits,
    required this.archived,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['type'] = Variable<String>(type);
    map['kind'] = Variable<String>(kind);
    map['currency'] = Variable<String>(currency);
    map['opening_minor_units'] = Variable<int>(openingMinorUnits);
    if (!nullToAbsent || creditLimitMinorUnits != null) {
      map['credit_limit_minor_units'] = Variable<int>(creditLimitMinorUnits);
    }
    map['archived'] = Variable<int>(archived);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  AccountsTableCompanion toCompanion(bool nullToAbsent) {
    return AccountsTableCompanion(
      id: Value(id),
      name: Value(name),
      type: Value(type),
      kind: Value(kind),
      currency: Value(currency),
      openingMinorUnits: Value(openingMinorUnits),
      creditLimitMinorUnits: creditLimitMinorUnits == null && nullToAbsent
          ? const Value.absent()
          : Value(creditLimitMinorUnits),
      archived: Value(archived),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory AccountsTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AccountsTableData(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      type: serializer.fromJson<String>(json['type']),
      kind: serializer.fromJson<String>(json['kind']),
      currency: serializer.fromJson<String>(json['currency']),
      openingMinorUnits: serializer.fromJson<int>(json['openingMinorUnits']),
      creditLimitMinorUnits: serializer.fromJson<int?>(
        json['creditLimitMinorUnits'],
      ),
      archived: serializer.fromJson<int>(json['archived']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'type': serializer.toJson<String>(type),
      'kind': serializer.toJson<String>(kind),
      'currency': serializer.toJson<String>(currency),
      'openingMinorUnits': serializer.toJson<int>(openingMinorUnits),
      'creditLimitMinorUnits': serializer.toJson<int?>(creditLimitMinorUnits),
      'archived': serializer.toJson<int>(archived),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  AccountsTableData copyWith({
    String? id,
    String? name,
    String? type,
    String? kind,
    String? currency,
    int? openingMinorUnits,
    Value<int?> creditLimitMinorUnits = const Value.absent(),
    int? archived,
    int? createdAt,
    int? updatedAt,
  }) => AccountsTableData(
    id: id ?? this.id,
    name: name ?? this.name,
    type: type ?? this.type,
    kind: kind ?? this.kind,
    currency: currency ?? this.currency,
    openingMinorUnits: openingMinorUnits ?? this.openingMinorUnits,
    creditLimitMinorUnits: creditLimitMinorUnits.present
        ? creditLimitMinorUnits.value
        : this.creditLimitMinorUnits,
    archived: archived ?? this.archived,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  AccountsTableData copyWithCompanion(AccountsTableCompanion data) {
    return AccountsTableData(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      type: data.type.present ? data.type.value : this.type,
      kind: data.kind.present ? data.kind.value : this.kind,
      currency: data.currency.present ? data.currency.value : this.currency,
      openingMinorUnits: data.openingMinorUnits.present
          ? data.openingMinorUnits.value
          : this.openingMinorUnits,
      creditLimitMinorUnits: data.creditLimitMinorUnits.present
          ? data.creditLimitMinorUnits.value
          : this.creditLimitMinorUnits,
      archived: data.archived.present ? data.archived.value : this.archived,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AccountsTableData(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('kind: $kind, ')
          ..write('currency: $currency, ')
          ..write('openingMinorUnits: $openingMinorUnits, ')
          ..write('creditLimitMinorUnits: $creditLimitMinorUnits, ')
          ..write('archived: $archived, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    type,
    kind,
    currency,
    openingMinorUnits,
    creditLimitMinorUnits,
    archived,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AccountsTableData &&
          other.id == this.id &&
          other.name == this.name &&
          other.type == this.type &&
          other.kind == this.kind &&
          other.currency == this.currency &&
          other.openingMinorUnits == this.openingMinorUnits &&
          other.creditLimitMinorUnits == this.creditLimitMinorUnits &&
          other.archived == this.archived &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class AccountsTableCompanion extends UpdateCompanion<AccountsTableData> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> type;
  final Value<String> kind;
  final Value<String> currency;
  final Value<int> openingMinorUnits;
  final Value<int?> creditLimitMinorUnits;
  final Value<int> archived;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const AccountsTableCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.type = const Value.absent(),
    this.kind = const Value.absent(),
    this.currency = const Value.absent(),
    this.openingMinorUnits = const Value.absent(),
    this.creditLimitMinorUnits = const Value.absent(),
    this.archived = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AccountsTableCompanion.insert({
    required String id,
    required String name,
    required String type,
    required String kind,
    required String currency,
    required int openingMinorUnits,
    this.creditLimitMinorUnits = const Value.absent(),
    required int archived,
    required int createdAt,
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       type = Value(type),
       kind = Value(kind),
       currency = Value(currency),
       openingMinorUnits = Value(openingMinorUnits),
       archived = Value(archived),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<AccountsTableData> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? type,
    Expression<String>? kind,
    Expression<String>? currency,
    Expression<int>? openingMinorUnits,
    Expression<int>? creditLimitMinorUnits,
    Expression<int>? archived,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (type != null) 'type': type,
      if (kind != null) 'kind': kind,
      if (currency != null) 'currency': currency,
      if (openingMinorUnits != null) 'opening_minor_units': openingMinorUnits,
      if (creditLimitMinorUnits != null)
        'credit_limit_minor_units': creditLimitMinorUnits,
      if (archived != null) 'archived': archived,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AccountsTableCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? type,
    Value<String>? kind,
    Value<String>? currency,
    Value<int>? openingMinorUnits,
    Value<int?>? creditLimitMinorUnits,
    Value<int>? archived,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return AccountsTableCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      kind: kind ?? this.kind,
      currency: currency ?? this.currency,
      openingMinorUnits: openingMinorUnits ?? this.openingMinorUnits,
      creditLimitMinorUnits:
          creditLimitMinorUnits ?? this.creditLimitMinorUnits,
      archived: archived ?? this.archived,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (openingMinorUnits.present) {
      map['opening_minor_units'] = Variable<int>(openingMinorUnits.value);
    }
    if (creditLimitMinorUnits.present) {
      map['credit_limit_minor_units'] = Variable<int>(
        creditLimitMinorUnits.value,
      );
    }
    if (archived.present) {
      map['archived'] = Variable<int>(archived.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AccountsTableCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('kind: $kind, ')
          ..write('currency: $currency, ')
          ..write('openingMinorUnits: $openingMinorUnits, ')
          ..write('creditLimitMinorUnits: $creditLimitMinorUnits, ')
          ..write('archived: $archived, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CategoriesTableTable extends CategoriesTable
    with TableInfo<$CategoriesTableTable, CategoriesTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CategoriesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _iconMeta = const VerificationMeta('icon');
  @override
  late final GeneratedColumn<String> icon = GeneratedColumn<String>(
    'icon',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, type, icon, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'categories_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<CategoriesTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('icon')) {
      context.handle(
        _iconMeta,
        icon.isAcceptableOrUnknown(data['icon']!, _iconMeta),
      );
    } else if (isInserting) {
      context.missing(_iconMeta);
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
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CategoriesTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CategoriesTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      icon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $CategoriesTableTable createAlias(String alias) {
    return $CategoriesTableTable(attachedDatabase, alias);
  }
}

class CategoriesTableData extends DataClass
    implements Insertable<CategoriesTableData> {
  final String id;
  final String name;
  final String type;
  final String icon;
  final int createdAt;
  const CategoriesTableData({
    required this.id,
    required this.name,
    required this.type,
    required this.icon,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['type'] = Variable<String>(type);
    map['icon'] = Variable<String>(icon);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  CategoriesTableCompanion toCompanion(bool nullToAbsent) {
    return CategoriesTableCompanion(
      id: Value(id),
      name: Value(name),
      type: Value(type),
      icon: Value(icon),
      createdAt: Value(createdAt),
    );
  }

  factory CategoriesTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CategoriesTableData(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      type: serializer.fromJson<String>(json['type']),
      icon: serializer.fromJson<String>(json['icon']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'type': serializer.toJson<String>(type),
      'icon': serializer.toJson<String>(icon),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  CategoriesTableData copyWith({
    String? id,
    String? name,
    String? type,
    String? icon,
    int? createdAt,
  }) => CategoriesTableData(
    id: id ?? this.id,
    name: name ?? this.name,
    type: type ?? this.type,
    icon: icon ?? this.icon,
    createdAt: createdAt ?? this.createdAt,
  );
  CategoriesTableData copyWithCompanion(CategoriesTableCompanion data) {
    return CategoriesTableData(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      type: data.type.present ? data.type.value : this.type,
      icon: data.icon.present ? data.icon.value : this.icon,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CategoriesTableData(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('icon: $icon, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, type, icon, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CategoriesTableData &&
          other.id == this.id &&
          other.name == this.name &&
          other.type == this.type &&
          other.icon == this.icon &&
          other.createdAt == this.createdAt);
}

class CategoriesTableCompanion extends UpdateCompanion<CategoriesTableData> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> type;
  final Value<String> icon;
  final Value<int> createdAt;
  final Value<int> rowid;
  const CategoriesTableCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.type = const Value.absent(),
    this.icon = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CategoriesTableCompanion.insert({
    required String id,
    required String name,
    required String type,
    required String icon,
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       type = Value(type),
       icon = Value(icon),
       createdAt = Value(createdAt);
  static Insertable<CategoriesTableData> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? type,
    Expression<String>? icon,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (type != null) 'type': type,
      if (icon != null) 'icon': icon,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CategoriesTableCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? type,
    Value<String>? icon,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return CategoriesTableCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      icon: icon ?? this.icon,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (icon.present) {
      map['icon'] = Variable<String>(icon.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoriesTableCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('icon: $icon, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TransactionsTableTable extends TransactionsTable
    with TableInfo<$TransactionsTableTable, TransactionsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TransactionsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _signedAmountMeta = const VerificationMeta(
    'signedAmount',
  );
  @override
  late final GeneratedColumn<int> signedAmount = GeneratedColumn<int>(
    'signed_amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<int> date = GeneratedColumn<int>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _accountIdMeta = const VerificationMeta(
    'accountId',
  );
  @override
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
    'account_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _counterpartAccountIdMeta =
      const VerificationMeta('counterpartAccountId');
  @override
  late final GeneratedColumn<String> counterpartAccountId =
      GeneratedColumn<String>(
        'counterpart_account_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
    'category_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _groupMeta = const VerificationMeta('group');
  @override
  late final GeneratedColumn<String> group = GeneratedColumn<String>(
    'group',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _idempotencyKeyMeta = const VerificationMeta(
    'idempotencyKey',
  );
  @override
  late final GeneratedColumn<String> idempotencyKey = GeneratedColumn<String>(
    'idempotency_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    type,
    signedAmount,
    currency,
    date,
    accountId,
    counterpartAccountId,
    categoryId,
    notes,
    group,
    idempotencyKey,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'transactions_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<TransactionsTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('signed_amount')) {
      context.handle(
        _signedAmountMeta,
        signedAmount.isAcceptableOrUnknown(
          data['signed_amount']!,
          _signedAmountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_signedAmountMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    } else if (isInserting) {
      context.missing(_currencyMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    } else if (isInserting) {
      context.missing(_accountIdMeta);
    }
    if (data.containsKey('counterpart_account_id')) {
      context.handle(
        _counterpartAccountIdMeta,
        counterpartAccountId.isAcceptableOrUnknown(
          data['counterpart_account_id']!,
          _counterpartAccountIdMeta,
        ),
      );
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('group')) {
      context.handle(
        _groupMeta,
        group.isAcceptableOrUnknown(data['group']!, _groupMeta),
      );
    }
    if (data.containsKey('idempotency_key')) {
      context.handle(
        _idempotencyKeyMeta,
        idempotencyKey.isAcceptableOrUnknown(
          data['idempotency_key']!,
          _idempotencyKeyMeta,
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
  TransactionsTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TransactionsTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      signedAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}signed_amount'],
      )!,
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}date'],
      )!,
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_id'],
      )!,
      counterpartAccountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}counterpart_account_id'],
      ),
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_id'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      group: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group'],
      ),
      idempotencyKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}idempotency_key'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $TransactionsTableTable createAlias(String alias) {
    return $TransactionsTableTable(attachedDatabase, alias);
  }
}

class TransactionsTableData extends DataClass
    implements Insertable<TransactionsTableData> {
  final String id;
  final String type;
  final int signedAmount;
  final String currency;
  final int date;
  final String accountId;
  final String? counterpartAccountId;
  final String? categoryId;
  final String? notes;
  final String? group;
  final String? idempotencyKey;
  final int createdAt;
  final int updatedAt;
  const TransactionsTableData({
    required this.id,
    required this.type,
    required this.signedAmount,
    required this.currency,
    required this.date,
    required this.accountId,
    this.counterpartAccountId,
    this.categoryId,
    this.notes,
    this.group,
    this.idempotencyKey,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['type'] = Variable<String>(type);
    map['signed_amount'] = Variable<int>(signedAmount);
    map['currency'] = Variable<String>(currency);
    map['date'] = Variable<int>(date);
    map['account_id'] = Variable<String>(accountId);
    if (!nullToAbsent || counterpartAccountId != null) {
      map['counterpart_account_id'] = Variable<String>(counterpartAccountId);
    }
    if (!nullToAbsent || categoryId != null) {
      map['category_id'] = Variable<String>(categoryId);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || group != null) {
      map['group'] = Variable<String>(group);
    }
    if (!nullToAbsent || idempotencyKey != null) {
      map['idempotency_key'] = Variable<String>(idempotencyKey);
    }
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  TransactionsTableCompanion toCompanion(bool nullToAbsent) {
    return TransactionsTableCompanion(
      id: Value(id),
      type: Value(type),
      signedAmount: Value(signedAmount),
      currency: Value(currency),
      date: Value(date),
      accountId: Value(accountId),
      counterpartAccountId: counterpartAccountId == null && nullToAbsent
          ? const Value.absent()
          : Value(counterpartAccountId),
      categoryId: categoryId == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryId),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      group: group == null && nullToAbsent
          ? const Value.absent()
          : Value(group),
      idempotencyKey: idempotencyKey == null && nullToAbsent
          ? const Value.absent()
          : Value(idempotencyKey),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory TransactionsTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TransactionsTableData(
      id: serializer.fromJson<String>(json['id']),
      type: serializer.fromJson<String>(json['type']),
      signedAmount: serializer.fromJson<int>(json['signedAmount']),
      currency: serializer.fromJson<String>(json['currency']),
      date: serializer.fromJson<int>(json['date']),
      accountId: serializer.fromJson<String>(json['accountId']),
      counterpartAccountId: serializer.fromJson<String?>(
        json['counterpartAccountId'],
      ),
      categoryId: serializer.fromJson<String?>(json['categoryId']),
      notes: serializer.fromJson<String?>(json['notes']),
      group: serializer.fromJson<String?>(json['group']),
      idempotencyKey: serializer.fromJson<String?>(json['idempotencyKey']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'type': serializer.toJson<String>(type),
      'signedAmount': serializer.toJson<int>(signedAmount),
      'currency': serializer.toJson<String>(currency),
      'date': serializer.toJson<int>(date),
      'accountId': serializer.toJson<String>(accountId),
      'counterpartAccountId': serializer.toJson<String?>(counterpartAccountId),
      'categoryId': serializer.toJson<String?>(categoryId),
      'notes': serializer.toJson<String?>(notes),
      'group': serializer.toJson<String?>(group),
      'idempotencyKey': serializer.toJson<String?>(idempotencyKey),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  TransactionsTableData copyWith({
    String? id,
    String? type,
    int? signedAmount,
    String? currency,
    int? date,
    String? accountId,
    Value<String?> counterpartAccountId = const Value.absent(),
    Value<String?> categoryId = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    Value<String?> group = const Value.absent(),
    Value<String?> idempotencyKey = const Value.absent(),
    int? createdAt,
    int? updatedAt,
  }) => TransactionsTableData(
    id: id ?? this.id,
    type: type ?? this.type,
    signedAmount: signedAmount ?? this.signedAmount,
    currency: currency ?? this.currency,
    date: date ?? this.date,
    accountId: accountId ?? this.accountId,
    counterpartAccountId: counterpartAccountId.present
        ? counterpartAccountId.value
        : this.counterpartAccountId,
    categoryId: categoryId.present ? categoryId.value : this.categoryId,
    notes: notes.present ? notes.value : this.notes,
    group: group.present ? group.value : this.group,
    idempotencyKey: idempotencyKey.present
        ? idempotencyKey.value
        : this.idempotencyKey,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  TransactionsTableData copyWithCompanion(TransactionsTableCompanion data) {
    return TransactionsTableData(
      id: data.id.present ? data.id.value : this.id,
      type: data.type.present ? data.type.value : this.type,
      signedAmount: data.signedAmount.present
          ? data.signedAmount.value
          : this.signedAmount,
      currency: data.currency.present ? data.currency.value : this.currency,
      date: data.date.present ? data.date.value : this.date,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      counterpartAccountId: data.counterpartAccountId.present
          ? data.counterpartAccountId.value
          : this.counterpartAccountId,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      notes: data.notes.present ? data.notes.value : this.notes,
      group: data.group.present ? data.group.value : this.group,
      idempotencyKey: data.idempotencyKey.present
          ? data.idempotencyKey.value
          : this.idempotencyKey,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TransactionsTableData(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('signedAmount: $signedAmount, ')
          ..write('currency: $currency, ')
          ..write('date: $date, ')
          ..write('accountId: $accountId, ')
          ..write('counterpartAccountId: $counterpartAccountId, ')
          ..write('categoryId: $categoryId, ')
          ..write('notes: $notes, ')
          ..write('group: $group, ')
          ..write('idempotencyKey: $idempotencyKey, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    type,
    signedAmount,
    currency,
    date,
    accountId,
    counterpartAccountId,
    categoryId,
    notes,
    group,
    idempotencyKey,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TransactionsTableData &&
          other.id == this.id &&
          other.type == this.type &&
          other.signedAmount == this.signedAmount &&
          other.currency == this.currency &&
          other.date == this.date &&
          other.accountId == this.accountId &&
          other.counterpartAccountId == this.counterpartAccountId &&
          other.categoryId == this.categoryId &&
          other.notes == this.notes &&
          other.group == this.group &&
          other.idempotencyKey == this.idempotencyKey &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class TransactionsTableCompanion
    extends UpdateCompanion<TransactionsTableData> {
  final Value<String> id;
  final Value<String> type;
  final Value<int> signedAmount;
  final Value<String> currency;
  final Value<int> date;
  final Value<String> accountId;
  final Value<String?> counterpartAccountId;
  final Value<String?> categoryId;
  final Value<String?> notes;
  final Value<String?> group;
  final Value<String?> idempotencyKey;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const TransactionsTableCompanion({
    this.id = const Value.absent(),
    this.type = const Value.absent(),
    this.signedAmount = const Value.absent(),
    this.currency = const Value.absent(),
    this.date = const Value.absent(),
    this.accountId = const Value.absent(),
    this.counterpartAccountId = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.notes = const Value.absent(),
    this.group = const Value.absent(),
    this.idempotencyKey = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TransactionsTableCompanion.insert({
    required String id,
    required String type,
    required int signedAmount,
    required String currency,
    required int date,
    required String accountId,
    this.counterpartAccountId = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.notes = const Value.absent(),
    this.group = const Value.absent(),
    this.idempotencyKey = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       type = Value(type),
       signedAmount = Value(signedAmount),
       currency = Value(currency),
       date = Value(date),
       accountId = Value(accountId),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<TransactionsTableData> custom({
    Expression<String>? id,
    Expression<String>? type,
    Expression<int>? signedAmount,
    Expression<String>? currency,
    Expression<int>? date,
    Expression<String>? accountId,
    Expression<String>? counterpartAccountId,
    Expression<String>? categoryId,
    Expression<String>? notes,
    Expression<String>? group,
    Expression<String>? idempotencyKey,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (type != null) 'type': type,
      if (signedAmount != null) 'signed_amount': signedAmount,
      if (currency != null) 'currency': currency,
      if (date != null) 'date': date,
      if (accountId != null) 'account_id': accountId,
      if (counterpartAccountId != null)
        'counterpart_account_id': counterpartAccountId,
      if (categoryId != null) 'category_id': categoryId,
      if (notes != null) 'notes': notes,
      if (group != null) 'group': group,
      if (idempotencyKey != null) 'idempotency_key': idempotencyKey,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TransactionsTableCompanion copyWith({
    Value<String>? id,
    Value<String>? type,
    Value<int>? signedAmount,
    Value<String>? currency,
    Value<int>? date,
    Value<String>? accountId,
    Value<String?>? counterpartAccountId,
    Value<String?>? categoryId,
    Value<String?>? notes,
    Value<String?>? group,
    Value<String?>? idempotencyKey,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return TransactionsTableCompanion(
      id: id ?? this.id,
      type: type ?? this.type,
      signedAmount: signedAmount ?? this.signedAmount,
      currency: currency ?? this.currency,
      date: date ?? this.date,
      accountId: accountId ?? this.accountId,
      counterpartAccountId: counterpartAccountId ?? this.counterpartAccountId,
      categoryId: categoryId ?? this.categoryId,
      notes: notes ?? this.notes,
      group: group ?? this.group,
      idempotencyKey: idempotencyKey ?? this.idempotencyKey,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (signedAmount.present) {
      map['signed_amount'] = Variable<int>(signedAmount.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (date.present) {
      map['date'] = Variable<int>(date.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (counterpartAccountId.present) {
      map['counterpart_account_id'] = Variable<String>(
        counterpartAccountId.value,
      );
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (group.present) {
      map['group'] = Variable<String>(group.value);
    }
    if (idempotencyKey.present) {
      map['idempotency_key'] = Variable<String>(idempotencyKey.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TransactionsTableCompanion(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('signedAmount: $signedAmount, ')
          ..write('currency: $currency, ')
          ..write('date: $date, ')
          ..write('accountId: $accountId, ')
          ..write('counterpartAccountId: $counterpartAccountId, ')
          ..write('categoryId: $categoryId, ')
          ..write('notes: $notes, ')
          ..write('group: $group, ')
          ..write('idempotencyKey: $idempotencyKey, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AssetsTableTable extends AssetsTable
    with TableInfo<$AssetsTableTable, AssetsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AssetsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _quantityMeta = const VerificationMeta(
    'quantity',
  );
  @override
  late final GeneratedColumn<int> quantity = GeneratedColumn<int>(
    'quantity',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  @override
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
    'unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _purchaseCostMinorUnitsMeta =
      const VerificationMeta('purchaseCostMinorUnits');
  @override
  late final GeneratedColumn<int> purchaseCostMinorUnits = GeneratedColumn<int>(
    'purchase_cost_minor_units',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _purchaseDateMeta = const VerificationMeta(
    'purchaseDate',
  );
  @override
  late final GeneratedColumn<int> purchaseDate = GeneratedColumn<int>(
    'purchase_date',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _archivedMeta = const VerificationMeta(
    'archived',
  );
  @override
  late final GeneratedColumn<int> archived = GeneratedColumn<int>(
    'archived',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    type,
    quantity,
    unit,
    purchaseCostMinorUnits,
    purchaseDate,
    currency,
    notes,
    archived,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'assets_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<AssetsTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    } else if (isInserting) {
      context.missing(_quantityMeta);
    }
    if (data.containsKey('unit')) {
      context.handle(
        _unitMeta,
        unit.isAcceptableOrUnknown(data['unit']!, _unitMeta),
      );
    } else if (isInserting) {
      context.missing(_unitMeta);
    }
    if (data.containsKey('purchase_cost_minor_units')) {
      context.handle(
        _purchaseCostMinorUnitsMeta,
        purchaseCostMinorUnits.isAcceptableOrUnknown(
          data['purchase_cost_minor_units']!,
          _purchaseCostMinorUnitsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_purchaseCostMinorUnitsMeta);
    }
    if (data.containsKey('purchase_date')) {
      context.handle(
        _purchaseDateMeta,
        purchaseDate.isAcceptableOrUnknown(
          data['purchase_date']!,
          _purchaseDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_purchaseDateMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    } else if (isInserting) {
      context.missing(_currencyMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('archived')) {
      context.handle(
        _archivedMeta,
        archived.isAcceptableOrUnknown(data['archived']!, _archivedMeta),
      );
    } else if (isInserting) {
      context.missing(_archivedMeta);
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
  AssetsTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AssetsTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantity'],
      )!,
      unit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit'],
      )!,
      purchaseCostMinorUnits: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}purchase_cost_minor_units'],
      )!,
      purchaseDate: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}purchase_date'],
      )!,
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      archived: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}archived'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $AssetsTableTable createAlias(String alias) {
    return $AssetsTableTable(attachedDatabase, alias);
  }
}

class AssetsTableData extends DataClass implements Insertable<AssetsTableData> {
  final String id;
  final String name;
  final String type;

  /// Quantity scaled by 10^4 (for example 50 grams is `500000`).
  final int quantity;
  final String unit;
  final int purchaseCostMinorUnits;
  final int purchaseDate;
  final String currency;
  final String? notes;
  final int archived;
  final int createdAt;
  final int updatedAt;
  const AssetsTableData({
    required this.id,
    required this.name,
    required this.type,
    required this.quantity,
    required this.unit,
    required this.purchaseCostMinorUnits,
    required this.purchaseDate,
    required this.currency,
    this.notes,
    required this.archived,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['type'] = Variable<String>(type);
    map['quantity'] = Variable<int>(quantity);
    map['unit'] = Variable<String>(unit);
    map['purchase_cost_minor_units'] = Variable<int>(purchaseCostMinorUnits);
    map['purchase_date'] = Variable<int>(purchaseDate);
    map['currency'] = Variable<String>(currency);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['archived'] = Variable<int>(archived);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  AssetsTableCompanion toCompanion(bool nullToAbsent) {
    return AssetsTableCompanion(
      id: Value(id),
      name: Value(name),
      type: Value(type),
      quantity: Value(quantity),
      unit: Value(unit),
      purchaseCostMinorUnits: Value(purchaseCostMinorUnits),
      purchaseDate: Value(purchaseDate),
      currency: Value(currency),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      archived: Value(archived),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory AssetsTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AssetsTableData(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      type: serializer.fromJson<String>(json['type']),
      quantity: serializer.fromJson<int>(json['quantity']),
      unit: serializer.fromJson<String>(json['unit']),
      purchaseCostMinorUnits: serializer.fromJson<int>(
        json['purchaseCostMinorUnits'],
      ),
      purchaseDate: serializer.fromJson<int>(json['purchaseDate']),
      currency: serializer.fromJson<String>(json['currency']),
      notes: serializer.fromJson<String?>(json['notes']),
      archived: serializer.fromJson<int>(json['archived']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'type': serializer.toJson<String>(type),
      'quantity': serializer.toJson<int>(quantity),
      'unit': serializer.toJson<String>(unit),
      'purchaseCostMinorUnits': serializer.toJson<int>(purchaseCostMinorUnits),
      'purchaseDate': serializer.toJson<int>(purchaseDate),
      'currency': serializer.toJson<String>(currency),
      'notes': serializer.toJson<String?>(notes),
      'archived': serializer.toJson<int>(archived),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  AssetsTableData copyWith({
    String? id,
    String? name,
    String? type,
    int? quantity,
    String? unit,
    int? purchaseCostMinorUnits,
    int? purchaseDate,
    String? currency,
    Value<String?> notes = const Value.absent(),
    int? archived,
    int? createdAt,
    int? updatedAt,
  }) => AssetsTableData(
    id: id ?? this.id,
    name: name ?? this.name,
    type: type ?? this.type,
    quantity: quantity ?? this.quantity,
    unit: unit ?? this.unit,
    purchaseCostMinorUnits:
        purchaseCostMinorUnits ?? this.purchaseCostMinorUnits,
    purchaseDate: purchaseDate ?? this.purchaseDate,
    currency: currency ?? this.currency,
    notes: notes.present ? notes.value : this.notes,
    archived: archived ?? this.archived,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  AssetsTableData copyWithCompanion(AssetsTableCompanion data) {
    return AssetsTableData(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      type: data.type.present ? data.type.value : this.type,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      unit: data.unit.present ? data.unit.value : this.unit,
      purchaseCostMinorUnits: data.purchaseCostMinorUnits.present
          ? data.purchaseCostMinorUnits.value
          : this.purchaseCostMinorUnits,
      purchaseDate: data.purchaseDate.present
          ? data.purchaseDate.value
          : this.purchaseDate,
      currency: data.currency.present ? data.currency.value : this.currency,
      notes: data.notes.present ? data.notes.value : this.notes,
      archived: data.archived.present ? data.archived.value : this.archived,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AssetsTableData(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('quantity: $quantity, ')
          ..write('unit: $unit, ')
          ..write('purchaseCostMinorUnits: $purchaseCostMinorUnits, ')
          ..write('purchaseDate: $purchaseDate, ')
          ..write('currency: $currency, ')
          ..write('notes: $notes, ')
          ..write('archived: $archived, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    type,
    quantity,
    unit,
    purchaseCostMinorUnits,
    purchaseDate,
    currency,
    notes,
    archived,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AssetsTableData &&
          other.id == this.id &&
          other.name == this.name &&
          other.type == this.type &&
          other.quantity == this.quantity &&
          other.unit == this.unit &&
          other.purchaseCostMinorUnits == this.purchaseCostMinorUnits &&
          other.purchaseDate == this.purchaseDate &&
          other.currency == this.currency &&
          other.notes == this.notes &&
          other.archived == this.archived &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class AssetsTableCompanion extends UpdateCompanion<AssetsTableData> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> type;
  final Value<int> quantity;
  final Value<String> unit;
  final Value<int> purchaseCostMinorUnits;
  final Value<int> purchaseDate;
  final Value<String> currency;
  final Value<String?> notes;
  final Value<int> archived;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const AssetsTableCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.type = const Value.absent(),
    this.quantity = const Value.absent(),
    this.unit = const Value.absent(),
    this.purchaseCostMinorUnits = const Value.absent(),
    this.purchaseDate = const Value.absent(),
    this.currency = const Value.absent(),
    this.notes = const Value.absent(),
    this.archived = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AssetsTableCompanion.insert({
    required String id,
    required String name,
    required String type,
    required int quantity,
    required String unit,
    required int purchaseCostMinorUnits,
    required int purchaseDate,
    required String currency,
    this.notes = const Value.absent(),
    required int archived,
    required int createdAt,
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       type = Value(type),
       quantity = Value(quantity),
       unit = Value(unit),
       purchaseCostMinorUnits = Value(purchaseCostMinorUnits),
       purchaseDate = Value(purchaseDate),
       currency = Value(currency),
       archived = Value(archived),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<AssetsTableData> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? type,
    Expression<int>? quantity,
    Expression<String>? unit,
    Expression<int>? purchaseCostMinorUnits,
    Expression<int>? purchaseDate,
    Expression<String>? currency,
    Expression<String>? notes,
    Expression<int>? archived,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (type != null) 'type': type,
      if (quantity != null) 'quantity': quantity,
      if (unit != null) 'unit': unit,
      if (purchaseCostMinorUnits != null)
        'purchase_cost_minor_units': purchaseCostMinorUnits,
      if (purchaseDate != null) 'purchase_date': purchaseDate,
      if (currency != null) 'currency': currency,
      if (notes != null) 'notes': notes,
      if (archived != null) 'archived': archived,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AssetsTableCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? type,
    Value<int>? quantity,
    Value<String>? unit,
    Value<int>? purchaseCostMinorUnits,
    Value<int>? purchaseDate,
    Value<String>? currency,
    Value<String?>? notes,
    Value<int>? archived,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return AssetsTableCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      purchaseCostMinorUnits:
          purchaseCostMinorUnits ?? this.purchaseCostMinorUnits,
      purchaseDate: purchaseDate ?? this.purchaseDate,
      currency: currency ?? this.currency,
      notes: notes ?? this.notes,
      archived: archived ?? this.archived,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<int>(quantity.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
    }
    if (purchaseCostMinorUnits.present) {
      map['purchase_cost_minor_units'] = Variable<int>(
        purchaseCostMinorUnits.value,
      );
    }
    if (purchaseDate.present) {
      map['purchase_date'] = Variable<int>(purchaseDate.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (archived.present) {
      map['archived'] = Variable<int>(archived.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AssetsTableCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('quantity: $quantity, ')
          ..write('unit: $unit, ')
          ..write('purchaseCostMinorUnits: $purchaseCostMinorUnits, ')
          ..write('purchaseDate: $purchaseDate, ')
          ..write('currency: $currency, ')
          ..write('notes: $notes, ')
          ..write('archived: $archived, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AssetValuationsTableTable extends AssetValuationsTable
    with TableInfo<$AssetValuationsTableTable, AssetValuationsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AssetValuationsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _assetIdMeta = const VerificationMeta(
    'assetId',
  );
  @override
  late final GeneratedColumn<String> assetId = GeneratedColumn<String>(
    'asset_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMinorUnitsMeta = const VerificationMeta(
    'valueMinorUnits',
  );
  @override
  late final GeneratedColumn<int> valueMinorUnits = GeneratedColumn<int>(
    'value_minor_units',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valuedAtMeta = const VerificationMeta(
    'valuedAt',
  );
  @override
  late final GeneratedColumn<int> valuedAt = GeneratedColumn<int>(
    'valued_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    assetId,
    valueMinorUnits,
    currency,
    valuedAt,
    notes,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'asset_valuations_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<AssetValuationsTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('asset_id')) {
      context.handle(
        _assetIdMeta,
        assetId.isAcceptableOrUnknown(data['asset_id']!, _assetIdMeta),
      );
    } else if (isInserting) {
      context.missing(_assetIdMeta);
    }
    if (data.containsKey('value_minor_units')) {
      context.handle(
        _valueMinorUnitsMeta,
        valueMinorUnits.isAcceptableOrUnknown(
          data['value_minor_units']!,
          _valueMinorUnitsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_valueMinorUnitsMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    } else if (isInserting) {
      context.missing(_currencyMeta);
    }
    if (data.containsKey('valued_at')) {
      context.handle(
        _valuedAtMeta,
        valuedAt.isAcceptableOrUnknown(data['valued_at']!, _valuedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_valuedAtMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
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
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {assetId, valuedAt},
  ];
  @override
  AssetValuationsTableData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AssetValuationsTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      assetId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}asset_id'],
      )!,
      valueMinorUnits: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}value_minor_units'],
      )!,
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      valuedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}valued_at'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $AssetValuationsTableTable createAlias(String alias) {
    return $AssetValuationsTableTable(attachedDatabase, alias);
  }
}

class AssetValuationsTableData extends DataClass
    implements Insertable<AssetValuationsTableData> {
  final String id;
  final String assetId;
  final int valueMinorUnits;
  final String currency;
  final int valuedAt;
  final String? notes;
  final int createdAt;
  final int updatedAt;
  const AssetValuationsTableData({
    required this.id,
    required this.assetId,
    required this.valueMinorUnits,
    required this.currency,
    required this.valuedAt,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['asset_id'] = Variable<String>(assetId);
    map['value_minor_units'] = Variable<int>(valueMinorUnits);
    map['currency'] = Variable<String>(currency);
    map['valued_at'] = Variable<int>(valuedAt);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  AssetValuationsTableCompanion toCompanion(bool nullToAbsent) {
    return AssetValuationsTableCompanion(
      id: Value(id),
      assetId: Value(assetId),
      valueMinorUnits: Value(valueMinorUnits),
      currency: Value(currency),
      valuedAt: Value(valuedAt),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory AssetValuationsTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AssetValuationsTableData(
      id: serializer.fromJson<String>(json['id']),
      assetId: serializer.fromJson<String>(json['assetId']),
      valueMinorUnits: serializer.fromJson<int>(json['valueMinorUnits']),
      currency: serializer.fromJson<String>(json['currency']),
      valuedAt: serializer.fromJson<int>(json['valuedAt']),
      notes: serializer.fromJson<String?>(json['notes']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'assetId': serializer.toJson<String>(assetId),
      'valueMinorUnits': serializer.toJson<int>(valueMinorUnits),
      'currency': serializer.toJson<String>(currency),
      'valuedAt': serializer.toJson<int>(valuedAt),
      'notes': serializer.toJson<String?>(notes),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  AssetValuationsTableData copyWith({
    String? id,
    String? assetId,
    int? valueMinorUnits,
    String? currency,
    int? valuedAt,
    Value<String?> notes = const Value.absent(),
    int? createdAt,
    int? updatedAt,
  }) => AssetValuationsTableData(
    id: id ?? this.id,
    assetId: assetId ?? this.assetId,
    valueMinorUnits: valueMinorUnits ?? this.valueMinorUnits,
    currency: currency ?? this.currency,
    valuedAt: valuedAt ?? this.valuedAt,
    notes: notes.present ? notes.value : this.notes,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  AssetValuationsTableData copyWithCompanion(
    AssetValuationsTableCompanion data,
  ) {
    return AssetValuationsTableData(
      id: data.id.present ? data.id.value : this.id,
      assetId: data.assetId.present ? data.assetId.value : this.assetId,
      valueMinorUnits: data.valueMinorUnits.present
          ? data.valueMinorUnits.value
          : this.valueMinorUnits,
      currency: data.currency.present ? data.currency.value : this.currency,
      valuedAt: data.valuedAt.present ? data.valuedAt.value : this.valuedAt,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AssetValuationsTableData(')
          ..write('id: $id, ')
          ..write('assetId: $assetId, ')
          ..write('valueMinorUnits: $valueMinorUnits, ')
          ..write('currency: $currency, ')
          ..write('valuedAt: $valuedAt, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    assetId,
    valueMinorUnits,
    currency,
    valuedAt,
    notes,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AssetValuationsTableData &&
          other.id == this.id &&
          other.assetId == this.assetId &&
          other.valueMinorUnits == this.valueMinorUnits &&
          other.currency == this.currency &&
          other.valuedAt == this.valuedAt &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class AssetValuationsTableCompanion
    extends UpdateCompanion<AssetValuationsTableData> {
  final Value<String> id;
  final Value<String> assetId;
  final Value<int> valueMinorUnits;
  final Value<String> currency;
  final Value<int> valuedAt;
  final Value<String?> notes;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const AssetValuationsTableCompanion({
    this.id = const Value.absent(),
    this.assetId = const Value.absent(),
    this.valueMinorUnits = const Value.absent(),
    this.currency = const Value.absent(),
    this.valuedAt = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AssetValuationsTableCompanion.insert({
    required String id,
    required String assetId,
    required int valueMinorUnits,
    required String currency,
    required int valuedAt,
    this.notes = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       assetId = Value(assetId),
       valueMinorUnits = Value(valueMinorUnits),
       currency = Value(currency),
       valuedAt = Value(valuedAt),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<AssetValuationsTableData> custom({
    Expression<String>? id,
    Expression<String>? assetId,
    Expression<int>? valueMinorUnits,
    Expression<String>? currency,
    Expression<int>? valuedAt,
    Expression<String>? notes,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (assetId != null) 'asset_id': assetId,
      if (valueMinorUnits != null) 'value_minor_units': valueMinorUnits,
      if (currency != null) 'currency': currency,
      if (valuedAt != null) 'valued_at': valuedAt,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AssetValuationsTableCompanion copyWith({
    Value<String>? id,
    Value<String>? assetId,
    Value<int>? valueMinorUnits,
    Value<String>? currency,
    Value<int>? valuedAt,
    Value<String?>? notes,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return AssetValuationsTableCompanion(
      id: id ?? this.id,
      assetId: assetId ?? this.assetId,
      valueMinorUnits: valueMinorUnits ?? this.valueMinorUnits,
      currency: currency ?? this.currency,
      valuedAt: valuedAt ?? this.valuedAt,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (assetId.present) {
      map['asset_id'] = Variable<String>(assetId.value);
    }
    if (valueMinorUnits.present) {
      map['value_minor_units'] = Variable<int>(valueMinorUnits.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (valuedAt.present) {
      map['valued_at'] = Variable<int>(valuedAt.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AssetValuationsTableCompanion(')
          ..write('id: $id, ')
          ..write('assetId: $assetId, ')
          ..write('valueMinorUnits: $valueMinorUnits, ')
          ..write('currency: $currency, ')
          ..write('valuedAt: $valuedAt, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $XpEventsTableTable extends XpEventsTable
    with TableInfo<$XpEventsTableTable, XpEventsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $XpEventsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _eventKeyMeta = const VerificationMeta(
    'eventKey',
  );
  @override
  late final GeneratedColumn<String> eventKey = GeneratedColumn<String>(
    'event_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _xpMeta = const VerificationMeta('xp');
  @override
  late final GeneratedColumn<int> xp = GeneratedColumn<int>(
    'xp',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _occurredAtMeta = const VerificationMeta(
    'occurredAt',
  );
  @override
  late final GeneratedColumn<int> occurredAt = GeneratedColumn<int>(
    'occurred_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    eventKey,
    xp,
    source,
    occurredAt,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'xp_events_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<XpEventsTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('event_key')) {
      context.handle(
        _eventKeyMeta,
        eventKey.isAcceptableOrUnknown(data['event_key']!, _eventKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_eventKeyMeta);
    }
    if (data.containsKey('xp')) {
      context.handle(_xpMeta, xp.isAcceptableOrUnknown(data['xp']!, _xpMeta));
    } else if (isInserting) {
      context.missing(_xpMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('occurred_at')) {
      context.handle(
        _occurredAtMeta,
        occurredAt.isAcceptableOrUnknown(data['occurred_at']!, _occurredAtMeta),
      );
    } else if (isInserting) {
      context.missing(_occurredAtMeta);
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
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  XpEventsTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return XpEventsTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      eventKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_key'],
      )!,
      xp: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}xp'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      occurredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}occurred_at'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $XpEventsTableTable createAlias(String alias) {
    return $XpEventsTableTable(attachedDatabase, alias);
  }
}

class XpEventsTableData extends DataClass
    implements Insertable<XpEventsTableData> {
  final String id;
  final String eventKey;
  final int xp;
  final String source;
  final int occurredAt;
  final int createdAt;
  const XpEventsTableData({
    required this.id,
    required this.eventKey,
    required this.xp,
    required this.source,
    required this.occurredAt,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['event_key'] = Variable<String>(eventKey);
    map['xp'] = Variable<int>(xp);
    map['source'] = Variable<String>(source);
    map['occurred_at'] = Variable<int>(occurredAt);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  XpEventsTableCompanion toCompanion(bool nullToAbsent) {
    return XpEventsTableCompanion(
      id: Value(id),
      eventKey: Value(eventKey),
      xp: Value(xp),
      source: Value(source),
      occurredAt: Value(occurredAt),
      createdAt: Value(createdAt),
    );
  }

  factory XpEventsTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return XpEventsTableData(
      id: serializer.fromJson<String>(json['id']),
      eventKey: serializer.fromJson<String>(json['eventKey']),
      xp: serializer.fromJson<int>(json['xp']),
      source: serializer.fromJson<String>(json['source']),
      occurredAt: serializer.fromJson<int>(json['occurredAt']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'eventKey': serializer.toJson<String>(eventKey),
      'xp': serializer.toJson<int>(xp),
      'source': serializer.toJson<String>(source),
      'occurredAt': serializer.toJson<int>(occurredAt),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  XpEventsTableData copyWith({
    String? id,
    String? eventKey,
    int? xp,
    String? source,
    int? occurredAt,
    int? createdAt,
  }) => XpEventsTableData(
    id: id ?? this.id,
    eventKey: eventKey ?? this.eventKey,
    xp: xp ?? this.xp,
    source: source ?? this.source,
    occurredAt: occurredAt ?? this.occurredAt,
    createdAt: createdAt ?? this.createdAt,
  );
  XpEventsTableData copyWithCompanion(XpEventsTableCompanion data) {
    return XpEventsTableData(
      id: data.id.present ? data.id.value : this.id,
      eventKey: data.eventKey.present ? data.eventKey.value : this.eventKey,
      xp: data.xp.present ? data.xp.value : this.xp,
      source: data.source.present ? data.source.value : this.source,
      occurredAt: data.occurredAt.present
          ? data.occurredAt.value
          : this.occurredAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('XpEventsTableData(')
          ..write('id: $id, ')
          ..write('eventKey: $eventKey, ')
          ..write('xp: $xp, ')
          ..write('source: $source, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, eventKey, xp, source, occurredAt, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is XpEventsTableData &&
          other.id == this.id &&
          other.eventKey == this.eventKey &&
          other.xp == this.xp &&
          other.source == this.source &&
          other.occurredAt == this.occurredAt &&
          other.createdAt == this.createdAt);
}

class XpEventsTableCompanion extends UpdateCompanion<XpEventsTableData> {
  final Value<String> id;
  final Value<String> eventKey;
  final Value<int> xp;
  final Value<String> source;
  final Value<int> occurredAt;
  final Value<int> createdAt;
  final Value<int> rowid;
  const XpEventsTableCompanion({
    this.id = const Value.absent(),
    this.eventKey = const Value.absent(),
    this.xp = const Value.absent(),
    this.source = const Value.absent(),
    this.occurredAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  XpEventsTableCompanion.insert({
    required String id,
    required String eventKey,
    required int xp,
    required String source,
    required int occurredAt,
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       eventKey = Value(eventKey),
       xp = Value(xp),
       source = Value(source),
       occurredAt = Value(occurredAt),
       createdAt = Value(createdAt);
  static Insertable<XpEventsTableData> custom({
    Expression<String>? id,
    Expression<String>? eventKey,
    Expression<int>? xp,
    Expression<String>? source,
    Expression<int>? occurredAt,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (eventKey != null) 'event_key': eventKey,
      if (xp != null) 'xp': xp,
      if (source != null) 'source': source,
      if (occurredAt != null) 'occurred_at': occurredAt,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  XpEventsTableCompanion copyWith({
    Value<String>? id,
    Value<String>? eventKey,
    Value<int>? xp,
    Value<String>? source,
    Value<int>? occurredAt,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return XpEventsTableCompanion(
      id: id ?? this.id,
      eventKey: eventKey ?? this.eventKey,
      xp: xp ?? this.xp,
      source: source ?? this.source,
      occurredAt: occurredAt ?? this.occurredAt,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (eventKey.present) {
      map['event_key'] = Variable<String>(eventKey.value);
    }
    if (xp.present) {
      map['xp'] = Variable<int>(xp.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (occurredAt.present) {
      map['occurred_at'] = Variable<int>(occurredAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('XpEventsTableCompanion(')
          ..write('id: $id, ')
          ..write('eventKey: $eventKey, ')
          ..write('xp: $xp, ')
          ..write('source: $source, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AchievementUnlocksTableTable extends AchievementUnlocksTable
    with TableInfo<$AchievementUnlocksTableTable, AchievementUnlocksTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AchievementUnlocksTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _achievementIdMeta = const VerificationMeta(
    'achievementId',
  );
  @override
  late final GeneratedColumn<String> achievementId = GeneratedColumn<String>(
    'achievement_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _xpAwardedMeta = const VerificationMeta(
    'xpAwarded',
  );
  @override
  late final GeneratedColumn<int> xpAwarded = GeneratedColumn<int>(
    'xp_awarded',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unlockedAtMeta = const VerificationMeta(
    'unlockedAt',
  );
  @override
  late final GeneratedColumn<int> unlockedAt = GeneratedColumn<int>(
    'unlocked_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    achievementId,
    xpAwarded,
    unlockedAt,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'achievement_unlocks_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<AchievementUnlocksTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('achievement_id')) {
      context.handle(
        _achievementIdMeta,
        achievementId.isAcceptableOrUnknown(
          data['achievement_id']!,
          _achievementIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_achievementIdMeta);
    }
    if (data.containsKey('xp_awarded')) {
      context.handle(
        _xpAwardedMeta,
        xpAwarded.isAcceptableOrUnknown(data['xp_awarded']!, _xpAwardedMeta),
      );
    } else if (isInserting) {
      context.missing(_xpAwardedMeta);
    }
    if (data.containsKey('unlocked_at')) {
      context.handle(
        _unlockedAtMeta,
        unlockedAt.isAcceptableOrUnknown(data['unlocked_at']!, _unlockedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_unlockedAtMeta);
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
  Set<GeneratedColumn> get $primaryKey => {achievementId};
  @override
  AchievementUnlocksTableData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AchievementUnlocksTableData(
      achievementId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}achievement_id'],
      )!,
      xpAwarded: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}xp_awarded'],
      )!,
      unlockedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}unlocked_at'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $AchievementUnlocksTableTable createAlias(String alias) {
    return $AchievementUnlocksTableTable(attachedDatabase, alias);
  }
}

class AchievementUnlocksTableData extends DataClass
    implements Insertable<AchievementUnlocksTableData> {
  final String achievementId;
  final int xpAwarded;
  final int unlockedAt;
  final int createdAt;
  const AchievementUnlocksTableData({
    required this.achievementId,
    required this.xpAwarded,
    required this.unlockedAt,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['achievement_id'] = Variable<String>(achievementId);
    map['xp_awarded'] = Variable<int>(xpAwarded);
    map['unlocked_at'] = Variable<int>(unlockedAt);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  AchievementUnlocksTableCompanion toCompanion(bool nullToAbsent) {
    return AchievementUnlocksTableCompanion(
      achievementId: Value(achievementId),
      xpAwarded: Value(xpAwarded),
      unlockedAt: Value(unlockedAt),
      createdAt: Value(createdAt),
    );
  }

  factory AchievementUnlocksTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AchievementUnlocksTableData(
      achievementId: serializer.fromJson<String>(json['achievementId']),
      xpAwarded: serializer.fromJson<int>(json['xpAwarded']),
      unlockedAt: serializer.fromJson<int>(json['unlockedAt']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'achievementId': serializer.toJson<String>(achievementId),
      'xpAwarded': serializer.toJson<int>(xpAwarded),
      'unlockedAt': serializer.toJson<int>(unlockedAt),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  AchievementUnlocksTableData copyWith({
    String? achievementId,
    int? xpAwarded,
    int? unlockedAt,
    int? createdAt,
  }) => AchievementUnlocksTableData(
    achievementId: achievementId ?? this.achievementId,
    xpAwarded: xpAwarded ?? this.xpAwarded,
    unlockedAt: unlockedAt ?? this.unlockedAt,
    createdAt: createdAt ?? this.createdAt,
  );
  AchievementUnlocksTableData copyWithCompanion(
    AchievementUnlocksTableCompanion data,
  ) {
    return AchievementUnlocksTableData(
      achievementId: data.achievementId.present
          ? data.achievementId.value
          : this.achievementId,
      xpAwarded: data.xpAwarded.present ? data.xpAwarded.value : this.xpAwarded,
      unlockedAt: data.unlockedAt.present
          ? data.unlockedAt.value
          : this.unlockedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AchievementUnlocksTableData(')
          ..write('achievementId: $achievementId, ')
          ..write('xpAwarded: $xpAwarded, ')
          ..write('unlockedAt: $unlockedAt, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(achievementId, xpAwarded, unlockedAt, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AchievementUnlocksTableData &&
          other.achievementId == this.achievementId &&
          other.xpAwarded == this.xpAwarded &&
          other.unlockedAt == this.unlockedAt &&
          other.createdAt == this.createdAt);
}

class AchievementUnlocksTableCompanion
    extends UpdateCompanion<AchievementUnlocksTableData> {
  final Value<String> achievementId;
  final Value<int> xpAwarded;
  final Value<int> unlockedAt;
  final Value<int> createdAt;
  final Value<int> rowid;
  const AchievementUnlocksTableCompanion({
    this.achievementId = const Value.absent(),
    this.xpAwarded = const Value.absent(),
    this.unlockedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AchievementUnlocksTableCompanion.insert({
    required String achievementId,
    required int xpAwarded,
    required int unlockedAt,
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : achievementId = Value(achievementId),
       xpAwarded = Value(xpAwarded),
       unlockedAt = Value(unlockedAt),
       createdAt = Value(createdAt);
  static Insertable<AchievementUnlocksTableData> custom({
    Expression<String>? achievementId,
    Expression<int>? xpAwarded,
    Expression<int>? unlockedAt,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (achievementId != null) 'achievement_id': achievementId,
      if (xpAwarded != null) 'xp_awarded': xpAwarded,
      if (unlockedAt != null) 'unlocked_at': unlockedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AchievementUnlocksTableCompanion copyWith({
    Value<String>? achievementId,
    Value<int>? xpAwarded,
    Value<int>? unlockedAt,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return AchievementUnlocksTableCompanion(
      achievementId: achievementId ?? this.achievementId,
      xpAwarded: xpAwarded ?? this.xpAwarded,
      unlockedAt: unlockedAt ?? this.unlockedAt,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (achievementId.present) {
      map['achievement_id'] = Variable<String>(achievementId.value);
    }
    if (xpAwarded.present) {
      map['xp_awarded'] = Variable<int>(xpAwarded.value);
    }
    if (unlockedAt.present) {
      map['unlocked_at'] = Variable<int>(unlockedAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AchievementUnlocksTableCompanion(')
          ..write('achievementId: $achievementId, ')
          ..write('xpAwarded: $xpAwarded, ')
          ..write('unlockedAt: $unlockedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $NetWorthSnapshotsTableTable extends NetWorthSnapshotsTable
    with TableInfo<$NetWorthSnapshotsTableTable, NetWorthSnapshotsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NetWorthSnapshotsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dayKeyMeta = const VerificationMeta('dayKey');
  @override
  late final GeneratedColumn<String> dayKey = GeneratedColumn<String>(
    'day_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _capturedAtMeta = const VerificationMeta(
    'capturedAt',
  );
  @override
  late final GeneratedColumn<int> capturedAt = GeneratedColumn<int>(
    'captured_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _netWorthMinorUnitsMeta =
      const VerificationMeta('netWorthMinorUnits');
  @override
  late final GeneratedColumn<int> netWorthMinorUnits = GeneratedColumn<int>(
    'net_worth_minor_units',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _assetsMinorUnitsMeta = const VerificationMeta(
    'assetsMinorUnits',
  );
  @override
  late final GeneratedColumn<int> assetsMinorUnits = GeneratedColumn<int>(
    'assets_minor_units',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _liabilitiesMinorUnitsMeta =
      const VerificationMeta('liabilitiesMinorUnits');
  @override
  late final GeneratedColumn<int> liabilitiesMinorUnits = GeneratedColumn<int>(
    'liabilities_minor_units',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _commitmentsMinorUnitsMeta =
      const VerificationMeta('commitmentsMinorUnits');
  @override
  late final GeneratedColumn<int> commitmentsMinorUnits = GeneratedColumn<int>(
    'commitments_minor_units',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    dayKey,
    capturedAt,
    netWorthMinorUnits,
    assetsMinorUnits,
    liabilitiesMinorUnits,
    commitmentsMinorUnits,
    currency,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'net_worth_snapshots_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<NetWorthSnapshotsTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('day_key')) {
      context.handle(
        _dayKeyMeta,
        dayKey.isAcceptableOrUnknown(data['day_key']!, _dayKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_dayKeyMeta);
    }
    if (data.containsKey('captured_at')) {
      context.handle(
        _capturedAtMeta,
        capturedAt.isAcceptableOrUnknown(data['captured_at']!, _capturedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_capturedAtMeta);
    }
    if (data.containsKey('net_worth_minor_units')) {
      context.handle(
        _netWorthMinorUnitsMeta,
        netWorthMinorUnits.isAcceptableOrUnknown(
          data['net_worth_minor_units']!,
          _netWorthMinorUnitsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_netWorthMinorUnitsMeta);
    }
    if (data.containsKey('assets_minor_units')) {
      context.handle(
        _assetsMinorUnitsMeta,
        assetsMinorUnits.isAcceptableOrUnknown(
          data['assets_minor_units']!,
          _assetsMinorUnitsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_assetsMinorUnitsMeta);
    }
    if (data.containsKey('liabilities_minor_units')) {
      context.handle(
        _liabilitiesMinorUnitsMeta,
        liabilitiesMinorUnits.isAcceptableOrUnknown(
          data['liabilities_minor_units']!,
          _liabilitiesMinorUnitsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_liabilitiesMinorUnitsMeta);
    }
    if (data.containsKey('commitments_minor_units')) {
      context.handle(
        _commitmentsMinorUnitsMeta,
        commitmentsMinorUnits.isAcceptableOrUnknown(
          data['commitments_minor_units']!,
          _commitmentsMinorUnitsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_commitmentsMinorUnitsMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    } else if (isInserting) {
      context.missing(_currencyMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  NetWorthSnapshotsTableData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NetWorthSnapshotsTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      dayKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day_key'],
      )!,
      capturedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}captured_at'],
      )!,
      netWorthMinorUnits: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}net_worth_minor_units'],
      )!,
      assetsMinorUnits: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}assets_minor_units'],
      )!,
      liabilitiesMinorUnits: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}liabilities_minor_units'],
      )!,
      commitmentsMinorUnits: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}commitments_minor_units'],
      )!,
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
    );
  }

  @override
  $NetWorthSnapshotsTableTable createAlias(String alias) {
    return $NetWorthSnapshotsTableTable(attachedDatabase, alias);
  }
}

class NetWorthSnapshotsTableData extends DataClass
    implements Insertable<NetWorthSnapshotsTableData> {
  final String id;

  /// Local calendar day, `yyyy-mm-dd`. Unique.
  final String dayKey;
  final int capturedAt;
  final int netWorthMinorUnits;
  final int assetsMinorUnits;
  final int liabilitiesMinorUnits;
  final int commitmentsMinorUnits;
  final String currency;
  const NetWorthSnapshotsTableData({
    required this.id,
    required this.dayKey,
    required this.capturedAt,
    required this.netWorthMinorUnits,
    required this.assetsMinorUnits,
    required this.liabilitiesMinorUnits,
    required this.commitmentsMinorUnits,
    required this.currency,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['day_key'] = Variable<String>(dayKey);
    map['captured_at'] = Variable<int>(capturedAt);
    map['net_worth_minor_units'] = Variable<int>(netWorthMinorUnits);
    map['assets_minor_units'] = Variable<int>(assetsMinorUnits);
    map['liabilities_minor_units'] = Variable<int>(liabilitiesMinorUnits);
    map['commitments_minor_units'] = Variable<int>(commitmentsMinorUnits);
    map['currency'] = Variable<String>(currency);
    return map;
  }

  NetWorthSnapshotsTableCompanion toCompanion(bool nullToAbsent) {
    return NetWorthSnapshotsTableCompanion(
      id: Value(id),
      dayKey: Value(dayKey),
      capturedAt: Value(capturedAt),
      netWorthMinorUnits: Value(netWorthMinorUnits),
      assetsMinorUnits: Value(assetsMinorUnits),
      liabilitiesMinorUnits: Value(liabilitiesMinorUnits),
      commitmentsMinorUnits: Value(commitmentsMinorUnits),
      currency: Value(currency),
    );
  }

  factory NetWorthSnapshotsTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NetWorthSnapshotsTableData(
      id: serializer.fromJson<String>(json['id']),
      dayKey: serializer.fromJson<String>(json['dayKey']),
      capturedAt: serializer.fromJson<int>(json['capturedAt']),
      netWorthMinorUnits: serializer.fromJson<int>(json['netWorthMinorUnits']),
      assetsMinorUnits: serializer.fromJson<int>(json['assetsMinorUnits']),
      liabilitiesMinorUnits: serializer.fromJson<int>(
        json['liabilitiesMinorUnits'],
      ),
      commitmentsMinorUnits: serializer.fromJson<int>(
        json['commitmentsMinorUnits'],
      ),
      currency: serializer.fromJson<String>(json['currency']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'dayKey': serializer.toJson<String>(dayKey),
      'capturedAt': serializer.toJson<int>(capturedAt),
      'netWorthMinorUnits': serializer.toJson<int>(netWorthMinorUnits),
      'assetsMinorUnits': serializer.toJson<int>(assetsMinorUnits),
      'liabilitiesMinorUnits': serializer.toJson<int>(liabilitiesMinorUnits),
      'commitmentsMinorUnits': serializer.toJson<int>(commitmentsMinorUnits),
      'currency': serializer.toJson<String>(currency),
    };
  }

  NetWorthSnapshotsTableData copyWith({
    String? id,
    String? dayKey,
    int? capturedAt,
    int? netWorthMinorUnits,
    int? assetsMinorUnits,
    int? liabilitiesMinorUnits,
    int? commitmentsMinorUnits,
    String? currency,
  }) => NetWorthSnapshotsTableData(
    id: id ?? this.id,
    dayKey: dayKey ?? this.dayKey,
    capturedAt: capturedAt ?? this.capturedAt,
    netWorthMinorUnits: netWorthMinorUnits ?? this.netWorthMinorUnits,
    assetsMinorUnits: assetsMinorUnits ?? this.assetsMinorUnits,
    liabilitiesMinorUnits: liabilitiesMinorUnits ?? this.liabilitiesMinorUnits,
    commitmentsMinorUnits: commitmentsMinorUnits ?? this.commitmentsMinorUnits,
    currency: currency ?? this.currency,
  );
  NetWorthSnapshotsTableData copyWithCompanion(
    NetWorthSnapshotsTableCompanion data,
  ) {
    return NetWorthSnapshotsTableData(
      id: data.id.present ? data.id.value : this.id,
      dayKey: data.dayKey.present ? data.dayKey.value : this.dayKey,
      capturedAt: data.capturedAt.present
          ? data.capturedAt.value
          : this.capturedAt,
      netWorthMinorUnits: data.netWorthMinorUnits.present
          ? data.netWorthMinorUnits.value
          : this.netWorthMinorUnits,
      assetsMinorUnits: data.assetsMinorUnits.present
          ? data.assetsMinorUnits.value
          : this.assetsMinorUnits,
      liabilitiesMinorUnits: data.liabilitiesMinorUnits.present
          ? data.liabilitiesMinorUnits.value
          : this.liabilitiesMinorUnits,
      commitmentsMinorUnits: data.commitmentsMinorUnits.present
          ? data.commitmentsMinorUnits.value
          : this.commitmentsMinorUnits,
      currency: data.currency.present ? data.currency.value : this.currency,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NetWorthSnapshotsTableData(')
          ..write('id: $id, ')
          ..write('dayKey: $dayKey, ')
          ..write('capturedAt: $capturedAt, ')
          ..write('netWorthMinorUnits: $netWorthMinorUnits, ')
          ..write('assetsMinorUnits: $assetsMinorUnits, ')
          ..write('liabilitiesMinorUnits: $liabilitiesMinorUnits, ')
          ..write('commitmentsMinorUnits: $commitmentsMinorUnits, ')
          ..write('currency: $currency')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    dayKey,
    capturedAt,
    netWorthMinorUnits,
    assetsMinorUnits,
    liabilitiesMinorUnits,
    commitmentsMinorUnits,
    currency,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NetWorthSnapshotsTableData &&
          other.id == this.id &&
          other.dayKey == this.dayKey &&
          other.capturedAt == this.capturedAt &&
          other.netWorthMinorUnits == this.netWorthMinorUnits &&
          other.assetsMinorUnits == this.assetsMinorUnits &&
          other.liabilitiesMinorUnits == this.liabilitiesMinorUnits &&
          other.commitmentsMinorUnits == this.commitmentsMinorUnits &&
          other.currency == this.currency);
}

class NetWorthSnapshotsTableCompanion
    extends UpdateCompanion<NetWorthSnapshotsTableData> {
  final Value<String> id;
  final Value<String> dayKey;
  final Value<int> capturedAt;
  final Value<int> netWorthMinorUnits;
  final Value<int> assetsMinorUnits;
  final Value<int> liabilitiesMinorUnits;
  final Value<int> commitmentsMinorUnits;
  final Value<String> currency;
  final Value<int> rowid;
  const NetWorthSnapshotsTableCompanion({
    this.id = const Value.absent(),
    this.dayKey = const Value.absent(),
    this.capturedAt = const Value.absent(),
    this.netWorthMinorUnits = const Value.absent(),
    this.assetsMinorUnits = const Value.absent(),
    this.liabilitiesMinorUnits = const Value.absent(),
    this.commitmentsMinorUnits = const Value.absent(),
    this.currency = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NetWorthSnapshotsTableCompanion.insert({
    required String id,
    required String dayKey,
    required int capturedAt,
    required int netWorthMinorUnits,
    required int assetsMinorUnits,
    required int liabilitiesMinorUnits,
    required int commitmentsMinorUnits,
    required String currency,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       dayKey = Value(dayKey),
       capturedAt = Value(capturedAt),
       netWorthMinorUnits = Value(netWorthMinorUnits),
       assetsMinorUnits = Value(assetsMinorUnits),
       liabilitiesMinorUnits = Value(liabilitiesMinorUnits),
       commitmentsMinorUnits = Value(commitmentsMinorUnits),
       currency = Value(currency);
  static Insertable<NetWorthSnapshotsTableData> custom({
    Expression<String>? id,
    Expression<String>? dayKey,
    Expression<int>? capturedAt,
    Expression<int>? netWorthMinorUnits,
    Expression<int>? assetsMinorUnits,
    Expression<int>? liabilitiesMinorUnits,
    Expression<int>? commitmentsMinorUnits,
    Expression<String>? currency,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (dayKey != null) 'day_key': dayKey,
      if (capturedAt != null) 'captured_at': capturedAt,
      if (netWorthMinorUnits != null)
        'net_worth_minor_units': netWorthMinorUnits,
      if (assetsMinorUnits != null) 'assets_minor_units': assetsMinorUnits,
      if (liabilitiesMinorUnits != null)
        'liabilities_minor_units': liabilitiesMinorUnits,
      if (commitmentsMinorUnits != null)
        'commitments_minor_units': commitmentsMinorUnits,
      if (currency != null) 'currency': currency,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NetWorthSnapshotsTableCompanion copyWith({
    Value<String>? id,
    Value<String>? dayKey,
    Value<int>? capturedAt,
    Value<int>? netWorthMinorUnits,
    Value<int>? assetsMinorUnits,
    Value<int>? liabilitiesMinorUnits,
    Value<int>? commitmentsMinorUnits,
    Value<String>? currency,
    Value<int>? rowid,
  }) {
    return NetWorthSnapshotsTableCompanion(
      id: id ?? this.id,
      dayKey: dayKey ?? this.dayKey,
      capturedAt: capturedAt ?? this.capturedAt,
      netWorthMinorUnits: netWorthMinorUnits ?? this.netWorthMinorUnits,
      assetsMinorUnits: assetsMinorUnits ?? this.assetsMinorUnits,
      liabilitiesMinorUnits:
          liabilitiesMinorUnits ?? this.liabilitiesMinorUnits,
      commitmentsMinorUnits:
          commitmentsMinorUnits ?? this.commitmentsMinorUnits,
      currency: currency ?? this.currency,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (dayKey.present) {
      map['day_key'] = Variable<String>(dayKey.value);
    }
    if (capturedAt.present) {
      map['captured_at'] = Variable<int>(capturedAt.value);
    }
    if (netWorthMinorUnits.present) {
      map['net_worth_minor_units'] = Variable<int>(netWorthMinorUnits.value);
    }
    if (assetsMinorUnits.present) {
      map['assets_minor_units'] = Variable<int>(assetsMinorUnits.value);
    }
    if (liabilitiesMinorUnits.present) {
      map['liabilities_minor_units'] = Variable<int>(
        liabilitiesMinorUnits.value,
      );
    }
    if (commitmentsMinorUnits.present) {
      map['commitments_minor_units'] = Variable<int>(
        commitmentsMinorUnits.value,
      );
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NetWorthSnapshotsTableCompanion(')
          ..write('id: $id, ')
          ..write('dayKey: $dayKey, ')
          ..write('capturedAt: $capturedAt, ')
          ..write('netWorthMinorUnits: $netWorthMinorUnits, ')
          ..write('assetsMinorUnits: $assetsMinorUnits, ')
          ..write('liabilitiesMinorUnits: $liabilitiesMinorUnits, ')
          ..write('commitmentsMinorUnits: $commitmentsMinorUnits, ')
          ..write('currency: $currency, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AssetContributionsTableTable extends AssetContributionsTable
    with TableInfo<$AssetContributionsTableTable, AssetContributionsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AssetContributionsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _assetIdMeta = const VerificationMeta(
    'assetId',
  );
  @override
  late final GeneratedColumn<String> assetId = GeneratedColumn<String>(
    'asset_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMinorUnitsMeta = const VerificationMeta(
    'amountMinorUnits',
  );
  @override
  late final GeneratedColumn<int> amountMinorUnits = GeneratedColumn<int>(
    'amount_minor_units',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contributedAtMeta = const VerificationMeta(
    'contributedAt',
  );
  @override
  late final GeneratedColumn<int> contributedAt = GeneratedColumn<int>(
    'contributed_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    assetId,
    amountMinorUnits,
    currency,
    contributedAt,
    note,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'asset_contributions_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<AssetContributionsTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('asset_id')) {
      context.handle(
        _assetIdMeta,
        assetId.isAcceptableOrUnknown(data['asset_id']!, _assetIdMeta),
      );
    } else if (isInserting) {
      context.missing(_assetIdMeta);
    }
    if (data.containsKey('amount_minor_units')) {
      context.handle(
        _amountMinorUnitsMeta,
        amountMinorUnits.isAcceptableOrUnknown(
          data['amount_minor_units']!,
          _amountMinorUnitsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_amountMinorUnitsMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    } else if (isInserting) {
      context.missing(_currencyMeta);
    }
    if (data.containsKey('contributed_at')) {
      context.handle(
        _contributedAtMeta,
        contributedAt.isAcceptableOrUnknown(
          data['contributed_at']!,
          _contributedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_contributedAtMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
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
  AssetContributionsTableData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AssetContributionsTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      assetId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}asset_id'],
      )!,
      amountMinorUnits: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_minor_units'],
      )!,
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      contributedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}contributed_at'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $AssetContributionsTableTable createAlias(String alias) {
    return $AssetContributionsTableTable(attachedDatabase, alias);
  }
}

class AssetContributionsTableData extends DataClass
    implements Insertable<AssetContributionsTableData> {
  final String id;
  final String assetId;
  final int amountMinorUnits;
  final String currency;
  final int contributedAt;
  final String? note;
  final int createdAt;
  final int updatedAt;
  const AssetContributionsTableData({
    required this.id,
    required this.assetId,
    required this.amountMinorUnits,
    required this.currency,
    required this.contributedAt,
    this.note,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['asset_id'] = Variable<String>(assetId);
    map['amount_minor_units'] = Variable<int>(amountMinorUnits);
    map['currency'] = Variable<String>(currency);
    map['contributed_at'] = Variable<int>(contributedAt);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  AssetContributionsTableCompanion toCompanion(bool nullToAbsent) {
    return AssetContributionsTableCompanion(
      id: Value(id),
      assetId: Value(assetId),
      amountMinorUnits: Value(amountMinorUnits),
      currency: Value(currency),
      contributedAt: Value(contributedAt),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory AssetContributionsTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AssetContributionsTableData(
      id: serializer.fromJson<String>(json['id']),
      assetId: serializer.fromJson<String>(json['assetId']),
      amountMinorUnits: serializer.fromJson<int>(json['amountMinorUnits']),
      currency: serializer.fromJson<String>(json['currency']),
      contributedAt: serializer.fromJson<int>(json['contributedAt']),
      note: serializer.fromJson<String?>(json['note']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'assetId': serializer.toJson<String>(assetId),
      'amountMinorUnits': serializer.toJson<int>(amountMinorUnits),
      'currency': serializer.toJson<String>(currency),
      'contributedAt': serializer.toJson<int>(contributedAt),
      'note': serializer.toJson<String?>(note),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  AssetContributionsTableData copyWith({
    String? id,
    String? assetId,
    int? amountMinorUnits,
    String? currency,
    int? contributedAt,
    Value<String?> note = const Value.absent(),
    int? createdAt,
    int? updatedAt,
  }) => AssetContributionsTableData(
    id: id ?? this.id,
    assetId: assetId ?? this.assetId,
    amountMinorUnits: amountMinorUnits ?? this.amountMinorUnits,
    currency: currency ?? this.currency,
    contributedAt: contributedAt ?? this.contributedAt,
    note: note.present ? note.value : this.note,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  AssetContributionsTableData copyWithCompanion(
    AssetContributionsTableCompanion data,
  ) {
    return AssetContributionsTableData(
      id: data.id.present ? data.id.value : this.id,
      assetId: data.assetId.present ? data.assetId.value : this.assetId,
      amountMinorUnits: data.amountMinorUnits.present
          ? data.amountMinorUnits.value
          : this.amountMinorUnits,
      currency: data.currency.present ? data.currency.value : this.currency,
      contributedAt: data.contributedAt.present
          ? data.contributedAt.value
          : this.contributedAt,
      note: data.note.present ? data.note.value : this.note,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AssetContributionsTableData(')
          ..write('id: $id, ')
          ..write('assetId: $assetId, ')
          ..write('amountMinorUnits: $amountMinorUnits, ')
          ..write('currency: $currency, ')
          ..write('contributedAt: $contributedAt, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    assetId,
    amountMinorUnits,
    currency,
    contributedAt,
    note,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AssetContributionsTableData &&
          other.id == this.id &&
          other.assetId == this.assetId &&
          other.amountMinorUnits == this.amountMinorUnits &&
          other.currency == this.currency &&
          other.contributedAt == this.contributedAt &&
          other.note == this.note &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class AssetContributionsTableCompanion
    extends UpdateCompanion<AssetContributionsTableData> {
  final Value<String> id;
  final Value<String> assetId;
  final Value<int> amountMinorUnits;
  final Value<String> currency;
  final Value<int> contributedAt;
  final Value<String?> note;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const AssetContributionsTableCompanion({
    this.id = const Value.absent(),
    this.assetId = const Value.absent(),
    this.amountMinorUnits = const Value.absent(),
    this.currency = const Value.absent(),
    this.contributedAt = const Value.absent(),
    this.note = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AssetContributionsTableCompanion.insert({
    required String id,
    required String assetId,
    required int amountMinorUnits,
    required String currency,
    required int contributedAt,
    this.note = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       assetId = Value(assetId),
       amountMinorUnits = Value(amountMinorUnits),
       currency = Value(currency),
       contributedAt = Value(contributedAt),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<AssetContributionsTableData> custom({
    Expression<String>? id,
    Expression<String>? assetId,
    Expression<int>? amountMinorUnits,
    Expression<String>? currency,
    Expression<int>? contributedAt,
    Expression<String>? note,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (assetId != null) 'asset_id': assetId,
      if (amountMinorUnits != null) 'amount_minor_units': amountMinorUnits,
      if (currency != null) 'currency': currency,
      if (contributedAt != null) 'contributed_at': contributedAt,
      if (note != null) 'note': note,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AssetContributionsTableCompanion copyWith({
    Value<String>? id,
    Value<String>? assetId,
    Value<int>? amountMinorUnits,
    Value<String>? currency,
    Value<int>? contributedAt,
    Value<String?>? note,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return AssetContributionsTableCompanion(
      id: id ?? this.id,
      assetId: assetId ?? this.assetId,
      amountMinorUnits: amountMinorUnits ?? this.amountMinorUnits,
      currency: currency ?? this.currency,
      contributedAt: contributedAt ?? this.contributedAt,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (assetId.present) {
      map['asset_id'] = Variable<String>(assetId.value);
    }
    if (amountMinorUnits.present) {
      map['amount_minor_units'] = Variable<int>(amountMinorUnits.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (contributedAt.present) {
      map['contributed_at'] = Variable<int>(contributedAt.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AssetContributionsTableCompanion(')
          ..write('id: $id, ')
          ..write('assetId: $assetId, ')
          ..write('amountMinorUnits: $amountMinorUnits, ')
          ..write('currency: $currency, ')
          ..write('contributedAt: $contributedAt, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CommitmentsTableTable extends CommitmentsTable
    with TableInfo<$CommitmentsTableTable, CommitmentsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CommitmentsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMinorUnitsMeta = const VerificationMeta(
    'amountMinorUnits',
  );
  @override
  late final GeneratedColumn<int> amountMinorUnits = GeneratedColumn<int>(
    'amount_minor_units',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dueDateMeta = const VerificationMeta(
    'dueDate',
  );
  @override
  late final GeneratedColumn<int> dueDate = GeneratedColumn<int>(
    'due_date',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _recurringMeta = const VerificationMeta(
    'recurring',
  );
  @override
  late final GeneratedColumn<int> recurring = GeneratedColumn<int>(
    'recurring',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    label,
    amountMinorUnits,
    currency,
    kind,
    dueDate,
    recurring,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'commitments_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<CommitmentsTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    if (data.containsKey('amount_minor_units')) {
      context.handle(
        _amountMinorUnitsMeta,
        amountMinorUnits.isAcceptableOrUnknown(
          data['amount_minor_units']!,
          _amountMinorUnitsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_amountMinorUnitsMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    } else if (isInserting) {
      context.missing(_currencyMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('due_date')) {
      context.handle(
        _dueDateMeta,
        dueDate.isAcceptableOrUnknown(data['due_date']!, _dueDateMeta),
      );
    }
    if (data.containsKey('recurring')) {
      context.handle(
        _recurringMeta,
        recurring.isAcceptableOrUnknown(data['recurring']!, _recurringMeta),
      );
    } else if (isInserting) {
      context.missing(_recurringMeta);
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
  CommitmentsTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CommitmentsTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      amountMinorUnits: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_minor_units'],
      )!,
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      dueDate: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}due_date'],
      ),
      recurring: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}recurring'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $CommitmentsTableTable createAlias(String alias) {
    return $CommitmentsTableTable(attachedDatabase, alias);
  }
}

class CommitmentsTableData extends DataClass
    implements Insertable<CommitmentsTableData> {
  final String id;
  final String label;
  final int amountMinorUnits;
  final String currency;
  final String kind;

  /// The day it falls due. Null means the person has not set one, and the
  /// commitment then counts against what is available now rather than against
  /// a month it may not belong to.
  final int? dueDate;
  final int recurring;
  final int createdAt;
  final int updatedAt;
  const CommitmentsTableData({
    required this.id,
    required this.label,
    required this.amountMinorUnits,
    required this.currency,
    required this.kind,
    this.dueDate,
    required this.recurring,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['label'] = Variable<String>(label);
    map['amount_minor_units'] = Variable<int>(amountMinorUnits);
    map['currency'] = Variable<String>(currency);
    map['kind'] = Variable<String>(kind);
    if (!nullToAbsent || dueDate != null) {
      map['due_date'] = Variable<int>(dueDate);
    }
    map['recurring'] = Variable<int>(recurring);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  CommitmentsTableCompanion toCompanion(bool nullToAbsent) {
    return CommitmentsTableCompanion(
      id: Value(id),
      label: Value(label),
      amountMinorUnits: Value(amountMinorUnits),
      currency: Value(currency),
      kind: Value(kind),
      dueDate: dueDate == null && nullToAbsent
          ? const Value.absent()
          : Value(dueDate),
      recurring: Value(recurring),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory CommitmentsTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CommitmentsTableData(
      id: serializer.fromJson<String>(json['id']),
      label: serializer.fromJson<String>(json['label']),
      amountMinorUnits: serializer.fromJson<int>(json['amountMinorUnits']),
      currency: serializer.fromJson<String>(json['currency']),
      kind: serializer.fromJson<String>(json['kind']),
      dueDate: serializer.fromJson<int?>(json['dueDate']),
      recurring: serializer.fromJson<int>(json['recurring']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'label': serializer.toJson<String>(label),
      'amountMinorUnits': serializer.toJson<int>(amountMinorUnits),
      'currency': serializer.toJson<String>(currency),
      'kind': serializer.toJson<String>(kind),
      'dueDate': serializer.toJson<int?>(dueDate),
      'recurring': serializer.toJson<int>(recurring),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  CommitmentsTableData copyWith({
    String? id,
    String? label,
    int? amountMinorUnits,
    String? currency,
    String? kind,
    Value<int?> dueDate = const Value.absent(),
    int? recurring,
    int? createdAt,
    int? updatedAt,
  }) => CommitmentsTableData(
    id: id ?? this.id,
    label: label ?? this.label,
    amountMinorUnits: amountMinorUnits ?? this.amountMinorUnits,
    currency: currency ?? this.currency,
    kind: kind ?? this.kind,
    dueDate: dueDate.present ? dueDate.value : this.dueDate,
    recurring: recurring ?? this.recurring,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  CommitmentsTableData copyWithCompanion(CommitmentsTableCompanion data) {
    return CommitmentsTableData(
      id: data.id.present ? data.id.value : this.id,
      label: data.label.present ? data.label.value : this.label,
      amountMinorUnits: data.amountMinorUnits.present
          ? data.amountMinorUnits.value
          : this.amountMinorUnits,
      currency: data.currency.present ? data.currency.value : this.currency,
      kind: data.kind.present ? data.kind.value : this.kind,
      dueDate: data.dueDate.present ? data.dueDate.value : this.dueDate,
      recurring: data.recurring.present ? data.recurring.value : this.recurring,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CommitmentsTableData(')
          ..write('id: $id, ')
          ..write('label: $label, ')
          ..write('amountMinorUnits: $amountMinorUnits, ')
          ..write('currency: $currency, ')
          ..write('kind: $kind, ')
          ..write('dueDate: $dueDate, ')
          ..write('recurring: $recurring, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    label,
    amountMinorUnits,
    currency,
    kind,
    dueDate,
    recurring,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CommitmentsTableData &&
          other.id == this.id &&
          other.label == this.label &&
          other.amountMinorUnits == this.amountMinorUnits &&
          other.currency == this.currency &&
          other.kind == this.kind &&
          other.dueDate == this.dueDate &&
          other.recurring == this.recurring &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class CommitmentsTableCompanion extends UpdateCompanion<CommitmentsTableData> {
  final Value<String> id;
  final Value<String> label;
  final Value<int> amountMinorUnits;
  final Value<String> currency;
  final Value<String> kind;
  final Value<int?> dueDate;
  final Value<int> recurring;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const CommitmentsTableCompanion({
    this.id = const Value.absent(),
    this.label = const Value.absent(),
    this.amountMinorUnits = const Value.absent(),
    this.currency = const Value.absent(),
    this.kind = const Value.absent(),
    this.dueDate = const Value.absent(),
    this.recurring = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CommitmentsTableCompanion.insert({
    required String id,
    required String label,
    required int amountMinorUnits,
    required String currency,
    required String kind,
    this.dueDate = const Value.absent(),
    required int recurring,
    required int createdAt,
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       label = Value(label),
       amountMinorUnits = Value(amountMinorUnits),
       currency = Value(currency),
       kind = Value(kind),
       recurring = Value(recurring),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<CommitmentsTableData> custom({
    Expression<String>? id,
    Expression<String>? label,
    Expression<int>? amountMinorUnits,
    Expression<String>? currency,
    Expression<String>? kind,
    Expression<int>? dueDate,
    Expression<int>? recurring,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (label != null) 'label': label,
      if (amountMinorUnits != null) 'amount_minor_units': amountMinorUnits,
      if (currency != null) 'currency': currency,
      if (kind != null) 'kind': kind,
      if (dueDate != null) 'due_date': dueDate,
      if (recurring != null) 'recurring': recurring,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CommitmentsTableCompanion copyWith({
    Value<String>? id,
    Value<String>? label,
    Value<int>? amountMinorUnits,
    Value<String>? currency,
    Value<String>? kind,
    Value<int?>? dueDate,
    Value<int>? recurring,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return CommitmentsTableCompanion(
      id: id ?? this.id,
      label: label ?? this.label,
      amountMinorUnits: amountMinorUnits ?? this.amountMinorUnits,
      currency: currency ?? this.currency,
      kind: kind ?? this.kind,
      dueDate: dueDate ?? this.dueDate,
      recurring: recurring ?? this.recurring,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (amountMinorUnits.present) {
      map['amount_minor_units'] = Variable<int>(amountMinorUnits.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (dueDate.present) {
      map['due_date'] = Variable<int>(dueDate.value);
    }
    if (recurring.present) {
      map['recurring'] = Variable<int>(recurring.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CommitmentsTableCompanion(')
          ..write('id: $id, ')
          ..write('label: $label, ')
          ..write('amountMinorUnits: $amountMinorUnits, ')
          ..write('currency: $currency, ')
          ..write('kind: $kind, ')
          ..write('dueDate: $dueDate, ')
          ..write('recurring: $recurring, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $AccountsTableTable accountsTable = $AccountsTableTable(this);
  late final $CategoriesTableTable categoriesTable = $CategoriesTableTable(
    this,
  );
  late final $TransactionsTableTable transactionsTable =
      $TransactionsTableTable(this);
  late final $AssetsTableTable assetsTable = $AssetsTableTable(this);
  late final $AssetValuationsTableTable assetValuationsTable =
      $AssetValuationsTableTable(this);
  late final $XpEventsTableTable xpEventsTable = $XpEventsTableTable(this);
  late final $AchievementUnlocksTableTable achievementUnlocksTable =
      $AchievementUnlocksTableTable(this);
  late final $NetWorthSnapshotsTableTable netWorthSnapshotsTable =
      $NetWorthSnapshotsTableTable(this);
  late final $AssetContributionsTableTable assetContributionsTable =
      $AssetContributionsTableTable(this);
  late final $CommitmentsTableTable commitmentsTable = $CommitmentsTableTable(
    this,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    accountsTable,
    categoriesTable,
    transactionsTable,
    assetsTable,
    assetValuationsTable,
    xpEventsTable,
    achievementUnlocksTable,
    netWorthSnapshotsTable,
    assetContributionsTable,
    commitmentsTable,
  ];
}

typedef $$AccountsTableTableCreateCompanionBuilder =
    AccountsTableCompanion Function({
      required String id,
      required String name,
      required String type,
      required String kind,
      required String currency,
      required int openingMinorUnits,
      Value<int?> creditLimitMinorUnits,
      required int archived,
      required int createdAt,
      required int updatedAt,
      Value<int> rowid,
    });
typedef $$AccountsTableTableUpdateCompanionBuilder =
    AccountsTableCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> type,
      Value<String> kind,
      Value<String> currency,
      Value<int> openingMinorUnits,
      Value<int?> creditLimitMinorUnits,
      Value<int> archived,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int> rowid,
    });

class $$AccountsTableTableFilterComposer
    extends Composer<_$AppDatabase, $AccountsTableTable> {
  $$AccountsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get openingMinorUnits => $composableBuilder(
    column: $table.openingMinorUnits,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get creditLimitMinorUnits => $composableBuilder(
    column: $table.creditLimitMinorUnits,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AccountsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $AccountsTableTable> {
  $$AccountsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get openingMinorUnits => $composableBuilder(
    column: $table.openingMinorUnits,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get creditLimitMinorUnits => $composableBuilder(
    column: $table.creditLimitMinorUnits,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AccountsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $AccountsTableTable> {
  $$AccountsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<int> get openingMinorUnits => $composableBuilder(
    column: $table.openingMinorUnits,
    builder: (column) => column,
  );

  GeneratedColumn<int> get creditLimitMinorUnits => $composableBuilder(
    column: $table.creditLimitMinorUnits,
    builder: (column) => column,
  );

  GeneratedColumn<int> get archived =>
      $composableBuilder(column: $table.archived, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$AccountsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AccountsTableTable,
          AccountsTableData,
          $$AccountsTableTableFilterComposer,
          $$AccountsTableTableOrderingComposer,
          $$AccountsTableTableAnnotationComposer,
          $$AccountsTableTableCreateCompanionBuilder,
          $$AccountsTableTableUpdateCompanionBuilder,
          (
            AccountsTableData,
            BaseReferences<
              _$AppDatabase,
              $AccountsTableTable,
              AccountsTableData
            >,
          ),
          AccountsTableData,
          PrefetchHooks Function()
        > {
  $$AccountsTableTableTableManager(_$AppDatabase db, $AccountsTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AccountsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AccountsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AccountsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<int> openingMinorUnits = const Value.absent(),
                Value<int?> creditLimitMinorUnits = const Value.absent(),
                Value<int> archived = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AccountsTableCompanion(
                id: id,
                name: name,
                type: type,
                kind: kind,
                currency: currency,
                openingMinorUnits: openingMinorUnits,
                creditLimitMinorUnits: creditLimitMinorUnits,
                archived: archived,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String type,
                required String kind,
                required String currency,
                required int openingMinorUnits,
                Value<int?> creditLimitMinorUnits = const Value.absent(),
                required int archived,
                required int createdAt,
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => AccountsTableCompanion.insert(
                id: id,
                name: name,
                type: type,
                kind: kind,
                currency: currency,
                openingMinorUnits: openingMinorUnits,
                creditLimitMinorUnits: creditLimitMinorUnits,
                archived: archived,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AccountsTableTable, AccountsTableData>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $AccountsTableTable,
                    AccountsTableData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AccountsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AccountsTableTable,
      AccountsTableData,
      $$AccountsTableTableFilterComposer,
      $$AccountsTableTableOrderingComposer,
      $$AccountsTableTableAnnotationComposer,
      $$AccountsTableTableCreateCompanionBuilder,
      $$AccountsTableTableUpdateCompanionBuilder,
      (
        AccountsTableData,
        BaseReferences<_$AppDatabase, $AccountsTableTable, AccountsTableData>,
      ),
      AccountsTableData,
      PrefetchHooks Function()
    >;
typedef $$CategoriesTableTableCreateCompanionBuilder =
    CategoriesTableCompanion Function({
      required String id,
      required String name,
      required String type,
      required String icon,
      required int createdAt,
      Value<int> rowid,
    });
typedef $$CategoriesTableTableUpdateCompanionBuilder =
    CategoriesTableCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> type,
      Value<String> icon,
      Value<int> createdAt,
      Value<int> rowid,
    });

class $$CategoriesTableTableFilterComposer
    extends Composer<_$AppDatabase, $CategoriesTableTable> {
  $$CategoriesTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CategoriesTableTableOrderingComposer
    extends Composer<_$AppDatabase, $CategoriesTableTable> {
  $$CategoriesTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CategoriesTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $CategoriesTableTable> {
  $$CategoriesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get icon =>
      $composableBuilder(column: $table.icon, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$CategoriesTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CategoriesTableTable,
          CategoriesTableData,
          $$CategoriesTableTableFilterComposer,
          $$CategoriesTableTableOrderingComposer,
          $$CategoriesTableTableAnnotationComposer,
          $$CategoriesTableTableCreateCompanionBuilder,
          $$CategoriesTableTableUpdateCompanionBuilder,
          (
            CategoriesTableData,
            BaseReferences<
              _$AppDatabase,
              $CategoriesTableTable,
              CategoriesTableData
            >,
          ),
          CategoriesTableData,
          PrefetchHooks Function()
        > {
  $$CategoriesTableTableTableManager(
    _$AppDatabase db,
    $CategoriesTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CategoriesTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CategoriesTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CategoriesTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> icon = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CategoriesTableCompanion(
                id: id,
                name: name,
                type: type,
                icon: icon,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String type,
                required String icon,
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => CategoriesTableCompanion.insert(
                id: id,
                name: name,
                type: type,
                icon: icon,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CategoriesTableTable, CategoriesTableData>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $CategoriesTableTable,
                    CategoriesTableData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CategoriesTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CategoriesTableTable,
      CategoriesTableData,
      $$CategoriesTableTableFilterComposer,
      $$CategoriesTableTableOrderingComposer,
      $$CategoriesTableTableAnnotationComposer,
      $$CategoriesTableTableCreateCompanionBuilder,
      $$CategoriesTableTableUpdateCompanionBuilder,
      (
        CategoriesTableData,
        BaseReferences<
          _$AppDatabase,
          $CategoriesTableTable,
          CategoriesTableData
        >,
      ),
      CategoriesTableData,
      PrefetchHooks Function()
    >;
typedef $$TransactionsTableTableCreateCompanionBuilder =
    TransactionsTableCompanion Function({
      required String id,
      required String type,
      required int signedAmount,
      required String currency,
      required int date,
      required String accountId,
      Value<String?> counterpartAccountId,
      Value<String?> categoryId,
      Value<String?> notes,
      Value<String?> group,
      Value<String?> idempotencyKey,
      required int createdAt,
      required int updatedAt,
      Value<int> rowid,
    });
typedef $$TransactionsTableTableUpdateCompanionBuilder =
    TransactionsTableCompanion Function({
      Value<String> id,
      Value<String> type,
      Value<int> signedAmount,
      Value<String> currency,
      Value<int> date,
      Value<String> accountId,
      Value<String?> counterpartAccountId,
      Value<String?> categoryId,
      Value<String?> notes,
      Value<String?> group,
      Value<String?> idempotencyKey,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int> rowid,
    });

class $$TransactionsTableTableFilterComposer
    extends Composer<_$AppDatabase, $TransactionsTableTable> {
  $$TransactionsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get signedAmount => $composableBuilder(
    column: $table.signedAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accountId => $composableBuilder(
    column: $table.accountId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get counterpartAccountId => $composableBuilder(
    column: $table.counterpartAccountId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get group => $composableBuilder(
    column: $table.group,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TransactionsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $TransactionsTableTable> {
  $$TransactionsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get signedAmount => $composableBuilder(
    column: $table.signedAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accountId => $composableBuilder(
    column: $table.accountId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get counterpartAccountId => $composableBuilder(
    column: $table.counterpartAccountId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get group => $composableBuilder(
    column: $table.group,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TransactionsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $TransactionsTableTable> {
  $$TransactionsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<int> get signedAmount => $composableBuilder(
    column: $table.signedAmount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<int> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get accountId =>
      $composableBuilder(column: $table.accountId, builder: (column) => column);

  GeneratedColumn<String> get counterpartAccountId => $composableBuilder(
    column: $table.counterpartAccountId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get group =>
      $composableBuilder(column: $table.group, builder: (column) => column);

  GeneratedColumn<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$TransactionsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TransactionsTableTable,
          TransactionsTableData,
          $$TransactionsTableTableFilterComposer,
          $$TransactionsTableTableOrderingComposer,
          $$TransactionsTableTableAnnotationComposer,
          $$TransactionsTableTableCreateCompanionBuilder,
          $$TransactionsTableTableUpdateCompanionBuilder,
          (
            TransactionsTableData,
            BaseReferences<
              _$AppDatabase,
              $TransactionsTableTable,
              TransactionsTableData
            >,
          ),
          TransactionsTableData,
          PrefetchHooks Function()
        > {
  $$TransactionsTableTableTableManager(
    _$AppDatabase db,
    $TransactionsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TransactionsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TransactionsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TransactionsTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<int> signedAmount = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<int> date = const Value.absent(),
                Value<String> accountId = const Value.absent(),
                Value<String?> counterpartAccountId = const Value.absent(),
                Value<String?> categoryId = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String?> group = const Value.absent(),
                Value<String?> idempotencyKey = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TransactionsTableCompanion(
                id: id,
                type: type,
                signedAmount: signedAmount,
                currency: currency,
                date: date,
                accountId: accountId,
                counterpartAccountId: counterpartAccountId,
                categoryId: categoryId,
                notes: notes,
                group: group,
                idempotencyKey: idempotencyKey,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String type,
                required int signedAmount,
                required String currency,
                required int date,
                required String accountId,
                Value<String?> counterpartAccountId = const Value.absent(),
                Value<String?> categoryId = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String?> group = const Value.absent(),
                Value<String?> idempotencyKey = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => TransactionsTableCompanion.insert(
                id: id,
                type: type,
                signedAmount: signedAmount,
                currency: currency,
                date: date,
                accountId: accountId,
                counterpartAccountId: counterpartAccountId,
                categoryId: categoryId,
                notes: notes,
                group: group,
                idempotencyKey: idempotencyKey,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TransactionsTableTable, TransactionsTableData>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $TransactionsTableTable,
                    TransactionsTableData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TransactionsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TransactionsTableTable,
      TransactionsTableData,
      $$TransactionsTableTableFilterComposer,
      $$TransactionsTableTableOrderingComposer,
      $$TransactionsTableTableAnnotationComposer,
      $$TransactionsTableTableCreateCompanionBuilder,
      $$TransactionsTableTableUpdateCompanionBuilder,
      (
        TransactionsTableData,
        BaseReferences<
          _$AppDatabase,
          $TransactionsTableTable,
          TransactionsTableData
        >,
      ),
      TransactionsTableData,
      PrefetchHooks Function()
    >;
typedef $$AssetsTableTableCreateCompanionBuilder =
    AssetsTableCompanion Function({
      required String id,
      required String name,
      required String type,
      required int quantity,
      required String unit,
      required int purchaseCostMinorUnits,
      required int purchaseDate,
      required String currency,
      Value<String?> notes,
      required int archived,
      required int createdAt,
      required int updatedAt,
      Value<int> rowid,
    });
typedef $$AssetsTableTableUpdateCompanionBuilder =
    AssetsTableCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> type,
      Value<int> quantity,
      Value<String> unit,
      Value<int> purchaseCostMinorUnits,
      Value<int> purchaseDate,
      Value<String> currency,
      Value<String?> notes,
      Value<int> archived,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int> rowid,
    });

class $$AssetsTableTableFilterComposer
    extends Composer<_$AppDatabase, $AssetsTableTable> {
  $$AssetsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get purchaseCostMinorUnits => $composableBuilder(
    column: $table.purchaseCostMinorUnits,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get purchaseDate => $composableBuilder(
    column: $table.purchaseDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AssetsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $AssetsTableTable> {
  $$AssetsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get purchaseCostMinorUnits => $composableBuilder(
    column: $table.purchaseCostMinorUnits,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get purchaseDate => $composableBuilder(
    column: $table.purchaseDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AssetsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $AssetsTableTable> {
  $$AssetsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<int> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<String> get unit =>
      $composableBuilder(column: $table.unit, builder: (column) => column);

  GeneratedColumn<int> get purchaseCostMinorUnits => $composableBuilder(
    column: $table.purchaseCostMinorUnits,
    builder: (column) => column,
  );

  GeneratedColumn<int> get purchaseDate => $composableBuilder(
    column: $table.purchaseDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<int> get archived =>
      $composableBuilder(column: $table.archived, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$AssetsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AssetsTableTable,
          AssetsTableData,
          $$AssetsTableTableFilterComposer,
          $$AssetsTableTableOrderingComposer,
          $$AssetsTableTableAnnotationComposer,
          $$AssetsTableTableCreateCompanionBuilder,
          $$AssetsTableTableUpdateCompanionBuilder,
          (
            AssetsTableData,
            BaseReferences<_$AppDatabase, $AssetsTableTable, AssetsTableData>,
          ),
          AssetsTableData,
          PrefetchHooks Function()
        > {
  $$AssetsTableTableTableManager(_$AppDatabase db, $AssetsTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AssetsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AssetsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AssetsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<int> quantity = const Value.absent(),
                Value<String> unit = const Value.absent(),
                Value<int> purchaseCostMinorUnits = const Value.absent(),
                Value<int> purchaseDate = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int> archived = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AssetsTableCompanion(
                id: id,
                name: name,
                type: type,
                quantity: quantity,
                unit: unit,
                purchaseCostMinorUnits: purchaseCostMinorUnits,
                purchaseDate: purchaseDate,
                currency: currency,
                notes: notes,
                archived: archived,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String type,
                required int quantity,
                required String unit,
                required int purchaseCostMinorUnits,
                required int purchaseDate,
                required String currency,
                Value<String?> notes = const Value.absent(),
                required int archived,
                required int createdAt,
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => AssetsTableCompanion.insert(
                id: id,
                name: name,
                type: type,
                quantity: quantity,
                unit: unit,
                purchaseCostMinorUnits: purchaseCostMinorUnits,
                purchaseDate: purchaseDate,
                currency: currency,
                notes: notes,
                archived: archived,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AssetsTableTable, AssetsTableData>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $AssetsTableTable,
                    AssetsTableData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AssetsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AssetsTableTable,
      AssetsTableData,
      $$AssetsTableTableFilterComposer,
      $$AssetsTableTableOrderingComposer,
      $$AssetsTableTableAnnotationComposer,
      $$AssetsTableTableCreateCompanionBuilder,
      $$AssetsTableTableUpdateCompanionBuilder,
      (
        AssetsTableData,
        BaseReferences<_$AppDatabase, $AssetsTableTable, AssetsTableData>,
      ),
      AssetsTableData,
      PrefetchHooks Function()
    >;
typedef $$AssetValuationsTableTableCreateCompanionBuilder =
    AssetValuationsTableCompanion Function({
      required String id,
      required String assetId,
      required int valueMinorUnits,
      required String currency,
      required int valuedAt,
      Value<String?> notes,
      required int createdAt,
      required int updatedAt,
      Value<int> rowid,
    });
typedef $$AssetValuationsTableTableUpdateCompanionBuilder =
    AssetValuationsTableCompanion Function({
      Value<String> id,
      Value<String> assetId,
      Value<int> valueMinorUnits,
      Value<String> currency,
      Value<int> valuedAt,
      Value<String?> notes,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int> rowid,
    });

class $$AssetValuationsTableTableFilterComposer
    extends Composer<_$AppDatabase, $AssetValuationsTableTable> {
  $$AssetValuationsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get assetId => $composableBuilder(
    column: $table.assetId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get valueMinorUnits => $composableBuilder(
    column: $table.valueMinorUnits,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get valuedAt => $composableBuilder(
    column: $table.valuedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AssetValuationsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $AssetValuationsTableTable> {
  $$AssetValuationsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get assetId => $composableBuilder(
    column: $table.assetId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get valueMinorUnits => $composableBuilder(
    column: $table.valueMinorUnits,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get valuedAt => $composableBuilder(
    column: $table.valuedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AssetValuationsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $AssetValuationsTableTable> {
  $$AssetValuationsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get assetId =>
      $composableBuilder(column: $table.assetId, builder: (column) => column);

  GeneratedColumn<int> get valueMinorUnits => $composableBuilder(
    column: $table.valueMinorUnits,
    builder: (column) => column,
  );

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<int> get valuedAt =>
      $composableBuilder(column: $table.valuedAt, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$AssetValuationsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AssetValuationsTableTable,
          AssetValuationsTableData,
          $$AssetValuationsTableTableFilterComposer,
          $$AssetValuationsTableTableOrderingComposer,
          $$AssetValuationsTableTableAnnotationComposer,
          $$AssetValuationsTableTableCreateCompanionBuilder,
          $$AssetValuationsTableTableUpdateCompanionBuilder,
          (
            AssetValuationsTableData,
            BaseReferences<
              _$AppDatabase,
              $AssetValuationsTableTable,
              AssetValuationsTableData
            >,
          ),
          AssetValuationsTableData,
          PrefetchHooks Function()
        > {
  $$AssetValuationsTableTableTableManager(
    _$AppDatabase db,
    $AssetValuationsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AssetValuationsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AssetValuationsTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$AssetValuationsTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> assetId = const Value.absent(),
                Value<int> valueMinorUnits = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<int> valuedAt = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AssetValuationsTableCompanion(
                id: id,
                assetId: assetId,
                valueMinorUnits: valueMinorUnits,
                currency: currency,
                valuedAt: valuedAt,
                notes: notes,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String assetId,
                required int valueMinorUnits,
                required String currency,
                required int valuedAt,
                Value<String?> notes = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => AssetValuationsTableCompanion.insert(
                id: id,
                assetId: assetId,
                valueMinorUnits: valueMinorUnits,
                currency: currency,
                valuedAt: valuedAt,
                notes: notes,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $AssetValuationsTableTable,
                    AssetValuationsTableData
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    $AssetValuationsTableTable,
                    AssetValuationsTableData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AssetValuationsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AssetValuationsTableTable,
      AssetValuationsTableData,
      $$AssetValuationsTableTableFilterComposer,
      $$AssetValuationsTableTableOrderingComposer,
      $$AssetValuationsTableTableAnnotationComposer,
      $$AssetValuationsTableTableCreateCompanionBuilder,
      $$AssetValuationsTableTableUpdateCompanionBuilder,
      (
        AssetValuationsTableData,
        BaseReferences<
          _$AppDatabase,
          $AssetValuationsTableTable,
          AssetValuationsTableData
        >,
      ),
      AssetValuationsTableData,
      PrefetchHooks Function()
    >;
typedef $$XpEventsTableTableCreateCompanionBuilder =
    XpEventsTableCompanion Function({
      required String id,
      required String eventKey,
      required int xp,
      required String source,
      required int occurredAt,
      required int createdAt,
      Value<int> rowid,
    });
typedef $$XpEventsTableTableUpdateCompanionBuilder =
    XpEventsTableCompanion Function({
      Value<String> id,
      Value<String> eventKey,
      Value<int> xp,
      Value<String> source,
      Value<int> occurredAt,
      Value<int> createdAt,
      Value<int> rowid,
    });

class $$XpEventsTableTableFilterComposer
    extends Composer<_$AppDatabase, $XpEventsTableTable> {
  $$XpEventsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get eventKey => $composableBuilder(
    column: $table.eventKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get xp => $composableBuilder(
    column: $table.xp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$XpEventsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $XpEventsTableTable> {
  $$XpEventsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get eventKey => $composableBuilder(
    column: $table.eventKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get xp => $composableBuilder(
    column: $table.xp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$XpEventsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $XpEventsTableTable> {
  $$XpEventsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get eventKey =>
      $composableBuilder(column: $table.eventKey, builder: (column) => column);

  GeneratedColumn<int> get xp =>
      $composableBuilder(column: $table.xp, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<int> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$XpEventsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $XpEventsTableTable,
          XpEventsTableData,
          $$XpEventsTableTableFilterComposer,
          $$XpEventsTableTableOrderingComposer,
          $$XpEventsTableTableAnnotationComposer,
          $$XpEventsTableTableCreateCompanionBuilder,
          $$XpEventsTableTableUpdateCompanionBuilder,
          (
            XpEventsTableData,
            BaseReferences<
              _$AppDatabase,
              $XpEventsTableTable,
              XpEventsTableData
            >,
          ),
          XpEventsTableData,
          PrefetchHooks Function()
        > {
  $$XpEventsTableTableTableManager(_$AppDatabase db, $XpEventsTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$XpEventsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$XpEventsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$XpEventsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> eventKey = const Value.absent(),
                Value<int> xp = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<int> occurredAt = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => XpEventsTableCompanion(
                id: id,
                eventKey: eventKey,
                xp: xp,
                source: source,
                occurredAt: occurredAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String eventKey,
                required int xp,
                required String source,
                required int occurredAt,
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => XpEventsTableCompanion.insert(
                id: id,
                eventKey: eventKey,
                xp: xp,
                source: source,
                occurredAt: occurredAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$XpEventsTableTable, XpEventsTableData>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $XpEventsTableTable,
                    XpEventsTableData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$XpEventsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $XpEventsTableTable,
      XpEventsTableData,
      $$XpEventsTableTableFilterComposer,
      $$XpEventsTableTableOrderingComposer,
      $$XpEventsTableTableAnnotationComposer,
      $$XpEventsTableTableCreateCompanionBuilder,
      $$XpEventsTableTableUpdateCompanionBuilder,
      (
        XpEventsTableData,
        BaseReferences<_$AppDatabase, $XpEventsTableTable, XpEventsTableData>,
      ),
      XpEventsTableData,
      PrefetchHooks Function()
    >;
typedef $$AchievementUnlocksTableTableCreateCompanionBuilder =
    AchievementUnlocksTableCompanion Function({
      required String achievementId,
      required int xpAwarded,
      required int unlockedAt,
      required int createdAt,
      Value<int> rowid,
    });
typedef $$AchievementUnlocksTableTableUpdateCompanionBuilder =
    AchievementUnlocksTableCompanion Function({
      Value<String> achievementId,
      Value<int> xpAwarded,
      Value<int> unlockedAt,
      Value<int> createdAt,
      Value<int> rowid,
    });

class $$AchievementUnlocksTableTableFilterComposer
    extends Composer<_$AppDatabase, $AchievementUnlocksTableTable> {
  $$AchievementUnlocksTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get achievementId => $composableBuilder(
    column: $table.achievementId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get xpAwarded => $composableBuilder(
    column: $table.xpAwarded,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get unlockedAt => $composableBuilder(
    column: $table.unlockedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AchievementUnlocksTableTableOrderingComposer
    extends Composer<_$AppDatabase, $AchievementUnlocksTableTable> {
  $$AchievementUnlocksTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get achievementId => $composableBuilder(
    column: $table.achievementId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get xpAwarded => $composableBuilder(
    column: $table.xpAwarded,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get unlockedAt => $composableBuilder(
    column: $table.unlockedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AchievementUnlocksTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $AchievementUnlocksTableTable> {
  $$AchievementUnlocksTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get achievementId => $composableBuilder(
    column: $table.achievementId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get xpAwarded =>
      $composableBuilder(column: $table.xpAwarded, builder: (column) => column);

  GeneratedColumn<int> get unlockedAt => $composableBuilder(
    column: $table.unlockedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$AchievementUnlocksTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AchievementUnlocksTableTable,
          AchievementUnlocksTableData,
          $$AchievementUnlocksTableTableFilterComposer,
          $$AchievementUnlocksTableTableOrderingComposer,
          $$AchievementUnlocksTableTableAnnotationComposer,
          $$AchievementUnlocksTableTableCreateCompanionBuilder,
          $$AchievementUnlocksTableTableUpdateCompanionBuilder,
          (
            AchievementUnlocksTableData,
            BaseReferences<
              _$AppDatabase,
              $AchievementUnlocksTableTable,
              AchievementUnlocksTableData
            >,
          ),
          AchievementUnlocksTableData,
          PrefetchHooks Function()
        > {
  $$AchievementUnlocksTableTableTableManager(
    _$AppDatabase db,
    $AchievementUnlocksTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AchievementUnlocksTableTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$AchievementUnlocksTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$AchievementUnlocksTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> achievementId = const Value.absent(),
                Value<int> xpAwarded = const Value.absent(),
                Value<int> unlockedAt = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AchievementUnlocksTableCompanion(
                achievementId: achievementId,
                xpAwarded: xpAwarded,
                unlockedAt: unlockedAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String achievementId,
                required int xpAwarded,
                required int unlockedAt,
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => AchievementUnlocksTableCompanion.insert(
                achievementId: achievementId,
                xpAwarded: xpAwarded,
                unlockedAt: unlockedAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $AchievementUnlocksTableTable,
                    AchievementUnlocksTableData
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    $AchievementUnlocksTableTable,
                    AchievementUnlocksTableData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AchievementUnlocksTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AchievementUnlocksTableTable,
      AchievementUnlocksTableData,
      $$AchievementUnlocksTableTableFilterComposer,
      $$AchievementUnlocksTableTableOrderingComposer,
      $$AchievementUnlocksTableTableAnnotationComposer,
      $$AchievementUnlocksTableTableCreateCompanionBuilder,
      $$AchievementUnlocksTableTableUpdateCompanionBuilder,
      (
        AchievementUnlocksTableData,
        BaseReferences<
          _$AppDatabase,
          $AchievementUnlocksTableTable,
          AchievementUnlocksTableData
        >,
      ),
      AchievementUnlocksTableData,
      PrefetchHooks Function()
    >;
typedef $$NetWorthSnapshotsTableTableCreateCompanionBuilder =
    NetWorthSnapshotsTableCompanion Function({
      required String id,
      required String dayKey,
      required int capturedAt,
      required int netWorthMinorUnits,
      required int assetsMinorUnits,
      required int liabilitiesMinorUnits,
      required int commitmentsMinorUnits,
      required String currency,
      Value<int> rowid,
    });
typedef $$NetWorthSnapshotsTableTableUpdateCompanionBuilder =
    NetWorthSnapshotsTableCompanion Function({
      Value<String> id,
      Value<String> dayKey,
      Value<int> capturedAt,
      Value<int> netWorthMinorUnits,
      Value<int> assetsMinorUnits,
      Value<int> liabilitiesMinorUnits,
      Value<int> commitmentsMinorUnits,
      Value<String> currency,
      Value<int> rowid,
    });

class $$NetWorthSnapshotsTableTableFilterComposer
    extends Composer<_$AppDatabase, $NetWorthSnapshotsTableTable> {
  $$NetWorthSnapshotsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dayKey => $composableBuilder(
    column: $table.dayKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get capturedAt => $composableBuilder(
    column: $table.capturedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get netWorthMinorUnits => $composableBuilder(
    column: $table.netWorthMinorUnits,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get assetsMinorUnits => $composableBuilder(
    column: $table.assetsMinorUnits,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get liabilitiesMinorUnits => $composableBuilder(
    column: $table.liabilitiesMinorUnits,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get commitmentsMinorUnits => $composableBuilder(
    column: $table.commitmentsMinorUnits,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );
}

class $$NetWorthSnapshotsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $NetWorthSnapshotsTableTable> {
  $$NetWorthSnapshotsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dayKey => $composableBuilder(
    column: $table.dayKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get capturedAt => $composableBuilder(
    column: $table.capturedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get netWorthMinorUnits => $composableBuilder(
    column: $table.netWorthMinorUnits,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get assetsMinorUnits => $composableBuilder(
    column: $table.assetsMinorUnits,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get liabilitiesMinorUnits => $composableBuilder(
    column: $table.liabilitiesMinorUnits,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get commitmentsMinorUnits => $composableBuilder(
    column: $table.commitmentsMinorUnits,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$NetWorthSnapshotsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $NetWorthSnapshotsTableTable> {
  $$NetWorthSnapshotsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get dayKey =>
      $composableBuilder(column: $table.dayKey, builder: (column) => column);

  GeneratedColumn<int> get capturedAt => $composableBuilder(
    column: $table.capturedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get netWorthMinorUnits => $composableBuilder(
    column: $table.netWorthMinorUnits,
    builder: (column) => column,
  );

  GeneratedColumn<int> get assetsMinorUnits => $composableBuilder(
    column: $table.assetsMinorUnits,
    builder: (column) => column,
  );

  GeneratedColumn<int> get liabilitiesMinorUnits => $composableBuilder(
    column: $table.liabilitiesMinorUnits,
    builder: (column) => column,
  );

  GeneratedColumn<int> get commitmentsMinorUnits => $composableBuilder(
    column: $table.commitmentsMinorUnits,
    builder: (column) => column,
  );

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);
}

class $$NetWorthSnapshotsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $NetWorthSnapshotsTableTable,
          NetWorthSnapshotsTableData,
          $$NetWorthSnapshotsTableTableFilterComposer,
          $$NetWorthSnapshotsTableTableOrderingComposer,
          $$NetWorthSnapshotsTableTableAnnotationComposer,
          $$NetWorthSnapshotsTableTableCreateCompanionBuilder,
          $$NetWorthSnapshotsTableTableUpdateCompanionBuilder,
          (
            NetWorthSnapshotsTableData,
            BaseReferences<
              _$AppDatabase,
              $NetWorthSnapshotsTableTable,
              NetWorthSnapshotsTableData
            >,
          ),
          NetWorthSnapshotsTableData,
          PrefetchHooks Function()
        > {
  $$NetWorthSnapshotsTableTableTableManager(
    _$AppDatabase db,
    $NetWorthSnapshotsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NetWorthSnapshotsTableTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$NetWorthSnapshotsTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$NetWorthSnapshotsTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> dayKey = const Value.absent(),
                Value<int> capturedAt = const Value.absent(),
                Value<int> netWorthMinorUnits = const Value.absent(),
                Value<int> assetsMinorUnits = const Value.absent(),
                Value<int> liabilitiesMinorUnits = const Value.absent(),
                Value<int> commitmentsMinorUnits = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NetWorthSnapshotsTableCompanion(
                id: id,
                dayKey: dayKey,
                capturedAt: capturedAt,
                netWorthMinorUnits: netWorthMinorUnits,
                assetsMinorUnits: assetsMinorUnits,
                liabilitiesMinorUnits: liabilitiesMinorUnits,
                commitmentsMinorUnits: commitmentsMinorUnits,
                currency: currency,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String dayKey,
                required int capturedAt,
                required int netWorthMinorUnits,
                required int assetsMinorUnits,
                required int liabilitiesMinorUnits,
                required int commitmentsMinorUnits,
                required String currency,
                Value<int> rowid = const Value.absent(),
              }) => NetWorthSnapshotsTableCompanion.insert(
                id: id,
                dayKey: dayKey,
                capturedAt: capturedAt,
                netWorthMinorUnits: netWorthMinorUnits,
                assetsMinorUnits: assetsMinorUnits,
                liabilitiesMinorUnits: liabilitiesMinorUnits,
                commitmentsMinorUnits: commitmentsMinorUnits,
                currency: currency,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $NetWorthSnapshotsTableTable,
                    NetWorthSnapshotsTableData
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    $NetWorthSnapshotsTableTable,
                    NetWorthSnapshotsTableData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$NetWorthSnapshotsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $NetWorthSnapshotsTableTable,
      NetWorthSnapshotsTableData,
      $$NetWorthSnapshotsTableTableFilterComposer,
      $$NetWorthSnapshotsTableTableOrderingComposer,
      $$NetWorthSnapshotsTableTableAnnotationComposer,
      $$NetWorthSnapshotsTableTableCreateCompanionBuilder,
      $$NetWorthSnapshotsTableTableUpdateCompanionBuilder,
      (
        NetWorthSnapshotsTableData,
        BaseReferences<
          _$AppDatabase,
          $NetWorthSnapshotsTableTable,
          NetWorthSnapshotsTableData
        >,
      ),
      NetWorthSnapshotsTableData,
      PrefetchHooks Function()
    >;
typedef $$AssetContributionsTableTableCreateCompanionBuilder =
    AssetContributionsTableCompanion Function({
      required String id,
      required String assetId,
      required int amountMinorUnits,
      required String currency,
      required int contributedAt,
      Value<String?> note,
      required int createdAt,
      required int updatedAt,
      Value<int> rowid,
    });
typedef $$AssetContributionsTableTableUpdateCompanionBuilder =
    AssetContributionsTableCompanion Function({
      Value<String> id,
      Value<String> assetId,
      Value<int> amountMinorUnits,
      Value<String> currency,
      Value<int> contributedAt,
      Value<String?> note,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int> rowid,
    });

class $$AssetContributionsTableTableFilterComposer
    extends Composer<_$AppDatabase, $AssetContributionsTableTable> {
  $$AssetContributionsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get assetId => $composableBuilder(
    column: $table.assetId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountMinorUnits => $composableBuilder(
    column: $table.amountMinorUnits,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get contributedAt => $composableBuilder(
    column: $table.contributedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AssetContributionsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $AssetContributionsTableTable> {
  $$AssetContributionsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get assetId => $composableBuilder(
    column: $table.assetId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountMinorUnits => $composableBuilder(
    column: $table.amountMinorUnits,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get contributedAt => $composableBuilder(
    column: $table.contributedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AssetContributionsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $AssetContributionsTableTable> {
  $$AssetContributionsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get assetId =>
      $composableBuilder(column: $table.assetId, builder: (column) => column);

  GeneratedColumn<int> get amountMinorUnits => $composableBuilder(
    column: $table.amountMinorUnits,
    builder: (column) => column,
  );

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<int> get contributedAt => $composableBuilder(
    column: $table.contributedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$AssetContributionsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AssetContributionsTableTable,
          AssetContributionsTableData,
          $$AssetContributionsTableTableFilterComposer,
          $$AssetContributionsTableTableOrderingComposer,
          $$AssetContributionsTableTableAnnotationComposer,
          $$AssetContributionsTableTableCreateCompanionBuilder,
          $$AssetContributionsTableTableUpdateCompanionBuilder,
          (
            AssetContributionsTableData,
            BaseReferences<
              _$AppDatabase,
              $AssetContributionsTableTable,
              AssetContributionsTableData
            >,
          ),
          AssetContributionsTableData,
          PrefetchHooks Function()
        > {
  $$AssetContributionsTableTableTableManager(
    _$AppDatabase db,
    $AssetContributionsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AssetContributionsTableTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$AssetContributionsTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$AssetContributionsTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> assetId = const Value.absent(),
                Value<int> amountMinorUnits = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<int> contributedAt = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AssetContributionsTableCompanion(
                id: id,
                assetId: assetId,
                amountMinorUnits: amountMinorUnits,
                currency: currency,
                contributedAt: contributedAt,
                note: note,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String assetId,
                required int amountMinorUnits,
                required String currency,
                required int contributedAt,
                Value<String?> note = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => AssetContributionsTableCompanion.insert(
                id: id,
                assetId: assetId,
                amountMinorUnits: amountMinorUnits,
                currency: currency,
                contributedAt: contributedAt,
                note: note,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $AssetContributionsTableTable,
                    AssetContributionsTableData
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    $AssetContributionsTableTable,
                    AssetContributionsTableData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AssetContributionsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AssetContributionsTableTable,
      AssetContributionsTableData,
      $$AssetContributionsTableTableFilterComposer,
      $$AssetContributionsTableTableOrderingComposer,
      $$AssetContributionsTableTableAnnotationComposer,
      $$AssetContributionsTableTableCreateCompanionBuilder,
      $$AssetContributionsTableTableUpdateCompanionBuilder,
      (
        AssetContributionsTableData,
        BaseReferences<
          _$AppDatabase,
          $AssetContributionsTableTable,
          AssetContributionsTableData
        >,
      ),
      AssetContributionsTableData,
      PrefetchHooks Function()
    >;
typedef $$CommitmentsTableTableCreateCompanionBuilder =
    CommitmentsTableCompanion Function({
      required String id,
      required String label,
      required int amountMinorUnits,
      required String currency,
      required String kind,
      Value<int?> dueDate,
      required int recurring,
      required int createdAt,
      required int updatedAt,
      Value<int> rowid,
    });
typedef $$CommitmentsTableTableUpdateCompanionBuilder =
    CommitmentsTableCompanion Function({
      Value<String> id,
      Value<String> label,
      Value<int> amountMinorUnits,
      Value<String> currency,
      Value<String> kind,
      Value<int?> dueDate,
      Value<int> recurring,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int> rowid,
    });

class $$CommitmentsTableTableFilterComposer
    extends Composer<_$AppDatabase, $CommitmentsTableTable> {
  $$CommitmentsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountMinorUnits => $composableBuilder(
    column: $table.amountMinorUnits,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dueDate => $composableBuilder(
    column: $table.dueDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get recurring => $composableBuilder(
    column: $table.recurring,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CommitmentsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $CommitmentsTableTable> {
  $$CommitmentsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountMinorUnits => $composableBuilder(
    column: $table.amountMinorUnits,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dueDate => $composableBuilder(
    column: $table.dueDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get recurring => $composableBuilder(
    column: $table.recurring,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CommitmentsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $CommitmentsTableTable> {
  $$CommitmentsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<int> get amountMinorUnits => $composableBuilder(
    column: $table.amountMinorUnits,
    builder: (column) => column,
  );

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get dueDate =>
      $composableBuilder(column: $table.dueDate, builder: (column) => column);

  GeneratedColumn<int> get recurring =>
      $composableBuilder(column: $table.recurring, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$CommitmentsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CommitmentsTableTable,
          CommitmentsTableData,
          $$CommitmentsTableTableFilterComposer,
          $$CommitmentsTableTableOrderingComposer,
          $$CommitmentsTableTableAnnotationComposer,
          $$CommitmentsTableTableCreateCompanionBuilder,
          $$CommitmentsTableTableUpdateCompanionBuilder,
          (
            CommitmentsTableData,
            BaseReferences<
              _$AppDatabase,
              $CommitmentsTableTable,
              CommitmentsTableData
            >,
          ),
          CommitmentsTableData,
          PrefetchHooks Function()
        > {
  $$CommitmentsTableTableTableManager(
    _$AppDatabase db,
    $CommitmentsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CommitmentsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CommitmentsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CommitmentsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<int> amountMinorUnits = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<int?> dueDate = const Value.absent(),
                Value<int> recurring = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CommitmentsTableCompanion(
                id: id,
                label: label,
                amountMinorUnits: amountMinorUnits,
                currency: currency,
                kind: kind,
                dueDate: dueDate,
                recurring: recurring,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String label,
                required int amountMinorUnits,
                required String currency,
                required String kind,
                Value<int?> dueDate = const Value.absent(),
                required int recurring,
                required int createdAt,
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => CommitmentsTableCompanion.insert(
                id: id,
                label: label,
                amountMinorUnits: amountMinorUnits,
                currency: currency,
                kind: kind,
                dueDate: dueDate,
                recurring: recurring,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CommitmentsTableTable, CommitmentsTableData>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $CommitmentsTableTable,
                    CommitmentsTableData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CommitmentsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CommitmentsTableTable,
      CommitmentsTableData,
      $$CommitmentsTableTableFilterComposer,
      $$CommitmentsTableTableOrderingComposer,
      $$CommitmentsTableTableAnnotationComposer,
      $$CommitmentsTableTableCreateCompanionBuilder,
      $$CommitmentsTableTableUpdateCompanionBuilder,
      (
        CommitmentsTableData,
        BaseReferences<
          _$AppDatabase,
          $CommitmentsTableTable,
          CommitmentsTableData
        >,
      ),
      CommitmentsTableData,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$AccountsTableTableTableManager get accountsTable =>
      $$AccountsTableTableTableManager(_db, _db.accountsTable);
  $$CategoriesTableTableTableManager get categoriesTable =>
      $$CategoriesTableTableTableManager(_db, _db.categoriesTable);
  $$TransactionsTableTableTableManager get transactionsTable =>
      $$TransactionsTableTableTableManager(_db, _db.transactionsTable);
  $$AssetsTableTableTableManager get assetsTable =>
      $$AssetsTableTableTableManager(_db, _db.assetsTable);
  $$AssetValuationsTableTableTableManager get assetValuationsTable =>
      $$AssetValuationsTableTableTableManager(_db, _db.assetValuationsTable);
  $$XpEventsTableTableTableManager get xpEventsTable =>
      $$XpEventsTableTableTableManager(_db, _db.xpEventsTable);
  $$AchievementUnlocksTableTableTableManager get achievementUnlocksTable =>
      $$AchievementUnlocksTableTableTableManager(
        _db,
        _db.achievementUnlocksTable,
      );
  $$NetWorthSnapshotsTableTableTableManager get netWorthSnapshotsTable =>
      $$NetWorthSnapshotsTableTableTableManager(
        _db,
        _db.netWorthSnapshotsTable,
      );
  $$AssetContributionsTableTableTableManager get assetContributionsTable =>
      $$AssetContributionsTableTableTableManager(
        _db,
        _db.assetContributionsTable,
      );
  $$CommitmentsTableTableTableManager get commitmentsTable =>
      $$CommitmentsTableTableTableManager(_db, _db.commitmentsTable);
}
