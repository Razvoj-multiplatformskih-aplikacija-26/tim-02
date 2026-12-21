import 'dart:convert';

import 'package:api_contract/api_contract.dart';
import 'package:api_mapping/api_mapping.dart';
import 'package:domain/domain.dart';
import 'package:use_cases/use_cases.dart';

import 'local/local_database.dart';

final class LocalFirstCatalog implements CatalogRepository {
  LocalFirstCatalog({required this.remote, required this.database});

  final CatalogRepository remote;
  final LocalDatabase database;

  @override
  Future<Catalog> catalog({SetId? set}) async {
    final wanted = set ?? await _currentSet();
    final stored = database.storedCatalog;
    if (wanted != null) {
      if (await (database.select(stored)..where((c) => c.setId.equals(wanted.value))).getSingleOrNull()
          case final row?) {
        final kept = CatalogDto.fromJson(jsonDecode(row.contract) as Map<String, Object?>).toDomain();
        if (kept.champions.isNotEmpty) return kept;
      }
    }
    final catalog = await remote.catalog(set: set);
    await database
        .into(stored)
        .insertOnConflictUpdate(
          StoredCatalogCompanion.insert(setId: catalog.set.value, contract: jsonEncode(catalog.toDto().toJson())),
        );
    return catalog;
  }

  Future<SetId?> _currentSet() async => switch (await database.select(database.storedTierLists).getSingleOrNull()) {
    final list? => PatchId(list.patch).set,
    null => null,
  };
}
