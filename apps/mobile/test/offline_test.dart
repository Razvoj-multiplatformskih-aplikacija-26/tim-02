import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:api_contract/api_contract.dart';
import 'package:api_mapping/api_mapping.dart';
import 'package:demo_data/demo_data.dart';
import 'package:domain/domain.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/data/fake_tactics.dart';
import 'package:mobile/data/local/local_database.dart';
import 'package:mobile/data/local_first_catalog.dart';
import 'package:mobile/data/local_first_sessions.dart';
import 'package:mobile/data/local_first_tactics.dart';
import 'package:mobile/dependencies.dart';
import 'package:use_cases/use_cases.dart';

final class FakeServerSessions implements SessionRepository {
  bool reachable = true;
  User? user = AppDependencies.marko;
  final _expirations = StreamController<void>.broadcast();

  void expire() => _expirations.add(null);

  @override
  Future<User?> logIn({required String username, required String password}) async => user;

  @override
  Future<User?> current() async {
    if (!reachable) throw const RepositoryException('offline', failure: RepositoryFailure.unreachable);
    return user;
  }

  @override
  Future<void> logOut() async {
    if (!reachable) throw const RepositoryException('offline', failure: RepositoryFailure.unreachable);
  }

  @override
  Stream<void> get expirations => _expirations.stream;
}

final class FakeServerChanges implements TacticChangeSender {
  FakeServerChanges(this.server, {required this.answeredAt});

  final FakeTactics server;
  final DateTime answeredAt;
  RepositoryFailure? down;
  final attempts = <String>[];

  @override
  Future<Result<Tactic>> send(
    Tactic tactic, {
    required TacticStatus from,
    required DateTime version,
    required String idempotencyKey,
  }) async {
    attempts.add(idempotencyKey);
    if (down case final failure?) throw RepositoryException('down', failure: failure);
    final current = await server.find(tactic.id);
    if (current == null) return const Failure(NotFound());
    if (sameIntent(current, tactic)) return Success(current);
    return server.save(
      tactic.copyWith(updatedAt: answeredAt),
      from: from,
      version: version,
    );
  }
}

final class UnreachableCatalog implements CatalogRepository {
  @override
  Future<Catalog> catalog({SetId? set}) async =>
      throw const RepositoryException('down', failure: RepositoryFailure.unreachable);
}

const version1 = [
  'CREATE TABLE "stored_tactics" ("id" TEXT NOT NULL, "contract" TEXT NOT NULL, PRIMARY KEY ("id"))',
  'CREATE TABLE "stored_tier_lists" ("patch" TEXT NOT NULL, "contract" TEXT NOT NULL, "refreshed_at" TEXT NOT NULL, '
      'PRIMARY KEY ("patch"))',
  'CREATE TABLE "signed_in_users" ("id" TEXT NOT NULL, "contract" TEXT NOT NULL, PRIMARY KEY ("id"))',
];

const version3 = [
  'CREATE TABLE "outbox" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "idempotency_key" TEXT NOT NULL UNIQUE, '
      '"author_id" TEXT NOT NULL, "tactic_id" TEXT NOT NULL, "change" TEXT NOT NULL, "from_status" TEXT NOT NULL, '
      '"based_on" TEXT NOT NULL, "problem" TEXT NULL)',
  'CREATE TABLE "stored_catalog" ("id" INTEGER NOT NULL DEFAULT 1, "contract" TEXT NOT NULL, PRIMARY KEY ("id"))',
];

void main() {
  final now = DateTime.utc(2026, 12, 14, 13, 32);
  final clock = FixedClock(now);

  late LocalDatabase database;
  late FakeServerSessions server;
  late LocalFirstSessions sessions;
  late FakeTactics remote;
  late FakeServerChanges changes;
  late LocalFirstTactics tactics;

  LocalFirstTactics tacticsOver(FakeTactics remote) => LocalFirstTactics(
    remote: remote,
    sender: changes,
    catalog: LocalFirstCatalog(remote: remote, database: database),
    database: database,
    clock: clock,
  );

  setUp(() async {
    database = LocalDatabase(NativeDatabase.memory());
    server = FakeServerSessions();
    sessions = LocalFirstSessions(remote: server, database: database);
    remote = FakeTactics(clock: clock, latency: Duration.zero);
    changes = FakeServerChanges(remote, answeredAt: now.add(const Duration(minutes: 1)));
    tactics = tacticsOver(remote);
    await sessions.logIn(username: 'marko', password: 'tft-demo');
  });
  tearDown(() => database.close());

  Future<bool> nothingLeftOnThePhone() async =>
      (await database.select(database.storedTactics).get()).isEmpty &&
      (await database.select(database.storedTierLists).get()).isEmpty &&
      (await database.select(database.signedInUsers).get()).isEmpty;

  test('a refresh stores the tactics and the tier list, and the stream follows', () async {
    final stored = expectLater(
      tactics.watch(),
      emitsInOrder([
        isNull,
        emitsThrough(
          isA<TacticsSnapshot>()
              .having((s) => s.tactics, 'tactics', hasLength(47))
              .having((s) => s.tierList.patch, 'patch', const PatchId('19.2b'))
              .having((s) => s.refreshedAt, 'refreshedAt', now),
        ),
      ]),
    );

    await tactics.refresh();
    await stored;
  });

  test('the last tactics stay on the phone when the server cannot be reached', () async {
    await tactics.refresh();

    remote.failingRequests = 1;
    await expectLater(tactics.refresh(), throwsA(isA<RepositoryException>()));

    final stored = await tactics.watch().first;
    expect(stored?.tactics, hasLength(47));
    expect(stored?.refreshedAt, now);
  });

  test('a user who was signed in starts the phone without a network', () async {
    server.reachable = false;

    expect(await sessions.current(), AppDependencies.marko);
  });

  test('logging out leaves nothing on the phone, even without a network', () async {
    await tactics.refresh();

    server.reachable = false;
    await expectLater(sessions.logOut(), throwsA(isA<RepositoryException>()));

    expect(await nothingLeftOnThePhone(), isTrue);
    expect(await tactics.watch().first, isNull);
  });

  test('an expired login leaves nothing on the phone', () async {
    await tactics.refresh();

    final reported = sessions.expirations.first;
    server.expire();
    await reported;

    expect(await nothingLeftOnThePhone(), isTrue);
  });

  test('a refresh that answers after a log out does not bring the tactics back', () async {
    final slow = tacticsOver(FakeTactics(clock: clock, latency: const Duration(milliseconds: 50)));

    final refresh = slow.refresh();
    await sessions.logOut();
    await refresh;

    expect(await nothingLeftOnThePhone(), isTrue);
  });

  test('a visitor keeps the public tactics between starts', () async {
    await sessions.logOut();
    server.user = null;
    await tactics.refresh();

    expect(await sessions.current(), isNull);
    expect(await tactics.watch().first, isNotNull);
  });

  Future<TacticsSnapshot> stored() async => (await tactics.watch().first)!;

  Future<TacticId> archiveOffline() async {
    await tactics.refresh();
    final published = (await stored()).tactics.firstWhere(
      (t) => t.authorId == AppDependencies.marko.id && t.status is Published,
    );
    changes.down = RepositoryFailure.unreachable;
    final archived = await ChangeTacticStatus(tactics: tactics, clock: clock)(
      id: published.id,
      action: TacticAction.archive,
      by: AppDependencies.marko,
    );
    expect(archived.isSuccess, isTrue);
    await tactics.send();
    return published.id;
  }

  test('an archive made without network shows at once, waits, and reaches the server once', () async {
    final id = await archiveOffline();
    expect((await stored()).pending, {id});
    expect((await stored()).tactics.firstWhere((t) => t.id == id).status, isA<Archived>());
    expect((await remote.find(id))!.status, isA<Published>());

    changes.down = RepositoryFailure.serverError;
    await tactics.refresh();
    expect((await stored()).tactics.firstWhere((t) => t.id == id).status, isA<Archived>());

    changes.down = null;
    await tactics.refresh();
    expect((await remote.find(id))!.status, isA<Archived>());
    expect((await stored()).pending, isEmpty);
    expect(changes.attempts.toSet(), hasLength(1));
  });

  test('the queue survives closing the app and sends with the key it got when the change was made', () async {
    final file = File('${Directory.systemTemp.createTempSync('outbox').path}/tft_insights.sqlite');
    await database.close();
    database = LocalDatabase(NativeDatabase(file));
    sessions = LocalFirstSessions(remote: server, database: database);
    await sessions.logIn(username: 'marko', password: 'tft-demo');
    tactics = tacticsOver(remote);
    final id = await archiveOffline();
    final key = (await database.select(database.outbox).getSingle()).idempotencyKey;
    await database.close();

    database = LocalDatabase(NativeDatabase(file));
    changes.down = null;
    tactics = tacticsOver(remote);
    await tactics.refresh();

    expect((await remote.find(id))!.status, isA<Archived>());
    expect(changes.attempts.last, key);
    expect(await database.select(database.outbox).get(), isEmpty);
  });

  test('a database from before the queue opens with the queue added and the stored tactics kept', () async {
    final old = LocalDatabase(
      NativeDatabase.memory(
        setup: (raw) {
          for (final statement in version1) {
            raw.execute(statement);
          }
          raw
            ..execute("INSERT INTO stored_tactics VALUES ('t-01', '{}')")
            ..execute('PRAGMA user_version = 1');
        },
      ),
    );
    addTearDown(old.close);

    expect(await old.select(old.storedTactics).get(), hasLength(1));
    expect(await old.select(old.outbox).get(), isEmpty);
    expect(await old.select(old.storedCatalog).get(), isEmpty);
  });

  test('a database from before sets opens with the stored tactics, the queue and the catalog in set 18', () async {
    final tactic = jsonEncode(seedTactics(now).first.toDto().toJson()..remove('set'));
    final catalog = jsonEncode(set19Catalog.toDto().toJson()..remove('set'));
    final old = LocalDatabase(
      NativeDatabase.memory(
        setup: (raw) {
          for (final statement in [...version1, ...version3]) {
            raw.execute(statement);
          }
          raw
            ..execute('INSERT INTO stored_tactics VALUES (?, ?)', ['t-01', tactic])
            ..execute(
              'INSERT INTO outbox (idempotency_key, author_id, tactic_id, change, from_status, based_on) '
              "VALUES ('k', 'u-marko', 't-01', ?, 'draft', '2026-12-14T13:32:00.000Z')",
              [tactic],
            )
            ..execute('INSERT INTO stored_catalog (contract) VALUES (?)', [catalog])
            ..execute('PRAGMA user_version = 3');
        },
      ),
    );
    addTearDown(old.close);

    Tactic read(String json) => TacticDto.fromJson(jsonDecode(json) as Map<String, Object?>).toDomain();
    expect(read((await old.select(old.storedTactics).getSingle()).contract).set, const SetId('18'));
    expect(read((await old.select(old.outbox).getSingle()).change).set, const SetId('18'));
    final stored = await old.select(old.storedCatalog).getSingle();
    expect(stored.setId, '18');
    expect(
      CatalogDto.fromJson(jsonDecode(stored.contract) as Map<String, Object?>).toDomain().champions,
      set19Catalog.champions,
    );
  });

  Future<Tactic> draftOffline() async {
    await tactics.refresh();
    changes.down = RepositoryFailure.unreachable;
    return (await stored()).tactics.firstWhere((t) => t.authorId == AppDependencies.marko.id && t.status is Draft);
  }

  Future<Tactic> edit(Tactic draft, String title, {required DateTime basedOn}) async {
    final saved = await SaveDraft(tactics: tactics, clock: clock)(
      id: draft.id,
      basedOn: basedOn,
      by: AppDependencies.marko,
      title: title,
      variants: draft.variants,
    );
    return saved.valueOrNull!;
  }

  test('two edits of a draft made without network reach the server in order', () async {
    final draft = await draftOffline();
    final first = await edit(draft, 'Prva izmena', basedOn: draft.updatedAt);
    await edit(draft, 'Druga izmena', basedOn: first.updatedAt);
    expect((await stored()).pending, {draft.id});

    changes.down = null;
    await tactics.refresh();

    expect((await remote.find(draft.id))!.title, 'Druga izmena');
    expect(changes.attempts.toSet(), hasLength(2));
    expect((await stored()).pending, isEmpty);
    expect((await stored()).tactics.firstWhere((t) => t.id == draft.id).title, 'Druga izmena');
  });

  test('an edit made on a draft that changed meanwhile is refused and the server draft comes back', () async {
    final draft = await draftOffline();
    await edit(draft, 'Na telefonu', basedOn: draft.updatedAt);
    await remote.save(
      draft.copyWith(title: 'Na serveru', updatedAt: now.add(const Duration(hours: 1))),
      from: draft.status,
      version: draft.updatedAt,
    );

    changes.down = null;
    await tactics.refresh();

    final refused = await database.select(database.outbox).getSingle();
    expect((jsonDecode(refused.problem!) as Map)['code'], 'edited-meanwhile');
    expect((await stored()).pending, isEmpty);
    expect((await stored()).tactics.firstWhere((t) => t.id == draft.id).title, 'Na serveru');
  });

  test('an edit made on a version the queue has since sent is based on the server answer', () async {
    final draft = await draftOffline();
    final first = await edit(draft, 'Prva izmena', basedOn: draft.updatedAt);
    changes.down = null;
    await tactics.send();
    await edit(draft, 'Druga izmena', basedOn: first.updatedAt);
    await tactics.send();

    expect(await database.select(database.outbox).get(), isEmpty);
    expect((await remote.find(draft.id))!.title, 'Druga izmena');
  });

  test('deleting a draft drops its edits that wait', () async {
    final draft = await draftOffline();
    await edit(draft, 'Prva izmena', basedOn: draft.updatedAt);

    expect((await tactics.delete(draft.id)).isSuccess, isTrue);
    expect(await database.select(database.outbox).get(), isEmpty);
  });

  test('a change waiting through a log out shows again when its author signs back in', () async {
    final id = await archiveOffline();
    await sessions.logOut();
    await sessions.logIn(username: 'marko', password: 'tft-demo');
    await tactics.refresh();

    expect((await stored()).pending, {id});
    expect((await stored()).tactics.firstWhere((t) => t.id == id).status, isA<Archived>());
  });

  test('a refresh keeps the patches of the set for the patch page', () async {
    await tactics.refresh();
    expect((await stored()).patches, seedPatches);
  });

  test('a refresh keeps the catalog, so the draft editor opens without network', () async {
    await tactics.refresh();
    final offline = await LocalFirstCatalog(remote: UnreachableCatalog(), database: database).catalog();
    expect(offline, await remote.catalog());
  });

  test(
    'a refused archive is not sent again, brings the server state back and waits for U redu after a restart',
    () async {
      final file = File('${Directory.systemTemp.createTempSync('refused').path}/tft_insights.sqlite');
      await database.close();
      database = LocalDatabase(NativeDatabase(file));
      sessions = LocalFirstSessions(remote: server, database: database);
      await sessions.logIn(username: 'marko', password: 'tft-demo');
      tactics = tacticsOver(remote);
      final id = await archiveOffline();
      final published = (await remote.find(id))!;
      final hidden = Hidden(
        reason: HideReason.parse('Kopija tuđe taktike').valueOrNull!,
        by: const UserId('u-ana'),
        at: now,
      );
      await remote.save(
        published.copyWith(status: hidden),
        from: published.status,
        version: published.updatedAt,
      );
      final attempts = changes.attempts.length;

      changes.down = null;
      await tactics.refresh();
      await tactics.refresh();

      expect(changes.attempts, hasLength(attempts + 1));
      final rejection = (await stored()).rejections.single;
      expect(rejection.reason, InvalidTransition(from: hidden, to: rejection.intended.status));
      expect((await stored()).pending, isEmpty);
      expect((await stored()).tactics.firstWhere((t) => t.id == id).status, hidden);
      await database.close();

      database = LocalDatabase(NativeDatabase(file));
      tactics = tacticsOver(remote);
      expect((await stored()).rejections.single, rejection);
      await tactics.acknowledge(rejection.key);
      expect((await stored()).rejections, isEmpty);
    },
  );

  test(
    'changes waiting through a log out or an expiry are not shown to or sent by another user, only by their author',
    () async {
      final id = await archiveOffline();
      final attempts = changes.attempts.length;
      changes.down = null;

      final reported = sessions.expirations.first;
      server.expire();
      await reported;
      await tactics.send();
      await sessions.logIn(username: 'marko', password: 'tft-demo');
      await sessions.logOut();
      expect(await database.select(database.outbox).get(), hasLength(1));

      server.user = const User(id: UserId('u-petar'), name: 'Petar', role: Role.user);
      await sessions.logIn(username: 'korisnik1', password: 'tft-demo');
      await tactics.refresh();
      expect((await stored()).pending, isEmpty);
      expect(changes.attempts, hasLength(attempts));
      expect((await remote.find(id))!.status, isA<Published>());

      await sessions.logOut();
      server.user = AppDependencies.marko;
      await sessions.logIn(username: 'marko', password: 'tft-demo');
      await tactics.refresh();
      expect((await remote.find(id))!.status, isA<Archived>());
      expect(await database.select(database.outbox).get(), isEmpty);
    },
  );
}
