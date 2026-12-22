import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:api_contract/api_contract.dart';
import 'package:api_mapping/api_mapping.dart';
import 'package:domain/domain.dart';
import 'package:drift/drift.dart';
import 'package:stream_transform/stream_transform.dart';
import 'package:use_cases/use_cases.dart';

import 'local/local_database.dart';

final class LocalFirstTactics implements TacticsFeed, TacticRepository {
  LocalFirstTactics({
    required this.remote,
    required this.sender,
    required this.catalog,
    required this.database,
    required this.clock,
    Random? random,
  }) : _random = random ?? Random.secure();

  final TacticRepository remote;
  final TacticChangeSender sender;
  final CatalogRepository catalog;
  final LocalDatabase database;
  final Clock clock;
  final Random _random;
  Future<void>? _sending;
  var _sendAgain = false;
  final _answers = <({String id, DateTime made, DateTime answered})>[];

  @override
  Stream<TacticsSnapshot?> watch() => database
      .select(database.storedTierLists)
      .watchSingleOrNull()
      .combineLatest(database.select(database.storedTactics).watch(), (tierList, tactics) => (tierList, tactics))
      .combineLatest(
        _queue().watch(),
        (stored, queue) => switch (stored) {
          (null, _) => null,
          (final tierList?, final tactics) => TacticsSnapshot(
            tactics: [for (final row in tactics) _tactic(row.contract)],
            tierList: _tierList(tierList.contract),
            patches: _patches(tierList.patches),
            refreshedAt: tierList.refreshedAt,
            pending: {
              for (final change in queue)
                if (change.problem == null) TacticId(change.tacticId),
            },
            rejections: [
              for (final change in queue)
                if (change.problem case final problem?)
                  RejectedChange(
                    key: change.idempotencyKey,
                    intended: _tactic(change.change),
                    reason: ProblemDto.fromJson(_object(problem)).toDomainError(),
                  ),
            ],
          ),
        },
      );

  Selectable<OutboxData> _queue() {
    final outbox = database.outbox;
    final users = database.signedInUsers;
    return (database.select(outbox).join([
      innerJoin(users, users.id.equalsExp(outbox.authorId)),
    ])..orderBy([OrderingTerm.asc(outbox.id)])).map((row) => row.readTable(outbox));
  }

  @override
  Future<void> refresh() async {
    final user = await _signedInId();
    final since = _answers.length;
    final tactics = await remote.all();
    final tierList = await remote.currentTierList();
    final patches = await remote.patches();
    await catalog.catalog(set: tierList.patch.set);
    await database.transaction(() async {
      if (await _signedInId() != user) return;
      final queued = [
        for (final change in await _queue().get())
          if (change.problem == null) change,
      ];
      final kept = {for (final change in queued) change.tacticId, for (final answer in _answers.skip(since)) answer.id};
      await (database.delete(database.storedTactics)..where((t) => t.id.isNotIn(kept))).go();
      await database.batch((batch) {
        batch
          ..insertAll(database.storedTactics, [
            for (final change in queued) StoredTacticsCompanion.insert(id: change.tacticId, contract: change.change),
          ], mode: InsertMode.insertOrReplace)
          ..insertAll(database.storedTactics, [
            for (final tactic in tactics) _row(tactic),
          ], mode: InsertMode.insertOrIgnore);
      });
      await database.delete(database.storedTierLists).go();
      await database
          .into(database.storedTierLists)
          .insert(
            StoredTierListsCompanion.insert(
              patch: tierList.patch.value,
              contract: jsonEncode(tierList.toDto().toJson()),
              patches: Value(jsonEncode([for (final patch in patches) patch.toDto().toJson()])),
              refreshedAt: clock.now(),
            ),
          );
    });
    await send();
  }

  @override
  Future<void> acknowledge(String changeKey) =>
      (database.delete(database.outbox)..where((o) => o.idempotencyKey.equals(changeKey) & o.problem.isNotNull())).go();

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
  Future<List<Patch>> patches() async =>
      _patches((await database.select(database.storedTierLists).getSingleOrNull())?.patches ?? '[]');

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
  Future<Result<Tactic>> save(Tactic tactic, {required TacticStatus from, required DateTime version}) async {
    if (tactic.status is! Archived && tactic.status is! Draft) {
      return _stored(remote.save(tactic, from: from, version: version));
    }
    await database.transaction(() async {
      final author = await _signedInId();
      if (author == null) {
        throw const RepositoryException('Nobody is signed in', failure: RepositoryFailure.sessionExpired);
      }
      await _store(tactic);
      await database
          .into(database.outbox)
          .insert(
            OutboxCompanion.insert(
              idempotencyKey: _newKey(),
              authorId: author,
              tacticId: tactic.id.value,
              change: jsonEncode(tactic.toDto().toJson()),
              fromStatus: jsonEncode(from.toDto().toJson()),
              basedOn:
                  _answers.where((a) => a.id == tactic.id.value && a.made == version).lastOrNull?.answered ?? version,
            ),
          );
    });
    unawaited(send());
    return Success(tactic);
  }

  @override
  Future<Result<TacticId>> delete(TacticId id) async {
    final result = await remote.delete(id);
    if (result.isSuccess) {
      await database.transaction(() async {
        await (database.delete(database.storedTactics)..where((t) => t.id.equals(id.value))).go();
        await (database.delete(database.outbox)..where((o) => o.tacticId.equals(id.value))).go();
      });
    }
    return result;
  }

  @override
  Future<Result<TierList>> place(Tactic tactic, Tier? tier, {required User by}) => remote.place(tactic, tier, by: by);

  @override
  Future<Result<TierList>> release(Patch patch, {required User by}) => remote.release(patch, by: by);

  Future<void> send() {
    _sendAgain = _sending != null;
    return _sending ??= _sendAll().whenComplete(() => _sending = null);
  }

  Future<void> _sendAll() async {
    do {
      _sendAgain = false;
      while (await _sendNext()) {}
    } while (_sendAgain);
  }

  Future<bool> _sendNext() async {
    final author = await _signedInId();
    if (author == null) return false;
    final next =
        await (database.select(database.outbox)
              ..where((o) => o.authorId.equals(author) & o.problem.isNull())
              ..orderBy([(o) => OrderingTerm.asc(o.id)])
              ..limit(1))
            .getSingleOrNull();
    if (next == null) return false;
    final Result<Tactic> answer;
    try {
      answer = await sender.send(
        _tactic(next.change),
        from: TacticStatusDto.fromJson(_object(next.fromStatus)).toDomain(),
        version: next.basedOn,
        idempotencyKey: next.idempotencyKey,
      );
    } on RepositoryException catch (error) {
      if (error.failure != RepositoryFailure.refused) return false;
      await _reject(next, ProblemDto(status: 400, code: 'refused', title: error.message));
      return true;
    }
    switch (answer) {
      case Success(value: final tactic):
        _answers.add((id: tactic.id.value, made: _tactic(next.change).updatedAt, answered: tactic.updatedAt));
        await database.transaction(() async {
          await (database.delete(database.outbox)..where((o) => o.id.equals(next.id))).go();
          await (database.update(
            database.outbox,
          )..where((o) => o.tacticId.equals(tactic.id.value))).write(OutboxCompanion(basedOn: Value(tactic.updatedAt)));
          if (!(await _waiting()).contains(tactic.id.value)) await _store(tactic);
        });
      case Failure(:final error):
        await _reject(next, error.toProblem());
    }
    return true;
  }

  Future<void> _reject(OutboxData change, ProblemDto problem) async {
    await (database.update(
      database.outbox,
    )..where((o) => o.id.equals(change.id))).write(OutboxCompanion(problem: Value(jsonEncode(problem.toJson()))));
    try {
      if (await remote.find(TacticId(change.tacticId)) case final current?) await _store(current);
    } on RepositoryException {
      return;
    }
  }

  Future<Set<String>> _waiting() async => {
    for (final change in await _queue().get())
      if (change.problem == null) change.tacticId,
  };

  Future<Result<Tactic>> _stored(Future<Result<Tactic>> request) async {
    final result = await request;
    if (result case Success(value: final tactic)) await _store(tactic);
    return result;
  }

  Future<void> _store(Tactic tactic) async {
    if (await _signedInId() == null) return;
    await database.into(database.storedTactics).insertOnConflictUpdate(_row(tactic));
  }

  Future<String?> _signedInId() async => (await database.select(database.signedInUsers).getSingleOrNull())?.id;

  String _newKey() {
    final bytes = [for (var i = 0; i < 16; i++) _random.nextInt(256)];
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    final hex = [for (final byte in bytes) byte.toRadixString(16).padLeft(2, '0')].join();
    return [
      hex.substring(0, 8),
      hex.substring(8, 12),
      hex.substring(12, 16),
      hex.substring(16, 20),
      hex.substring(20),
    ].join('-');
  }

  static StoredTacticsCompanion _row(Tactic tactic) =>
      StoredTacticsCompanion.insert(id: tactic.id.value, contract: jsonEncode(tactic.toDto().toJson()));

  static Tactic _tactic(String json) => TacticDto.fromJson(_object(json)).toDomain();

  static TierList _tierList(String json) => TierListDto.fromJson(_object(json)).toDomain();

  static List<Patch> _patches(String json) => [
    for (final patch in jsonDecode(json) as List<Object?>) PatchDto.fromJson(patch! as Map<String, Object?>).toDomain(),
  ];

  static Map<String, Object?> _object(String json) => jsonDecode(json) as Map<String, Object?>;
}
