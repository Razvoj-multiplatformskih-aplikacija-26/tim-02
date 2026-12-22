import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:blocs/blocs.dart';
import 'package:domain/domain.dart';
import 'package:test/test.dart';
import 'package:use_cases/use_cases.dart';

import 'fake_tactics.dart';

void main() {
  final now = DateTime.utc(2026, 10, 28, 12);
  const ahri = Champion(id: ChampionId('ahri'), name: 'Ahri', cost: 4);

  Tactic tactic(String id, User author, TacticStatus status, {String set = '19'}) => Tactic(
    id: TacticId(id),
    authorId: author.id,
    authorName: author.name,
    title: id,
    description: '',
    carry: ahri,
    set: SetId(set),
    status: status,
    updatedAt: now,
  );

  TacticsBloc blocWith(FakeTactics tactics, {User? user = marko, TacticsFeed? feed, Duration? refreshEvery}) {
    feed ??= OnlineTacticsFeed(tactics: tactics, clock: FixedClock(now));
    return TacticsBloc(
      watchTactics: WatchTactics(feed: feed),
      refreshTactics: RefreshTactics(feed: feed),
      acknowledgeRejection: AcknowledgeRejection(feed: feed),
      changeStatus: ChangeTacticStatus(tactics: tactics, clock: FixedClock(now)),
      placeTactic: PlaceTactic(tactics: tactics),
      clock: FixedClock(now),
      user: user,
      refreshEvery: refreshEvery,
    );
  }

  blocTest<TacticsBloc, TacticsState>(
    'TacticsBloc builds the comps from everyone and my tactics from mine',
    build: () => blocWith(
      FakeTactics(
        tactics: [
          tactic('t-1', marko, const Draft()),
          tactic('t-2', luka, Published(at: now)),
          tactic('t-3', luka, const Draft()),
        ],
        tierList: const TierList(
          patch: PatchId('19.2b'),
          placements: [TierPlacement(tactic: TacticId('t-2'), tier: Tier.s)],
        ),
      ),
    ),
    act: (bloc) => bloc.add(const TacticsRequested()),
    expect: () => [
      const TacticsLoading(),
      isA<TacticsLoaded>()
          .having((s) => s.mine.single.id, 'mine', const TacticId('t-1'))
          .having((s) => s.comps[Tier.s]!.single.id, 'comps', const TacticId('t-2')),
    ],
  );

  blocTest<TacticsBloc, TacticsState>(
    'TacticsBloc reports an empty answer',
    build: () => blocWith(FakeTactics()),
    act: (bloc) => bloc.add(const TacticsRequested()),
    expect: () => [const TacticsLoading(), isA<TacticsEmpty>()],
  );

  late FakeTactics source;
  blocTest<TacticsBloc, TacticsState>(
    'TacticsBloc refreshes without the loader and finishes the pull',
    build: () => blocWith(source = FakeTactics()),
    act: (bloc) async {
      bloc.add(const TacticsRequested());
      await bloc.stream.firstWhere((s) => s is TacticsEmpty);
      source.tactics.add(tactic('t-1', marko, const Draft()));
      final refresh = TacticsRefreshed();
      bloc.add(refresh);
      await refresh.handled;
    },
    expect: () => [const TacticsLoading(), isA<TacticsEmpty>(), isA<TacticsLoaded>()],
  );

  blocTest<TacticsBloc, TacticsState>(
    'TacticsBloc shows a saved tactic at once without asking the server again',
    build: () => blocWith(FakeTactics(tactics: [tactic('t-1', marko, const Draft())])),
    act: (bloc) async {
      bloc.add(const TacticsRequested());
      await bloc.stream.firstWhere((s) => s is TacticsLoaded);
      bloc.add(TacticSaved(tactic('t-1', marko, const Draft()).copyWith(title: 'Ahri 8')));
    },
    skip: 2,
    expect: () => [isA<TacticsLoaded>().having((s) => s.tactics.single.title, 'title', 'Ahri 8')],
  );

  blocTest<TacticsBloc, TacticsState>(
    'TacticsBloc reports a failed request',
    build: () => blocWith(FakeTactics(failing: true)),
    act: (bloc) => bloc.add(const TacticsRequested()),
    expect: () => [const TacticsLoading(), isA<TacticsFailure>()],
  );

  blocTest<TacticsBloc, TacticsState>(
    'TacticsBloc marks my tactic in flight, archives it and reports it over the refreshed list',
    build: () => blocWith(FakeTactics(tactics: [tactic('t-1', marko, const Draft())])),
    act: (bloc) async {
      bloc.add(const TacticsRequested());
      await bloc.stream.firstWhere((s) => s is TacticsLoaded);
      bloc.add(const TacticActionRequested(TacticId('t-1'), TacticAction.archive));
      await bloc.stream.firstWhere((s) => s is TacticsLoaded && s.notice != null);
    },
    skip: 2,
    expect: () => containsAllInOrder([
      isA<TacticsLoaded>().having((s) => s.inFlightId, 'in flight', const TacticId('t-1')),
      isA<TacticsLoaded>()
          .having((s) => s.mine.single.status, 'status', Archived(at: now))
          .having((s) => s.notice, 'notice', isA<TacticChanged>())
          .having((s) => s.actionsFor(const TacticId('t-1')), 'actions', isEmpty)
          .having((s) => s.isBusy, 'busy', isFalse),
    ]),
  );

  blocTest<TacticsBloc, TacticsState>(
    'TacticsBloc leaves only hidden tactics visible under the Hidden filter',
    build: () => blocWith(
      FakeTactics(
        tactics: [
          tactic('t-1', marko, const Draft()),
          tactic('t-2', luka, Published(at: now)),
          tactic(
            't-3',
            marko,
            Hidden(reason: HideReason.parse('Kopija tuđe taktike').valueOrNull!, by: const UserId('u-ana'), at: now),
          ),
        ],
      ),
    ),
    act: (bloc) async {
      bloc.add(const TacticsRequested());
      await bloc.stream.firstWhere((s) => s is TacticsLoaded);
      bloc.add(const TacticsFilterChanged(TacticStatusKind.hidden));
    },
    skip: 2,
    expect: () => [
      isA<TacticsLoaded>().having((s) => s.visible.map((t) => t.id), 'visible', [const TacticId('t-3')]),
    ],
  );

  blocTest<TacticsBloc, TacticsState>(
    'TacticsBloc lets an admin hide a published tactic with a reason',
    build: () => blocWith(
      FakeTactics(tactics: [tactic('t-1', luka, Published(at: now))]),
      user: ana,
    ),
    act: (bloc) async {
      bloc.add(const TacticsRequested());
      await bloc.stream.firstWhere((s) => s is TacticsLoaded);
      bloc.add(
        TacticActionRequested(
          const TacticId('t-1'),
          TacticAction.hide,
          reason: HideReason.parse('Kopija tuđe taktike').valueOrNull,
        ),
      );
      await bloc.stream.firstWhere((s) => s is TacticsLoaded && s.notice != null);
    },
    verify: (bloc) => expect(
      bloc.state,
      isA<TacticsLoaded>()
          .having((s) => s.tactics.single.status, 'status', isA<Hidden>())
          .having((s) => s.notice, 'notice', isA<TacticChanged>())
          .having((s) => s.actionsFor(const TacticId('t-1')), 'actions', {TacticAction.restore}),
    ),
  );

  blocTest<TacticsBloc, TacticsState>(
    'TacticsBloc lets an admin move a published tactic to another tier',
    build: () => blocWith(
      FakeTactics(
        tactics: [tactic('t-1', luka, Published(at: now))],
        tierList: const TierList(
          patch: PatchId('19.2b'),
          placements: [TierPlacement(tactic: TacticId('t-1'), tier: Tier.b)],
        ),
      ),
      user: ana,
    ),
    act: (bloc) async {
      bloc.add(const TacticsRequested());
      await bloc.stream.firstWhere((s) => s is TacticsLoaded);
      bloc.add(const TacticTierChanged(TacticId('t-1'), Tier.a));
      await bloc.stream.firstWhere((s) => s is TacticsLoaded && s.notice != null);
    },
    verify: (bloc) => expect(
      bloc.state,
      isA<TacticsLoaded>()
          .having((s) => s.comps[Tier.a]!.single.id, 'tier A', const TacticId('t-1'))
          .having((s) => s.notice, 'notice', const TacticPlaced(Tier.a)),
    ),
  );

  blocTest<TacticsBloc, TacticsState>(
    'TacticsBloc matches the search against the title and the author and keeps it across a reload',
    build: () => blocWith(
      FakeTactics(
        tactics: [
          tactic('t-1', marko, const Draft()),
          tactic('t-2', luka, Published(at: now)),
        ],
      ),
      user: ana,
    ),
    act: (bloc) async {
      bloc.add(const TacticsRequested());
      await bloc.stream.firstWhere((s) => s is TacticsLoaded);
      bloc.add(const TacticsSearchChanged(' LUKA'));
      await bloc.stream.firstWhere((s) => s is TacticsLoaded && s.search.isNotEmpty);
      final refresh = TacticsRefreshed();
      bloc.add(refresh);
      await refresh.handled;
    },
    verify: (bloc) => expect((bloc.state as TacticsLoaded).visible.map((t) => t.id), [const TacticId('t-2')]),
  );

  blocTest<TacticsBloc, TacticsState>(
    'TacticsBloc keeps an older set among my tactics but leaves only the current set in the table',
    build: () => blocWith(
      FakeTactics(
        tactics: [
          tactic('t-1', marko, const Draft()),
          tactic('t-2', marko, const Draft(), set: '17'),
        ],
      ),
    ),
    act: (bloc) => bloc.add(const TacticsRequested()),
    skip: 1,
    expect: () => [
      isA<TacticsLoaded>()
          .having(
            (s) => s.mine.map((t) => t.id),
            'mine',
            unorderedEquals([const TacticId('t-1'), const TacticId('t-2')]),
          )
          .having((s) => s.visible.map((t) => t.id), 'visible', [const TacticId('t-1')]),
    ],
  );

  blocTest<TacticsBloc, TacticsState>(
    'TacticsBloc leaves only the tactics placed in the chosen tier visible',
    build: () => blocWith(
      FakeTactics(
        tactics: [
          tactic('t-1', luka, Published(at: now)),
          tactic('t-2', luka, Published(at: now)),
        ],
        tierList: const TierList(
          patch: PatchId('19.2b'),
          placements: [TierPlacement(tactic: TacticId('t-1'), tier: Tier.b)],
        ),
      ),
      user: ana,
    ),
    act: (bloc) async {
      bloc.add(const TacticsRequested());
      await bloc.stream.firstWhere((s) => s is TacticsLoaded);
      bloc.add(const TacticsTierFilterChanged(Tier.b));
    },
    skip: 2,
    expect: () => [
      isA<TacticsLoaded>().having((s) => s.visible.map((t) => t.id), 'visible', [const TacticId('t-1')]),
    ],
  );

  blocTest<TacticsBloc, TacticsState>(
    'TacticsBloc shows a signed-out visitor only the comps and loads my tactics once I sign in',
    build: () => blocWith(
      FakeTactics(
        tactics: [
          tactic('t-1', marko, Published(at: now)),
          tactic('t-2', marko, const Draft()),
        ],
      ),
      user: null,
    ),
    act: (bloc) async {
      bloc.add(const TacticsUserChanged(null));
      await bloc.stream.firstWhere((s) => s is TacticsLoaded);
      bloc.add(const TacticsUserChanged(marko));
    },
    expect: () => [
      const TacticsLoading(),
      isA<TacticsLoaded>()
          .having((s) => s.tactics.map((t) => t.id), 'tactics', [const TacticId('t-1')])
          .having((s) => s.mine, 'mine', isEmpty)
          .having((s) => s.actionsFor(const TacticId('t-1')), 'actions', isEmpty),
      isA<TacticsLoaded>().having((s) => s.mine.map((t) => t.id), 'mine', [
        const TacticId('t-1'),
        const TacticId('t-2'),
      ]),
    ],
  );

  blocTest<TacticsBloc, TacticsState>(
    'TacticsBloc shows a refused placement over the list as the server has it now',
    build: () => blocWith(
      source = FakeTactics(
        tactics: [
          tactic('t-1', luka, Published(at: now)),
          tactic('t-2', luka, Published(at: now)),
          tactic('t-3', luka, Published(at: now)),
          tactic('t-4', luka, Published(at: now)),
        ],
        tierList: const TierList(
          patch: PatchId('19.2b'),
          placements: [
            TierPlacement(tactic: TacticId('t-1'), tier: Tier.s),
            TierPlacement(tactic: TacticId('t-2'), tier: Tier.s),
          ],
        ),
      ),
      user: ana,
    ),
    act: (bloc) async {
      bloc.add(const TacticsRequested());
      await bloc.stream.firstWhere((s) => s is TacticsLoaded);
      source.tierList = source.tierList.place(const TacticId('t-3'), Tier.s);
      bloc.add(const TacticTierChanged(TacticId('t-4'), Tier.s));
      await bloc.stream.firstWhere((s) => s is TacticsLoaded && s.notice != null);
    },
    verify: (bloc) => expect(
      bloc.state,
      isA<TacticsLoaded>().having((s) => s.notice, 'notice', const TacticRejected(TierFull(Tier.s, max: 3))).having(
        (s) => s.comps[Tier.s]!.map((t) => t.id),
        'S',
        [const TacticId('t-1'), const TacticId('t-2'), const TacticId('t-3')],
      ),
    ),
  );

  blocTest<TacticsBloc, TacticsState>(
    'TacticsBloc keeps the list on screen with the reason when a refresh fails, and clears it after the next one',
    build: () => blocWith(source = FakeTactics(tactics: [tactic('t-1', marko, const Draft())])),
    act: (bloc) async {
      bloc.add(const TacticsRequested());
      await bloc.stream.firstWhere((s) => s is TacticsLoaded);
      source.failing = true;
      final failed = TacticsRefreshed();
      bloc.add(failed);
      await failed.handled;
      source.failing = false;
      final refreshed = TacticsRefreshed();
      bloc.add(refreshed);
      await refreshed.handled;
    },
    skip: 2,
    expect: () => [
      isA<TacticsLoaded>()
          .having((s) => s.mine.single.id, 'mine', const TacticId('t-1'))
          .having((s) => s.refreshFailure, 'failure', isA<RepositoryException>()),
      isA<TacticsLoaded>().having((s) => s.refreshFailure, 'failure', isNull),
    ],
  );

  blocTest<TacticsBloc, TacticsState>(
    'TacticsBloc keeps an empty answer with its time and the reason when a refresh fails',
    build: () => blocWith(source = FakeTactics()),
    act: (bloc) async {
      bloc.add(const TacticsRequested());
      await bloc.stream.firstWhere((s) => s is TacticsEmpty);
      source.failing = true;
      final failed = TacticsRefreshed();
      bloc.add(failed);
      await failed.handled;
    },
    skip: 2,
    expect: () => [isA<TacticsEmpty>().having((s) => s.refreshFailure, 'failure', isA<RepositoryException>())],
  );

  late OnlineTacticsFeed feed;
  blocTest<TacticsBloc, TacticsState>(
    'TacticsBloc shows a snapshot the feed brings without being asked',
    build: () {
      final tactics = FakeTactics(tactics: [tactic('t-1', marko, const Draft())]);
      return blocWith(
        tactics,
        feed: feed = OnlineTacticsFeed(tactics: tactics, clock: FixedClock(now)),
      );
    },
    act: (bloc) => feed.refresh(),
    expect: () => [
      isA<TacticsLoaded>()
          .having((s) => s.mine.single.id, 'mine', const TacticId('t-1'))
          .having((s) => s.refreshedAt, 'refreshed at', now),
    ],
  );

  blocTest<TacticsBloc, TacticsState>(
    'TacticsBloc shows stored tactics that arrive after a failed refresh with the reason',
    build: () {
      source = FakeTactics(tactics: [tactic('t-1', marko, const Draft())], failing: true);
      return blocWith(
        source,
        feed: feed = OnlineTacticsFeed(tactics: source, clock: FixedClock(now)),
      );
    },
    act: (bloc) async {
      bloc.add(const TacticsRequested());
      await bloc.stream.firstWhere((s) => s is TacticsFailure);
      source.failing = false;
      await feed.refresh();
    },
    expect: () => [
      const TacticsLoading(),
      isA<TacticsFailure>(),
      isA<TacticsLoaded>().having((s) => s.refreshFailure, 'failure', isA<RepositoryException>()),
    ],
  );

  late StreamController<TacticsSnapshot?> stored;
  blocTest<TacticsBloc, TacticsState>(
    'TacticsBloc goes back to loading when the stored tactics are cleared',
    build: () => blocWith(FakeTactics(), feed: StoredFeed(stored = StreamController())),
    act: (bloc) async {
      stored.add(
        TacticsSnapshot(
          tactics: [tactic('t-1', marko, const Draft())],
          tierList: const TierList(patch: PatchId('19.2b'), placements: []),
          refreshedAt: now,
        ),
      );
      await bloc.stream.firstWhere((s) => s is TacticsLoaded);
      stored.add(null);
    },
    expect: () => [isA<TacticsLoaded>(), const TacticsLoading()],
  );

  blocTest<TacticsBloc, TacticsState>(
    'TacticsBloc shows which tactics still wait to be sent',
    build: () => blocWith(FakeTactics(), feed: StoredFeed(stored = StreamController())),
    act: (bloc) => stored.add(
      TacticsSnapshot(
        tactics: [tactic('t-1', marko, Archived(at: now))],
        tierList: const TierList(patch: PatchId('19.2b'), placements: []),
        refreshedAt: now,
        pending: const {TacticId('t-1')},
      ),
    ),
    expect: () => [
      isA<TacticsLoaded>().having((s) => s.pending, 'pending', {const TacticId('t-1')}),
    ],
  );

  late StoredFeed refused;
  blocTest<TacticsBloc, TacticsState>(
    'TacticsBloc shows why the server refused a change until U redu',
    build: () => blocWith(FakeTactics(), feed: refused = StoredFeed(StreamController())),
    act: (bloc) async {
      refused.snapshots.add(
        TacticsSnapshot(
          tactics: [tactic('t-1', marko, Published(at: now))],
          tierList: const TierList(patch: PatchId('19.2b'), placements: []),
          refreshedAt: now,
          rejections: [
            RejectedChange(
              key: 'key-1',
              intended: tactic('t-1', marko, Archived(at: now)),
              reason: InvalidTransition(
                from: Hidden(reason: HideReason.parse('Kopija tuđe taktike').valueOrNull!, by: ana.id, at: now),
                to: Archived(at: now),
              ),
            ),
          ],
        ),
      );
      await bloc.stream.firstWhere((s) => s is TacticsLoaded);
      bloc.add(const TacticRejectionAcknowledged('key-1'));
    },
    expect: () => [isA<TacticsLoaded>().having((s) => s.rejections.single.key, 'key', 'key-1')],
    verify: (_) => expect(refused.acknowledged, ['key-1']),
  );

  blocTest<TacticsBloc, TacticsState>(
    'TacticsBloc refreshes on its own while it is open',
    build: () => blocWith(source = FakeTactics(), refreshEvery: const Duration(milliseconds: 10)),
    act: (bloc) async {
      bloc.add(const TacticsRequested());
      await bloc.stream.firstWhere((s) => s is TacticsEmpty);
      source.tactics.add(tactic('t-1', marko, const Draft()));
      await bloc.stream.firstWhere((s) => s is TacticsLoaded);
    },
    expect: () => [const TacticsLoading(), isA<TacticsEmpty>(), isA<TacticsLoaded>()],
  );
}

final class StoredFeed implements TacticsFeed {
  StoredFeed(this.snapshots);

  final StreamController<TacticsSnapshot?> snapshots;
  final acknowledged = <String>[];

  @override
  Stream<TacticsSnapshot?> watch() => snapshots.stream;

  @override
  Future<void> refresh() async {}

  @override
  Future<void> acknowledge(String changeKey) async => acknowledged.add(changeKey);
}
