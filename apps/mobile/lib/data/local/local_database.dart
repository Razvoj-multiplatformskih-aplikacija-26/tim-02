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

@DriftDatabase(tables: [StoredTactics, StoredTierLists, SignedInUsers])
class LocalDatabase extends _$LocalDatabase {
  LocalDatabase(super.executor);

  @override
  int get schemaVersion => 1;

  Future<void> clearCache() => transaction(() async {
    await delete(storedTactics).go();
    await delete(storedTierLists).go();
    await delete(signedInUsers).go();
  });
}
