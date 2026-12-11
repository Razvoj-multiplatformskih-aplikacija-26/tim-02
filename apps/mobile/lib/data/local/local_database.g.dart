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
  List<GeneratedColumn> get $columns => [patch, contract, refreshedAt];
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
  final DateTime refreshedAt;
  const StoredTierList({
    required this.patch,
    required this.contract,
    required this.refreshedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['patch'] = Variable<String>(patch);
    map['contract'] = Variable<String>(contract);
    map['refreshed_at'] = Variable<DateTime>(refreshedAt);
    return map;
  }

  StoredTierListsCompanion toCompanion(bool nullToAbsent) {
    return StoredTierListsCompanion(
      patch: Value(patch),
      contract: Value(contract),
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
      refreshedAt: serializer.fromJson<DateTime>(json['refreshedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'patch': serializer.toJson<String>(patch),
      'contract': serializer.toJson<String>(contract),
      'refreshedAt': serializer.toJson<DateTime>(refreshedAt),
    };
  }

  StoredTierList copyWith({
    String? patch,
    String? contract,
    DateTime? refreshedAt,
  }) => StoredTierList(
    patch: patch ?? this.patch,
    contract: contract ?? this.contract,
    refreshedAt: refreshedAt ?? this.refreshedAt,
  );
  StoredTierList copyWithCompanion(StoredTierListsCompanion data) {
    return StoredTierList(
      patch: data.patch.present ? data.patch.value : this.patch,
      contract: data.contract.present ? data.contract.value : this.contract,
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
          ..write('refreshedAt: $refreshedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(patch, contract, refreshedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StoredTierList &&
          other.patch == this.patch &&
          other.contract == this.contract &&
          other.refreshedAt == this.refreshedAt);
}

class StoredTierListsCompanion extends UpdateCompanion<StoredTierList> {
  final Value<String> patch;
  final Value<String> contract;
  final Value<DateTime> refreshedAt;
  final Value<int> rowid;
  const StoredTierListsCompanion({
    this.patch = const Value.absent(),
    this.contract = const Value.absent(),
    this.refreshedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StoredTierListsCompanion.insert({
    required String patch,
    required String contract,
    required DateTime refreshedAt,
    this.rowid = const Value.absent(),
  }) : patch = Value(patch),
       contract = Value(contract),
       refreshedAt = Value(refreshedAt);
  static Insertable<StoredTierList> custom({
    Expression<String>? patch,
    Expression<String>? contract,
    Expression<DateTime>? refreshedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (patch != null) 'patch': patch,
      if (contract != null) 'contract': contract,
      if (refreshedAt != null) 'refreshed_at': refreshedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StoredTierListsCompanion copyWith({
    Value<String>? patch,
    Value<String>? contract,
    Value<DateTime>? refreshedAt,
    Value<int>? rowid,
  }) {
    return StoredTierListsCompanion(
      patch: patch ?? this.patch,
      contract: contract ?? this.contract,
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

abstract class _$LocalDatabase extends GeneratedDatabase {
  _$LocalDatabase(QueryExecutor e) : super(e);
  $LocalDatabaseManager get managers => $LocalDatabaseManager(this);
  late final $StoredTacticsTable storedTactics = $StoredTacticsTable(this);
  late final $StoredTierListsTable storedTierLists = $StoredTierListsTable(
    this,
  );
  late final $SignedInUsersTable signedInUsers = $SignedInUsersTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    storedTactics,
    storedTierLists,
    signedInUsers,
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
      required DateTime refreshedAt,
      Value<int> rowid,
    });
typedef $$StoredTierListsTableUpdateCompanionBuilder =
    StoredTierListsCompanion Function({
      Value<String> patch,
      Value<String> contract,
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
                Value<DateTime> refreshedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StoredTierListsCompanion(
                patch: patch,
                contract: contract,
                refreshedAt: refreshedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String patch,
                required String contract,
                required DateTime refreshedAt,
                Value<int> rowid = const Value.absent(),
              }) => StoredTierListsCompanion.insert(
                patch: patch,
                contract: contract,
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

class $LocalDatabaseManager {
  final _$LocalDatabase _db;
  $LocalDatabaseManager(this._db);
  $$StoredTacticsTableTableManager get storedTactics =>
      $$StoredTacticsTableTableManager(_db, _db.storedTactics);
  $$StoredTierListsTableTableManager get storedTierLists =>
      $$StoredTierListsTableTableManager(_db, _db.storedTierLists);
  $$SignedInUsersTableTableManager get signedInUsers =>
      $$SignedInUsersTableTableManager(_db, _db.signedInUsers);
}
