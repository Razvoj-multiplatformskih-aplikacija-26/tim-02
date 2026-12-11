import 'dart:async';

import 'package:domain/domain.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/data/fake_tactics.dart';
import 'package:mobile/data/local/local_database.dart';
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

void main() {
  final now = DateTime.utc(2026, 12, 14, 13, 32);
  final clock = FixedClock(now);

  late LocalDatabase database;
  late FakeServerSessions server;
  late LocalFirstSessions sessions;
  late FakeTactics remote;
  late LocalFirstTactics tactics;

  setUp(() async {
    database = LocalDatabase(NativeDatabase.memory());
    server = FakeServerSessions();
    sessions = LocalFirstSessions(remote: server, database: database);
    remote = FakeTactics(clock: clock, latency: Duration.zero);
    tactics = LocalFirstTactics(remote: remote, database: database, clock: clock);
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
              .having((s) => s.tactics, 'tactics', hasLength(30))
              .having((s) => s.tierList.patch, 'patch', const PatchId('18.5c'))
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
    expect(stored?.tactics, hasLength(30));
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
    final slow = LocalFirstTactics(
      remote: FakeTactics(clock: clock, latency: const Duration(milliseconds: 50)),
      database: database,
      clock: clock,
    );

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
}
