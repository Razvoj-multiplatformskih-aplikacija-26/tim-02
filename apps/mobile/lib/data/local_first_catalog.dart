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
  Future<Catalog> catalog() async {
    if (await database.select(database.storedCatalog).getSingleOrNull() case final stored?) {
      return CatalogDto.fromJson(jsonDecode(stored.contract) as Map<String, Object?>).toDomain();
    }
    final catalog = await remote.catalog();
    await database
        .into(database.storedCatalog)
        .insertOnConflictUpdate(StoredCatalogCompanion.insert(contract: jsonEncode(catalog.toDto().toJson())));
    return catalog;
  }
}
