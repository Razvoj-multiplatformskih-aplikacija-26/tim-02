import 'dart:convert';

import 'package:api_contract/api_contract.dart';
import 'package:api_mapping/api_mapping.dart';
import 'package:domain/domain.dart';
import 'package:stream_transform/stream_transform.dart';
import 'package:use_cases/use_cases.dart';

import 'local/local_database.dart';

final class LocalFirstTactics implements TacticsFeed, TacticRepository {
  LocalFirstTactics({required this.remote, required this.database, required this.clock});

  final TacticRepository remote;
  final LocalDatabase database;
  final Clock clock;

  @override
  Stream<TacticsSnapshot?> watch() => database
      .select(database.storedTierLists)
      .watchSingleOrNull()
      .combineLatest(
        database.select(database.storedTactics).watch(),
        (tierList, tactics) => tierList == null
            ? null
            : TacticsSnapshot(
                tactics: [for (final row in tactics) _tactic(row.contract)],
                tierList: _tierList(tierList.contract),
                refreshedAt: tierList.refreshedAt,
              ),
      );

  @override
  Future<void> refresh() async {
    final user = await _signedInId();
    final tactics = await remote.all();
    final tierList = await remote.currentTierList();
    await database.transaction(() async {
      if (await _signedInId() != user) return;
      await database.delete(database.storedTactics).go();
      await database.batch(
        (batch) => batch.insertAll(database.storedTactics, [for (final tactic in tactics) _row(tactic)]),
      );
      await database.delete(database.storedTierLists).go();
      await database
          .into(database.storedTierLists)
          .insert(
            StoredTierListsCompanion.insert(
              patch: tierList.patch.value,
              contract: jsonEncode(tierList.toDto().toJson()),
              refreshedAt: clock.now(),
            ),
          );
    });
  }

  @override
  Future<List<Tactic>> all() async => [
    for (final row in await database.select(database.storedTactics).get()) _tactic(row.contract),
  ];

  @override
  Future<TierList> currentTierList() async =>
      switch (await database.select(database.storedTierLists).getSingleOrNull()) {
        final stored? => _tierList(stored.contract),
        null => await remote.currentTierList(),
      };

  @override
  Future<Tactic?> find(TacticId id) async {
    final stored = await (database.select(
      database.storedTactics,
    )..where((t) => t.id.equals(id.value))).getSingleOrNull();
    return stored == null ? remote.find(id) : _tactic(stored.contract);
  }

  @override
  Future<Result<Tactic>> create(Tactic draft) => _stored(remote.create(draft));

  @override
  Future<Result<Tactic>> save(Tactic tactic, {required TacticStatus from, required DateTime version}) =>
      _stored(remote.save(tactic, from: from, version: version));

  @override
  Future<Result<TacticId>> delete(TacticId id) async {
    final result = await remote.delete(id);
    if (result.isSuccess) await (database.delete(database.storedTactics)..where((t) => t.id.equals(id.value))).go();
    return result;
  }

  @override
  Future<Result<TierList>> place(Tactic tactic, Tier? tier, {required User by}) => remote.place(tactic, tier, by: by);

  Future<Result<Tactic>> _stored(Future<Result<Tactic>> request) async {
    final result = await request;
    if (result case Success(value: final tactic) when await _signedInId() != null) {
      await database.into(database.storedTactics).insertOnConflictUpdate(_row(tactic));
    }
    return result;
  }

  Future<String?> _signedInId() async => (await database.select(database.signedInUsers).getSingleOrNull())?.id;

  static StoredTacticsCompanion _row(Tactic tactic) =>
      StoredTacticsCompanion.insert(id: tactic.id.value, contract: jsonEncode(tactic.toDto().toJson()));

  static Tactic _tactic(String json) => TacticDto.fromJson(_object(json)).toDomain();

  static TierList _tierList(String json) => TierListDto.fromJson(_object(json)).toDomain();

  static Map<String, Object?> _object(String json) => jsonDecode(json) as Map<String, Object?>;
}
