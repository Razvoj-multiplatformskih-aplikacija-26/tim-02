import 'package:drift/drift.dart';

part 'local_database.g.dart';

class StoredTactics extends Table {
  TextColumn get id => text()();
  TextColumn get contract => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class StoredTierLists extends Table {
  TextColumn get patch => text()();
  TextColumn get contract => text()();
  TextColumn get patches => text().withDefault(const Constant('[]'))();
  DateTimeColumn get refreshedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {patch};
}

class SignedInUsers extends Table {
  TextColumn get id => text()();
  TextColumn get contract => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class StoredCatalog extends Table {
  TextColumn get setId => text()();
  TextColumn get contract => text()();

  @override
  Set<Column<Object>> get primaryKey => {setId};
}

class Outbox extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get idempotencyKey => text().unique()();
  TextColumn get authorId => text()();
  TextColumn get tacticId => text()();
  TextColumn get change => text()();
  TextColumn get fromStatus => text()();
  DateTimeColumn get basedOn => dateTime()();
  TextColumn get problem => text().nullable()();
}

@DriftDatabase(tables: [StoredTactics, StoredTierLists, SignedInUsers, Outbox, StoredCatalog])
class LocalDatabase extends _$LocalDatabase {
  LocalDatabase(super.executor);

  @override
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (migrator, from, to) async {
      if (from < 2) await migrator.createTable(outbox);
      if (from < 3) await migrator.createTable(storedCatalog);
      if (from == 3) {
        await migrator.alterTable(
          TableMigration(
            storedCatalog,
            columnTransformer: {storedCatalog.setId: const Constant('18')},
            newColumns: [storedCatalog.setId],
          ),
        );
      }
      if (from < 4) {
        await customStatement("UPDATE stored_tactics SET contract = json_set(contract, '\$.set', '18')");
        await customStatement("UPDATE stored_catalog SET contract = json_set(contract, '\$.set', '18')");
        await customStatement("UPDATE outbox SET change = json_set(change, '\$.set', '18')");
      }
      if (from < 5) await migrator.addColumn(storedTierLists, storedTierLists.patches);
    },
  );

  Future<void> clearCache() => transaction(() async {
    await delete(storedTactics).go();
    await delete(storedTierLists).go();
    await delete(signedInUsers).go();
  });
}
