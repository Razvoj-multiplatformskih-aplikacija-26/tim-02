// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'local_database.dart';

// ignore_for_file: type=lint
class $StoredTacticsTable extends StoredTactics
    with TableInfo<$StoredTacticsTable, StoredTactic> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StoredTacticsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contractMeta = const VerificationMeta(
    'contract',
  );
  @override
  late final GeneratedColumn<String> contract = GeneratedColumn<String>(
    'contract',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, contract];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stored_tactics';
  @override
  VerificationContext validateIntegrity(
    Insertable<StoredTactic> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('contract')) {
      context.handle(
        _contractMeta,
        contract.isAcceptableOrUnknown(data['contract']!, _contractMeta),
      );
    } else if (isInserting) {
      context.missing(_contractMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StoredTactic map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StoredTactic(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      contract: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}contract'],
      )!,
    );
  }

  @override
  $StoredTacticsTable createAlias(String alias) {
    return $StoredTacticsTable(attachedDatabase, alias);
  }
}

class StoredTactic extends DataClass implements Insertable<StoredTactic> {
  final String id;
  final String contract;
  const StoredTactic({required this.id, required this.contract});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['contract'] = Variable<String>(contract);
    return map;
  }

  StoredTacticsCompanion toCompanion(bool nullToAbsent) {
    return StoredTacticsCompanion(id: Value(id), contract: Value(contract));
  }

  factory StoredTactic.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StoredTactic(
      id: serializer.fromJson<String>(json['id']),
      contract: serializer.fromJson<String>(json['contract']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'contract': serializer.toJson<String>(contract),
    };
  }

  StoredTactic copyWith({String? id, String? contract}) =>
      StoredTactic(id: id ?? this.id, contract: contract ?? this.contract);
  StoredTactic copyWithCompanion(StoredTacticsCompanion data) {
    return StoredTactic(
      id: data.id.present ? data.id.value : this.id,
      contract: data.contract.present ? data.contract.value : this.contract,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StoredTactic(')
          ..write('id: $id, ')
          ..write('contract: $contract')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, contract);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StoredTactic &&
          other.id == this.id &&
          other.contract == this.contract);
}

class StoredTacticsCompanion extends UpdateCompanion<StoredTactic> {
  final Value<String> id;
  final Value<String> contract;
  final Value<int> rowid;
  const StoredTacticsCompanion({
    this.id = const Value.absent(),
    this.contract = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StoredTacticsCompanion.insert({
    required String id,
    required String contract,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       contract = Value(contract);
  static Insertable<StoredTactic> custom({
    Expression<String>? id,
    Expression<String>? contract,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (contract != null) 'contract': contract,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StoredTacticsCompanion copyWith({
    Value<String>? id,
    Value<String>? contract,
    Value<int>? rowid,
  }) {
    return StoredTacticsCompanion(
      id: id ?? this.id,
      contract: contract ?? this.contract,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (contract.present) {
      map['contract'] = Variable<String>(contract.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StoredTacticsCompanion(')
          ..write('id: $id, ')
          ..write('contract: $contract, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StoredTierListsTable extends StoredTierLists
    with TableInfo<$StoredTierListsTable, StoredTierList> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StoredTierListsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _patchMeta = const VerificationMeta('patch');
  @override
  late final GeneratedColumn<String> patch = GeneratedColumn<String>(
    'patch',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contractMeta = const VerificationMeta(
    'contract',
  );
  @override
  late final GeneratedColumn<String> contract = GeneratedColumn<String>(
    'contract',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _patchesMeta = const VerificationMeta(
    'patches',
  );
  @override
  late final GeneratedColumn<String> patches = GeneratedColumn<String>(
    'patches',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _refreshedAtMeta = const VerificationMeta(
    'refreshedAt',
  );
  @override
  late final GeneratedColumn<DateTime> refreshedAt = GeneratedColumn<DateTime>(
    'refreshed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [patch, contract, patches, refreshedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stored_tier_lists';
  @override
  VerificationContext validateIntegrity(
    Insertable<StoredTierList> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('patch')) {
      context.handle(
        _patchMeta,
        patch.isAcceptableOrUnknown(data['patch']!, _patchMeta),
      );
    } else if (isInserting) {
      context.missing(_patchMeta);
    }
    if (data.containsKey('contract')) {
      context.handle(
        _contractMeta,
        contract.isAcceptableOrUnknown(data['contract']!, _contractMeta),
      );
    } else if (isInserting) {
      context.missing(_contractMeta);
    }
    if (data.containsKey('patches')) {
      context.handle(
        _patchesMeta,
        patches.isAcceptableOrUnknown(data['patches']!, _patchesMeta),
      );
    }
    if (data.containsKey('refreshed_at')) {
      context.handle(
        _refreshedAtMeta,
        refreshedAt.isAcceptableOrUnknown(
          data['refreshed_at']!,
          _refreshedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_refreshedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {patch};
  @override
  StoredTierList map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StoredTierList(
      patch: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}patch'],
      )!,
      contract: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}contract'],
      )!,
      patches: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}patches'],
      )!,
      refreshedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}refreshed_at'],
      )!,
    );
  }

  @override
  $StoredTierListsTable createAlias(String alias) {
    return $StoredTierListsTable(attachedDatabase, alias);
  }
}

class StoredTierList extends DataClass implements Insertable<StoredTierList> {
  final String patch;
  final String contract;
  final String patches;
  final DateTime refreshedAt;
  const StoredTierList({
    required this.patch,
    required this.contract,
    required this.patches,
    required this.refreshedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['patch'] = Variable<String>(patch);
    map['contract'] = Variable<String>(contract);
    map['patches'] = Variable<String>(patches);
    map['refreshed_at'] = Variable<DateTime>(refreshedAt);
    return map;
  }

  StoredTierListsCompanion toCompanion(bool nullToAbsent) {
    return StoredTierListsCompanion(
      patch: Value(patch),
      contract: Value(contract),
      patches: Value(patches),
      refreshedAt: Value(refreshedAt),
    );
  }

  factory StoredTierList.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StoredTierList(
      patch: serializer.fromJson<String>(json['patch']),
      contract: serializer.fromJson<String>(json['contract']),
      patches: serializer.fromJson<String>(json['patches']),
      refreshedAt: serializer.fromJson<DateTime>(json['refreshedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'patch': serializer.toJson<String>(patch),
      'contract': serializer.toJson<String>(contract),
      'patches': serializer.toJson<String>(patches),
      'refreshedAt': serializer.toJson<DateTime>(refreshedAt),
    };
  }

  StoredTierList copyWith({
    String? patch,
    String? contract,
    String? patches,
    DateTime? refreshedAt,
  }) => StoredTierList(
    patch: patch ?? this.patch,
    contract: contract ?? this.contract,
    patches: patches ?? this.patches,
    refreshedAt: refreshedAt ?? this.refreshedAt,
  );
  StoredTierList copyWithCompanion(StoredTierListsCompanion data) {
    return StoredTierList(
      patch: data.patch.present ? data.patch.value : this.patch,
      contract: data.contract.present ? data.contract.value : this.contract,
      patches: data.patches.present ? data.patches.value : this.patches,
      refreshedAt: data.refreshedAt.present
          ? data.refreshedAt.value
          : this.refreshedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StoredTierList(')
          ..write('patch: $patch, ')
          ..write('contract: $contract, ')
          ..write('patches: $patches, ')
          ..write('refreshedAt: $refreshedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(patch, contract, patches, refreshedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StoredTierList &&
          other.patch == this.patch &&
          other.contract == this.contract &&
          other.patches == this.patches &&
          other.refreshedAt == this.refreshedAt);
}

class StoredTierListsCompanion extends UpdateCompanion<StoredTierList> {
  final Value<String> patch;
  final Value<String> contract;
  final Value<String> patches;
  final Value<DateTime> refreshedAt;
  final Value<int> rowid;
  const StoredTierListsCompanion({
    this.patch = const Value.absent(),
    this.contract = const Value.absent(),
    this.patches = const Value.absent(),
    this.refreshedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StoredTierListsCompanion.insert({
    required String patch,
    required String contract,
    this.patches = const Value.absent(),
    required DateTime refreshedAt,
    this.rowid = const Value.absent(),
  }) : patch = Value(patch),
       contract = Value(contract),
       refreshedAt = Value(refreshedAt);
  static Insertable<StoredTierList> custom({
    Expression<String>? patch,
    Expression<String>? contract,
    Expression<String>? patches,
    Expression<DateTime>? refreshedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (patch != null) 'patch': patch,
      if (contract != null) 'contract': contract,
      if (patches != null) 'patches': patches,
      if (refreshedAt != null) 'refreshed_at': refreshedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StoredTierListsCompanion copyWith({
    Value<String>? patch,
    Value<String>? contract,
    Value<String>? patches,
    Value<DateTime>? refreshedAt,
    Value<int>? rowid,
  }) {
    return StoredTierListsCompanion(
      patch: patch ?? this.patch,
      contract: contract ?? this.contract,
      patches: patches ?? this.patches,
      refreshedAt: refreshedAt ?? this.refreshedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (patch.present) {
      map['patch'] = Variable<String>(patch.value);
    }
    if (contract.present) {
      map['contract'] = Variable<String>(contract.value);
    }
    if (patches.present) {
      map['patches'] = Variable<String>(patches.value);
    }
    if (refreshedAt.present) {
      map['refreshed_at'] = Variable<DateTime>(refreshedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StoredTierListsCompanion(')
          ..write('patch: $patch, ')
          ..write('contract: $contract, ')
          ..write('patches: $patches, ')
          ..write('refreshedAt: $refreshedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SignedInUsersTable extends SignedInUsers
    with TableInfo<$SignedInUsersTable, SignedInUser> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SignedInUsersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contractMeta = const VerificationMeta(
    'contract',
  );
  @override
  late final GeneratedColumn<String> contract = GeneratedColumn<String>(
    'contract',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, contract];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'signed_in_users';
  @override
  VerificationContext validateIntegrity(
    Insertable<SignedInUser> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('contract')) {
      context.handle(
        _contractMeta,
        contract.isAcceptableOrUnknown(data['contract']!, _contractMeta),
      );
    } else if (isInserting) {
      context.missing(_contractMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SignedInUser map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SignedInUser(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      contract: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}contract'],
      )!,
    );
  }

  @override
  $SignedInUsersTable createAlias(String alias) {
    return $SignedInUsersTable(attachedDatabase, alias);
  }
}

class SignedInUser extends DataClass implements Insertable<SignedInUser> {
  final String id;
  final String contract;
  const SignedInUser({required this.id, required this.contract});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['contract'] = Variable<String>(contract);
    return map;
  }

  SignedInUsersCompanion toCompanion(bool nullToAbsent) {
    return SignedInUsersCompanion(id: Value(id), contract: Value(contract));
  }

  factory SignedInUser.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SignedInUser(
      id: serializer.fromJson<String>(json['id']),
      contract: serializer.fromJson<String>(json['contract']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'contract': serializer.toJson<String>(contract),
    };
  }

  SignedInUser copyWith({String? id, String? contract}) =>
      SignedInUser(id: id ?? this.id, contract: contract ?? this.contract);
  SignedInUser copyWithCompanion(SignedInUsersCompanion data) {
    return SignedInUser(
      id: data.id.present ? data.id.value : this.id,
      contract: data.contract.present ? data.contract.value : this.contract,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SignedInUser(')
          ..write('id: $id, ')
          ..write('contract: $contract')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, contract);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SignedInUser &&
          other.id == this.id &&
          other.contract == this.contract);
}

class SignedInUsersCompanion extends UpdateCompanion<SignedInUser> {
  final Value<String> id;
  final Value<String> contract;
  final Value<int> rowid;
  const SignedInUsersCompanion({
    this.id = const Value.absent(),
    this.contract = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SignedInUsersCompanion.insert({
    required String id,
    required String contract,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       contract = Value(contract);
  static Insertable<SignedInUser> custom({
    Expression<String>? id,
    Expression<String>? contract,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (contract != null) 'contract': contract,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SignedInUsersCompanion copyWith({
    Value<String>? id,
    Value<String>? contract,
    Value<int>? rowid,
  }) {
    return SignedInUsersCompanion(
      id: id ?? this.id,
      contract: contract ?? this.contract,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (contract.present) {
      map['contract'] = Variable<String>(contract.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SignedInUsersCompanion(')
          ..write('id: $id, ')
          ..write('contract: $contract, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OutboxTable extends Outbox with TableInfo<$OutboxTable, OutboxData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutboxTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _idempotencyKeyMeta = const VerificationMeta(
    'idempotencyKey',
  );
  @override
  late final GeneratedColumn<String> idempotencyKey = GeneratedColumn<String>(
    'idempotency_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _authorIdMeta = const VerificationMeta(
    'authorId',
  );
  @override
  late final GeneratedColumn<String> authorId = GeneratedColumn<String>(
    'author_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tacticIdMeta = const VerificationMeta(
    'tacticId',
  );
  @override
  late final GeneratedColumn<String> tacticId = GeneratedColumn<String>(
    'tactic_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _changeMeta = const VerificationMeta('change');
  @override
  late final GeneratedColumn<String> change = GeneratedColumn<String>(
    'change',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fromStatusMeta = const VerificationMeta(
    'fromStatus',
  );
  @override
  late final GeneratedColumn<String> fromStatus = GeneratedColumn<String>(
    'from_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _basedOnMeta = const VerificationMeta(
    'basedOn',
  );
  @override
  late final GeneratedColumn<DateTime> basedOn = GeneratedColumn<DateTime>(
    'based_on',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _problemMeta = const VerificationMeta(
    'problem',
  );
  @override
  late final GeneratedColumn<String> problem = GeneratedColumn<String>(
    'problem',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    idempotencyKey,
    authorId,
    tacticId,
    change,
    fromStatus,
    basedOn,
    problem,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outbox';
  @override
  VerificationContext validateIntegrity(
    Insertable<OutboxData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('idempotency_key')) {
      context.handle(
        _idempotencyKeyMeta,
        idempotencyKey.isAcceptableOrUnknown(
          data['idempotency_key']!,
          _idempotencyKeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_idempotencyKeyMeta);
    }
    if (data.containsKey('author_id')) {
      context.handle(
        _authorIdMeta,
        authorId.isAcceptableOrUnknown(data['author_id']!, _authorIdMeta),
      );
    } else if (isInserting) {
      context.missing(_authorIdMeta);
    }
    if (data.containsKey('tactic_id')) {
      context.handle(
        _tacticIdMeta,
        tacticId.isAcceptableOrUnknown(data['tactic_id']!, _tacticIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tacticIdMeta);
    }
    if (data.containsKey('change')) {
      context.handle(
        _changeMeta,
        change.isAcceptableOrUnknown(data['change']!, _changeMeta),
      );
    } else if (isInserting) {
      context.missing(_changeMeta);
    }
    if (data.containsKey('from_status')) {
      context.handle(
        _fromStatusMeta,
        fromStatus.isAcceptableOrUnknown(data['from_status']!, _fromStatusMeta),
      );
    } else if (isInserting) {
      context.missing(_fromStatusMeta);
    }
    if (data.containsKey('based_on')) {
      context.handle(
        _basedOnMeta,
        basedOn.isAcceptableOrUnknown(data['based_on']!, _basedOnMeta),
      );
    } else if (isInserting) {
      context.missing(_basedOnMeta);
    }
    if (data.containsKey('problem')) {
      context.handle(
        _problemMeta,
        problem.isAcceptableOrUnknown(data['problem']!, _problemMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OutboxData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutboxData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      idempotencyKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}idempotency_key'],
      )!,
      authorId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author_id'],
      )!,
      tacticId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tactic_id'],
      )!,
      change: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}change'],
      )!,
      fromStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}from_status'],
      )!,
      basedOn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}based_on'],
      )!,
      problem: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}problem'],
      ),
    );
  }

  @override
  $OutboxTable createAlias(String alias) {
    return $OutboxTable(attachedDatabase, alias);
  }
}

class OutboxData extends DataClass implements Insertable<OutboxData> {
  final int id;
  final String idempotencyKey;
  final String authorId;
  final String tacticId;
  final String change;
  final String fromStatus;
  final DateTime basedOn;
  final String? problem;
  const OutboxData({
    required this.id,
    required this.idempotencyKey,
    required this.authorId,
    required this.tacticId,
    required this.change,
    required this.fromStatus,
    required this.basedOn,
    this.problem,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['idempotency_key'] = Variable<String>(idempotencyKey);
    map['author_id'] = Variable<String>(authorId);
    map['tactic_id'] = Variable<String>(tacticId);
    map['change'] = Variable<String>(change);
    map['from_status'] = Variable<String>(fromStatus);
    map['based_on'] = Variable<DateTime>(basedOn);
    if (!nullToAbsent || problem != null) {
      map['problem'] = Variable<String>(problem);
    }
    return map;
  }

  OutboxCompanion toCompanion(bool nullToAbsent) {
    return OutboxCompanion(
      id: Value(id),
      idempotencyKey: Value(idempotencyKey),
      authorId: Value(authorId),
      tacticId: Value(tacticId),
      change: Value(change),
      fromStatus: Value(fromStatus),
      basedOn: Value(basedOn),
      problem: problem == null && nullToAbsent
          ? const Value.absent()
          : Value(problem),
    );
  }

  factory OutboxData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutboxData(
      id: serializer.fromJson<int>(json['id']),
      idempotencyKey: serializer.fromJson<String>(json['idempotencyKey']),
      authorId: serializer.fromJson<String>(json['authorId']),
      tacticId: serializer.fromJson<String>(json['tacticId']),
      change: serializer.fromJson<String>(json['change']),
      fromStatus: serializer.fromJson<String>(json['fromStatus']),
      basedOn: serializer.fromJson<DateTime>(json['basedOn']),
      problem: serializer.fromJson<String?>(json['problem']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'idempotencyKey': serializer.toJson<String>(idempotencyKey),
      'authorId': serializer.toJson<String>(authorId),
      'tacticId': serializer.toJson<String>(tacticId),
      'change': serializer.toJson<String>(change),
      'fromStatus': serializer.toJson<String>(fromStatus),
      'basedOn': serializer.toJson<DateTime>(basedOn),
      'problem': serializer.toJson<String?>(problem),
    };
  }

  OutboxData copyWith({
    int? id,
    String? idempotencyKey,
    String? authorId,
    String? tacticId,
    String? change,
    String? fromStatus,
    DateTime? basedOn,
    Value<String?> problem = const Value.absent(),
  }) => OutboxData(
    id: id ?? this.id,
    idempotencyKey: idempotencyKey ?? this.idempotencyKey,
    authorId: authorId ?? this.authorId,
    tacticId: tacticId ?? this.tacticId,
    change: change ?? this.change,
    fromStatus: fromStatus ?? this.fromStatus,
    basedOn: basedOn ?? this.basedOn,
    problem: problem.present ? problem.value : this.problem,
  );
  OutboxData copyWithCompanion(OutboxCompanion data) {
    return OutboxData(
      id: data.id.present ? data.id.value : this.id,
      idempotencyKey: data.idempotencyKey.present
          ? data.idempotencyKey.value
          : this.idempotencyKey,
      authorId: data.authorId.present ? data.authorId.value : this.authorId,
      tacticId: data.tacticId.present ? data.tacticId.value : this.tacticId,
      change: data.change.present ? data.change.value : this.change,
      fromStatus: data.fromStatus.present
          ? data.fromStatus.value
          : this.fromStatus,
      basedOn: data.basedOn.present ? data.basedOn.value : this.basedOn,
      problem: data.problem.present ? data.problem.value : this.problem,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutboxData(')
          ..write('id: $id, ')
          ..write('idempotencyKey: $idempotencyKey, ')
          ..write('authorId: $authorId, ')
          ..write('tacticId: $tacticId, ')
          ..write('change: $change, ')
          ..write('fromStatus: $fromStatus, ')
          ..write('basedOn: $basedOn, ')
          ..write('problem: $problem')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    idempotencyKey,
    authorId,
    tacticId,
    change,
    fromStatus,
    basedOn,
    problem,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutboxData &&
          other.id == this.id &&
          other.idempotencyKey == this.idempotencyKey &&
          other.authorId == this.authorId &&
          other.tacticId == this.tacticId &&
          other.change == this.change &&
          other.fromStatus == this.fromStatus &&
          other.basedOn == this.basedOn &&
          other.problem == this.problem);
}

class OutboxCompanion extends UpdateCompanion<OutboxData> {
  final Value<int> id;
  final Value<String> idempotencyKey;
  final Value<String> authorId;
  final Value<String> tacticId;
  final Value<String> change;
  final Value<String> fromStatus;
  final Value<DateTime> basedOn;
  final Value<String?> problem;
  const OutboxCompanion({
    this.id = const Value.absent(),
    this.idempotencyKey = const Value.absent(),
    this.authorId = const Value.absent(),
    this.tacticId = const Value.absent(),
    this.change = const Value.absent(),
    this.fromStatus = const Value.absent(),
    this.basedOn = const Value.absent(),
    this.problem = const Value.absent(),
  });
  OutboxCompanion.insert({
    this.id = const Value.absent(),
    required String idempotencyKey,
    required String authorId,
    required String tacticId,
    required String change,
    required String fromStatus,
    required DateTime basedOn,
    this.problem = const Value.absent(),
  }) : idempotencyKey = Value(idempotencyKey),
       authorId = Value(authorId),
       tacticId = Value(tacticId),
       change = Value(change),
       fromStatus = Value(fromStatus),
       basedOn = Value(basedOn);
  static Insertable<OutboxData> custom({
    Expression<int>? id,
    Expression<String>? idempotencyKey,
    Expression<String>? authorId,
    Expression<String>? tacticId,
    Expression<String>? change,
    Expression<String>? fromStatus,
    Expression<DateTime>? basedOn,
    Expression<String>? problem,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (idempotencyKey != null) 'idempotency_key': idempotencyKey,
      if (authorId != null) 'author_id': authorId,
      if (tacticId != null) 'tactic_id': tacticId,
      if (change != null) 'change': change,
      if (fromStatus != null) 'from_status': fromStatus,
      if (basedOn != null) 'based_on': basedOn,
      if (problem != null) 'problem': problem,
    });
  }

  OutboxCompanion copyWith({
    Value<int>? id,
    Value<String>? idempotencyKey,
    Value<String>? authorId,
    Value<String>? tacticId,
    Value<String>? change,
    Value<String>? fromStatus,
    Value<DateTime>? basedOn,
    Value<String?>? problem,
  }) {
    return OutboxCompanion(
      id: id ?? this.id,
      idempotencyKey: idempotencyKey ?? this.idempotencyKey,
      authorId: authorId ?? this.authorId,
      tacticId: tacticId ?? this.tacticId,
      change: change ?? this.change,
      fromStatus: fromStatus ?? this.fromStatus,
      basedOn: basedOn ?? this.basedOn,
      problem: problem ?? this.problem,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (idempotencyKey.present) {
      map['idempotency_key'] = Variable<String>(idempotencyKey.value);
    }
    if (authorId.present) {
      map['author_id'] = Variable<String>(authorId.value);
    }
    if (tacticId.present) {
      map['tactic_id'] = Variable<String>(tacticId.value);
    }
    if (change.present) {
      map['change'] = Variable<String>(change.value);
    }
    if (fromStatus.present) {
      map['from_status'] = Variable<String>(fromStatus.value);
    }
    if (basedOn.present) {
      map['based_on'] = Variable<DateTime>(basedOn.value);
    }
    if (problem.present) {
      map['problem'] = Variable<String>(problem.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutboxCompanion(')
          ..write('id: $id, ')
          ..write('idempotencyKey: $idempotencyKey, ')
          ..write('authorId: $authorId, ')
          ..write('tacticId: $tacticId, ')
          ..write('change: $change, ')
          ..write('fromStatus: $fromStatus, ')
          ..write('basedOn: $basedOn, ')
          ..write('problem: $problem')
          ..write(')'))
        .toString();
  }
}

class $StoredCatalogTable extends StoredCatalog
    with TableInfo<$StoredCatalogTable, StoredCatalogData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StoredCatalogTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _setIdMeta = const VerificationMeta('setId');
  @override
  late final GeneratedColumn<String> setId = GeneratedColumn<String>(
    'set_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contractMeta = const VerificationMeta(
    'contract',
  );
  @override
  late final GeneratedColumn<String> contract = GeneratedColumn<String>(
    'contract',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [setId, contract];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stored_catalog';
  @override
  VerificationContext validateIntegrity(
    Insertable<StoredCatalogData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('set_id')) {
      context.handle(
        _setIdMeta,
        setId.isAcceptableOrUnknown(data['set_id']!, _setIdMeta),
      );
    } else if (isInserting) {
      context.missing(_setIdMeta);
    }
    if (data.containsKey('contract')) {
      context.handle(
        _contractMeta,
        contract.isAcceptableOrUnknown(data['contract']!, _contractMeta),
      );
    } else if (isInserting) {
      context.missing(_contractMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {setId};
  @override
  StoredCatalogData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StoredCatalogData(
      setId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}set_id'],
      )!,
      contract: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}contract'],
      )!,
    );
  }

  @override
  $StoredCatalogTable createAlias(String alias) {
    return $StoredCatalogTable(attachedDatabase, alias);
  }
}

class StoredCatalogData extends DataClass
    implements Insertable<StoredCatalogData> {
  final String setId;
  final String contract;
  const StoredCatalogData({required this.setId, required this.contract});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['set_id'] = Variable<String>(setId);
    map['contract'] = Variable<String>(contract);
    return map;
  }

  StoredCatalogCompanion toCompanion(bool nullToAbsent) {
    return StoredCatalogCompanion(
      setId: Value(setId),
      contract: Value(contract),
    );
  }

  factory StoredCatalogData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StoredCatalogData(
      setId: serializer.fromJson<String>(json['setId']),
      contract: serializer.fromJson<String>(json['contract']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'setId': serializer.toJson<String>(setId),
      'contract': serializer.toJson<String>(contract),
    };
  }

  StoredCatalogData copyWith({String? setId, String? contract}) =>
      StoredCatalogData(
        setId: setId ?? this.setId,
        contract: contract ?? this.contract,
      );
  StoredCatalogData copyWithCompanion(StoredCatalogCompanion data) {
    return StoredCatalogData(
      setId: data.setId.present ? data.setId.value : this.setId,
      contract: data.contract.present ? data.contract.value : this.contract,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StoredCatalogData(')
          ..write('setId: $setId, ')
          ..write('contract: $contract')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(setId, contract);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StoredCatalogData &&
          other.setId == this.setId &&
          other.contract == this.contract);
}

class StoredCatalogCompanion extends UpdateCompanion<StoredCatalogData> {
  final Value<String> setId;
  final Value<String> contract;
  final Value<int> rowid;
  const StoredCatalogCompanion({
    this.setId = const Value.absent(),
    this.contract = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StoredCatalogCompanion.insert({
    required String setId,
    required String contract,
    this.rowid = const Value.absent(),
  }) : setId = Value(setId),
       contract = Value(contract);
  static Insertable<StoredCatalogData> custom({
    Expression<String>? setId,
    Expression<String>? contract,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (setId != null) 'set_id': setId,
      if (contract != null) 'contract': contract,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StoredCatalogCompanion copyWith({
    Value<String>? setId,
    Value<String>? contract,
    Value<int>? rowid,
  }) {
    return StoredCatalogCompanion(
      setId: setId ?? this.setId,
      contract: contract ?? this.contract,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (setId.present) {
      map['set_id'] = Variable<String>(setId.value);
    }
    if (contract.present) {
      map['contract'] = Variable<String>(contract.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StoredCatalogCompanion(')
          ..write('setId: $setId, ')
          ..write('contract: $contract, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$LocalDatabase extends GeneratedDatabase {
  _$LocalDatabase(QueryExecutor e) : super(e);
  $LocalDatabaseManager get managers => $LocalDatabaseManager(this);
  late final $StoredTacticsTable storedTactics = $StoredTacticsTable(this);
  late final $StoredTierListsTable storedTierLists = $StoredTierListsTable(
    this,
  );
  late final $SignedInUsersTable signedInUsers = $SignedInUsersTable(this);
  late final $OutboxTable outbox = $OutboxTable(this);
  late final $StoredCatalogTable storedCatalog = $StoredCatalogTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    storedTactics,
    storedTierLists,
    signedInUsers,
    outbox,
    storedCatalog,
  ];
  @override
  DriftDatabaseOptions get options =>
      const DriftDatabaseOptions(storeDateTimeAsText: true);
}

typedef $$StoredTacticsTableCreateCompanionBuilder =
    StoredTacticsCompanion Function({
      required String id,
      required String contract,
      Value<int> rowid,
    });
typedef $$StoredTacticsTableUpdateCompanionBuilder =
    StoredTacticsCompanion Function({
      Value<String> id,
      Value<String> contract,
      Value<int> rowid,
    });

class $$StoredTacticsTableFilterComposer
    extends Composer<_$LocalDatabase, $StoredTacticsTable> {
  $$StoredTacticsTableFilterComposer({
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

  ColumnFilters<String> get contract => $composableBuilder(
    column: $table.contract,
    builder: (column) => ColumnFilters(column),
  );
}

class $$StoredTacticsTableOrderingComposer
    extends Composer<_$LocalDatabase, $StoredTacticsTable> {
  $$StoredTacticsTableOrderingComposer({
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

  ColumnOrderings<String> get contract => $composableBuilder(
    column: $table.contract,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StoredTacticsTableAnnotationComposer
    extends Composer<_$LocalDatabase, $StoredTacticsTable> {
  $$StoredTacticsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get contract =>
      $composableBuilder(column: $table.contract, builder: (column) => column);
}

class $$StoredTacticsTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $StoredTacticsTable,
          StoredTactic,
          $$StoredTacticsTableFilterComposer,
          $$StoredTacticsTableOrderingComposer,
          $$StoredTacticsTableAnnotationComposer,
          $$StoredTacticsTableCreateCompanionBuilder,
          $$StoredTacticsTableUpdateCompanionBuilder,
          (
            StoredTactic,
            BaseReferences<_$LocalDatabase, $StoredTacticsTable, StoredTactic>,
          ),
          StoredTactic,
          PrefetchHooks Function()
        > {
  $$StoredTacticsTableTableManager(
    _$LocalDatabase db,
    $StoredTacticsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StoredTacticsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StoredTacticsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StoredTacticsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> contract = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StoredTacticsCompanion(
                id: id,
                contract: contract,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String contract,
                Value<int> rowid = const Value.absent(),
              }) => StoredTacticsCompanion.insert(
                id: id,
                contract: contract,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StoredTacticsTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $StoredTacticsTable,
      StoredTactic,
      $$StoredTacticsTableFilterComposer,
      $$StoredTacticsTableOrderingComposer,
      $$StoredTacticsTableAnnotationComposer,
      $$StoredTacticsTableCreateCompanionBuilder,
      $$StoredTacticsTableUpdateCompanionBuilder,
      (
        StoredTactic,
        BaseReferences<_$LocalDatabase, $StoredTacticsTable, StoredTactic>,
      ),
      StoredTactic,
      PrefetchHooks Function()
    >;
typedef $$StoredTierListsTableCreateCompanionBuilder =
    StoredTierListsCompanion Function({
      required String patch,
      required String contract,
      Value<String> patches,
      required DateTime refreshedAt,
      Value<int> rowid,
    });
typedef $$StoredTierListsTableUpdateCompanionBuilder =
    StoredTierListsCompanion Function({
      Value<String> patch,
      Value<String> contract,
      Value<String> patches,
      Value<DateTime> refreshedAt,
      Value<int> rowid,
    });

class $$StoredTierListsTableFilterComposer
    extends Composer<_$LocalDatabase, $StoredTierListsTable> {
  $$StoredTierListsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get patch => $composableBuilder(
    column: $table.patch,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contract => $composableBuilder(
    column: $table.contract,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get patches => $composableBuilder(
    column: $table.patches,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get refreshedAt => $composableBuilder(
    column: $table.refreshedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$StoredTierListsTableOrderingComposer
    extends Composer<_$LocalDatabase, $StoredTierListsTable> {
  $$StoredTierListsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get patch => $composableBuilder(
    column: $table.patch,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contract => $composableBuilder(
    column: $table.contract,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get patches => $composableBuilder(
    column: $table.patches,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get refreshedAt => $composableBuilder(
    column: $table.refreshedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StoredTierListsTableAnnotationComposer
    extends Composer<_$LocalDatabase, $StoredTierListsTable> {
  $$StoredTierListsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get patch =>
      $composableBuilder(column: $table.patch, builder: (column) => column);

  GeneratedColumn<String> get contract =>
      $composableBuilder(column: $table.contract, builder: (column) => column);

  GeneratedColumn<String> get patches =>
      $composableBuilder(column: $table.patches, builder: (column) => column);

  GeneratedColumn<DateTime> get refreshedAt => $composableBuilder(
    column: $table.refreshedAt,
    builder: (column) => column,
  );
}

class $$StoredTierListsTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $StoredTierListsTable,
          StoredTierList,
          $$StoredTierListsTableFilterComposer,
          $$StoredTierListsTableOrderingComposer,
          $$StoredTierListsTableAnnotationComposer,
          $$StoredTierListsTableCreateCompanionBuilder,
          $$StoredTierListsTableUpdateCompanionBuilder,
          (
            StoredTierList,
            BaseReferences<
              _$LocalDatabase,
              $StoredTierListsTable,
              StoredTierList
            >,
          ),
          StoredTierList,
          PrefetchHooks Function()
        > {
  $$StoredTierListsTableTableManager(
    _$LocalDatabase db,
    $StoredTierListsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StoredTierListsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StoredTierListsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StoredTierListsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> patch = const Value.absent(),
                Value<String> contract = const Value.absent(),
                Value<String> patches = const Value.absent(),
                Value<DateTime> refreshedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StoredTierListsCompanion(
                patch: patch,
                contract: contract,
                patches: patches,
                refreshedAt: refreshedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String patch,
                required String contract,
                Value<String> patches = const Value.absent(),
                required DateTime refreshedAt,
                Value<int> rowid = const Value.absent(),
              }) => StoredTierListsCompanion.insert(
                patch: patch,
                contract: contract,
                patches: patches,
                refreshedAt: refreshedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StoredTierListsTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $StoredTierListsTable,
      StoredTierList,
      $$StoredTierListsTableFilterComposer,
      $$StoredTierListsTableOrderingComposer,
      $$StoredTierListsTableAnnotationComposer,
      $$StoredTierListsTableCreateCompanionBuilder,
      $$StoredTierListsTableUpdateCompanionBuilder,
      (
        StoredTierList,
        BaseReferences<_$LocalDatabase, $StoredTierListsTable, StoredTierList>,
      ),
      StoredTierList,
      PrefetchHooks Function()
    >;
typedef $$SignedInUsersTableCreateCompanionBuilder =
    SignedInUsersCompanion Function({
      required String id,
      required String contract,
      Value<int> rowid,
    });
typedef $$SignedInUsersTableUpdateCompanionBuilder =
    SignedInUsersCompanion Function({
      Value<String> id,
      Value<String> contract,
      Value<int> rowid,
    });

class $$SignedInUsersTableFilterComposer
    extends Composer<_$LocalDatabase, $SignedInUsersTable> {
  $$SignedInUsersTableFilterComposer({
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

  ColumnFilters<String> get contract => $composableBuilder(
    column: $table.contract,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SignedInUsersTableOrderingComposer
    extends Composer<_$LocalDatabase, $SignedInUsersTable> {
  $$SignedInUsersTableOrderingComposer({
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

  ColumnOrderings<String> get contract => $composableBuilder(
    column: $table.contract,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SignedInUsersTableAnnotationComposer
    extends Composer<_$LocalDatabase, $SignedInUsersTable> {
  $$SignedInUsersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get contract =>
      $composableBuilder(column: $table.contract, builder: (column) => column);
}

class $$SignedInUsersTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $SignedInUsersTable,
          SignedInUser,
          $$SignedInUsersTableFilterComposer,
          $$SignedInUsersTableOrderingComposer,
          $$SignedInUsersTableAnnotationComposer,
          $$SignedInUsersTableCreateCompanionBuilder,
          $$SignedInUsersTableUpdateCompanionBuilder,
          (
            SignedInUser,
            BaseReferences<_$LocalDatabase, $SignedInUsersTable, SignedInUser>,
          ),
          SignedInUser,
          PrefetchHooks Function()
        > {
  $$SignedInUsersTableTableManager(
    _$LocalDatabase db,
    $SignedInUsersTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SignedInUsersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SignedInUsersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SignedInUsersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> contract = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SignedInUsersCompanion(
                id: id,
                contract: contract,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String contract,
                Value<int> rowid = const Value.absent(),
              }) => SignedInUsersCompanion.insert(
                id: id,
                contract: contract,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SignedInUsersTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $SignedInUsersTable,
      SignedInUser,
      $$SignedInUsersTableFilterComposer,
      $$SignedInUsersTableOrderingComposer,
      $$SignedInUsersTableAnnotationComposer,
      $$SignedInUsersTableCreateCompanionBuilder,
      $$SignedInUsersTableUpdateCompanionBuilder,
      (
        SignedInUser,
        BaseReferences<_$LocalDatabase, $SignedInUsersTable, SignedInUser>,
      ),
      SignedInUser,
      PrefetchHooks Function()
    >;
typedef $$OutboxTableCreateCompanionBuilder =
    OutboxCompanion Function({
      Value<int> id,
      required String idempotencyKey,
      required String authorId,
      required String tacticId,
      required String change,
      required String fromStatus,
      required DateTime basedOn,
      Value<String?> problem,
    });
typedef $$OutboxTableUpdateCompanionBuilder =
    OutboxCompanion Function({
      Value<int> id,
      Value<String> idempotencyKey,
      Value<String> authorId,
      Value<String> tacticId,
      Value<String> change,
      Value<String> fromStatus,
      Value<DateTime> basedOn,
      Value<String?> problem,
    });

class $$OutboxTableFilterComposer
    extends Composer<_$LocalDatabase, $OutboxTable> {
  $$OutboxTableFilterComposer({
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

  ColumnFilters<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get authorId => $composableBuilder(
    column: $table.authorId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tacticId => $composableBuilder(
    column: $table.tacticId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get change => $composableBuilder(
    column: $table.change,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fromStatus => $composableBuilder(
    column: $table.fromStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get basedOn => $composableBuilder(
    column: $table.basedOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get problem => $composableBuilder(
    column: $table.problem,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OutboxTableOrderingComposer
    extends Composer<_$LocalDatabase, $OutboxTable> {
  $$OutboxTableOrderingComposer({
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

  ColumnOrderings<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get authorId => $composableBuilder(
    column: $table.authorId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tacticId => $composableBuilder(
    column: $table.tacticId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get change => $composableBuilder(
    column: $table.change,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fromStatus => $composableBuilder(
    column: $table.fromStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get basedOn => $composableBuilder(
    column: $table.basedOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get problem => $composableBuilder(
    column: $table.problem,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OutboxTableAnnotationComposer
    extends Composer<_$LocalDatabase, $OutboxTable> {
  $$OutboxTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get authorId =>
      $composableBuilder(column: $table.authorId, builder: (column) => column);

  GeneratedColumn<String> get tacticId =>
      $composableBuilder(column: $table.tacticId, builder: (column) => column);

  GeneratedColumn<String> get change =>
      $composableBuilder(column: $table.change, builder: (column) => column);

  GeneratedColumn<String> get fromStatus => $composableBuilder(
    column: $table.fromStatus,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get basedOn =>
      $composableBuilder(column: $table.basedOn, builder: (column) => column);

  GeneratedColumn<String> get problem =>
      $composableBuilder(column: $table.problem, builder: (column) => column);
}

class $$OutboxTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $OutboxTable,
          OutboxData,
          $$OutboxTableFilterComposer,
          $$OutboxTableOrderingComposer,
          $$OutboxTableAnnotationComposer,
          $$OutboxTableCreateCompanionBuilder,
          $$OutboxTableUpdateCompanionBuilder,
          (
            OutboxData,
            BaseReferences<_$LocalDatabase, $OutboxTable, OutboxData>,
          ),
          OutboxData,
          PrefetchHooks Function()
        > {
  $$OutboxTableTableManager(_$LocalDatabase db, $OutboxTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OutboxTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OutboxTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OutboxTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> idempotencyKey = const Value.absent(),
                Value<String> authorId = const Value.absent(),
                Value<String> tacticId = const Value.absent(),
                Value<String> change = const Value.absent(),
                Value<String> fromStatus = const Value.absent(),
                Value<DateTime> basedOn = const Value.absent(),
                Value<String?> problem = const Value.absent(),
              }) => OutboxCompanion(
                id: id,
                idempotencyKey: idempotencyKey,
                authorId: authorId,
                tacticId: tacticId,
                change: change,
                fromStatus: fromStatus,
                basedOn: basedOn,
                problem: problem,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String idempotencyKey,
                required String authorId,
                required String tacticId,
                required String change,
                required String fromStatus,
                required DateTime basedOn,
                Value<String?> problem = const Value.absent(),
              }) => OutboxCompanion.insert(
                id: id,
                idempotencyKey: idempotencyKey,
                authorId: authorId,
                tacticId: tacticId,
                change: change,
                fromStatus: fromStatus,
                basedOn: basedOn,
                problem: problem,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OutboxTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $OutboxTable,
      OutboxData,
      $$OutboxTableFilterComposer,
      $$OutboxTableOrderingComposer,
      $$OutboxTableAnnotationComposer,
      $$OutboxTableCreateCompanionBuilder,
      $$OutboxTableUpdateCompanionBuilder,
      (OutboxData, BaseReferences<_$LocalDatabase, $OutboxTable, OutboxData>),
      OutboxData,
      PrefetchHooks Function()
    >;
typedef $$StoredCatalogTableCreateCompanionBuilder =
    StoredCatalogCompanion Function({
      required String setId,
      required String contract,
      Value<int> rowid,
    });
typedef $$StoredCatalogTableUpdateCompanionBuilder =
    StoredCatalogCompanion Function({
      Value<String> setId,
      Value<String> contract,
      Value<int> rowid,
    });

class $$StoredCatalogTableFilterComposer
    extends Composer<_$LocalDatabase, $StoredCatalogTable> {
  $$StoredCatalogTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get setId => $composableBuilder(
    column: $table.setId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contract => $composableBuilder(
    column: $table.contract,
    builder: (column) => ColumnFilters(column),
  );
}

class $$StoredCatalogTableOrderingComposer
    extends Composer<_$LocalDatabase, $StoredCatalogTable> {
  $$StoredCatalogTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get setId => $composableBuilder(
    column: $table.setId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contract => $composableBuilder(
    column: $table.contract,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StoredCatalogTableAnnotationComposer
    extends Composer<_$LocalDatabase, $StoredCatalogTable> {
  $$StoredCatalogTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get setId =>
      $composableBuilder(column: $table.setId, builder: (column) => column);

  GeneratedColumn<String> get contract =>
      $composableBuilder(column: $table.contract, builder: (column) => column);
}

class $$StoredCatalogTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $StoredCatalogTable,
          StoredCatalogData,
          $$StoredCatalogTableFilterComposer,
          $$StoredCatalogTableOrderingComposer,
          $$StoredCatalogTableAnnotationComposer,
          $$StoredCatalogTableCreateCompanionBuilder,
          $$StoredCatalogTableUpdateCompanionBuilder,
          (
            StoredCatalogData,
            BaseReferences<
              _$LocalDatabase,
              $StoredCatalogTable,
              StoredCatalogData
            >,
          ),
          StoredCatalogData,
          PrefetchHooks Function()
        > {
  $$StoredCatalogTableTableManager(
    _$LocalDatabase db,
    $StoredCatalogTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StoredCatalogTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StoredCatalogTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StoredCatalogTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> setId = const Value.absent(),
                Value<String> contract = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StoredCatalogCompanion(
                setId: setId,
                contract: contract,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String setId,
                required String contract,
                Value<int> rowid = const Value.absent(),
              }) => StoredCatalogCompanion.insert(
                setId: setId,
                contract: contract,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StoredCatalogTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $StoredCatalogTable,
      StoredCatalogData,
      $$StoredCatalogTableFilterComposer,
      $$StoredCatalogTableOrderingComposer,
      $$StoredCatalogTableAnnotationComposer,
      $$StoredCatalogTableCreateCompanionBuilder,
      $$StoredCatalogTableUpdateCompanionBuilder,
      (
        StoredCatalogData,
        BaseReferences<_$LocalDatabase, $StoredCatalogTable, StoredCatalogData>,
      ),
      StoredCatalogData,
      PrefetchHooks Function()
    >;

class $LocalDatabaseManager {
  final _$LocalDatabase _db;
  $LocalDatabaseManager(this._db);
  $$StoredTacticsTableTableManager get storedTactics =>
      $$StoredTacticsTableTableManager(_db, _db.storedTactics);
  $$StoredTierListsTableTableManager get storedTierLists =>
      $$StoredTierListsTableTableManager(_db, _db.storedTierLists);
  $$SignedInUsersTableTableManager get signedInUsers =>
      $$SignedInUsersTableTableManager(_db, _db.signedInUsers);
  $$OutboxTableTableManager get outbox =>
      $$OutboxTableTableManager(_db, _db.outbox);
  $$StoredCatalogTableTableManager get storedCatalog =>
      $$StoredCatalogTableTableManager(_db, _db.storedCatalog);
}
