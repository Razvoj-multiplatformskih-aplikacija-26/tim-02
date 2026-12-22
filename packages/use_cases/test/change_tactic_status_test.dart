import 'package:domain/domain.dart';
import 'package:test/test.dart';
import 'package:use_cases/use_cases.dart';

const marko = User(id: UserId('u-marko'), name: 'Marko', role: Role.creator);
const ahri = Champion(id: ChampionId('DA_19_Ahri'), name: 'Ahri', cost: 4);
final now = DateTime.utc(2026, 11, 21, 1);

Tactic tactic(TacticStatus status) => Tactic(
  id: const TacticId('t-1'),
  authorId: marko.id,
  authorName: marko.name,
  title: 'Ahri na nivou 8',
  description: '',
  carry: ahri,
  set: const SetId('19'),
  status: status,
  updatedAt: now,
);

final class ChangedMeanwhile implements TacticRepository {
  ChangedMeanwhile({required this.seen, required this.stored});

  final Tactic seen;
  Tactic stored;

  @override
  Future<Tactic?> find(TacticId id) async => found++ == 0 ? seen : stored;

  var found = 0;

  @override
  Future<Result<Tactic>> save(Tactic tactic, {required TacticStatus from, required DateTime version}) async {
    if (stored.status != from) return Failure(InvalidTransition(from: stored.status, to: tactic.status));
    if (from.kind == tactic.status.kind && stored.updatedAt != version) return const Failure(EditedMeanwhile());
    return Success(stored = tactic);
  }

  @override
  Future<List<Tactic>> all() => throw UnimplementedError();

  @override
  Future<TierList> currentTierList() => throw UnimplementedError();

  @override
  Future<List<Patch>> patches() => throw UnimplementedError();

  @override
  Future<Result<TierList>> release(Patch patch, {required User by}) => throw UnimplementedError();

  @override
  Future<Result<Tactic>> create(Tactic draft) => throw UnimplementedError();

  @override
  Future<Result<TacticId>> delete(TacticId id) => throw UnimplementedError();

  @override
  Future<Result<TierList>> place(Tactic tactic, Tier? tier, {required User by}) => throw UnimplementedError();
}

void main() {
  final published = Published(at: now.subtract(const Duration(days: 2)));
  final hidden = Hidden(
    reason: HideReason.parse('Zastarela postava.').valueOrNull!,
    by: const UserId('u-ana'),
    at: now.subtract(const Duration(minutes: 1)),
  );

  test('saves a change from the status it was made on', () async {
    final tactics = ChangedMeanwhile(seen: tactic(published), stored: tactic(published));

    final result = await ChangeTacticStatus(tactics: tactics, clock: FixedClock(now))(
      id: const TacticId('t-1'),
      action: TacticAction.archive,
      by: marko,
    );

    expect(result.valueOrNull?.status, Archived(at: now));
    expect(tactics.stored.status, Archived(at: now));
  });

  test('refuses a change when someone changed the status in the meantime', () async {
    final tactics = ChangedMeanwhile(seen: tactic(published), stored: tactic(hidden));

    final result = await ChangeTacticStatus(tactics: tactics, clock: FixedClock(now))(
      id: const TacticId('t-1'),
      action: TacticAction.archive,
      by: marko,
    );

    final refused = InvalidTransition(
      from: hidden,
      to: Archived(at: now),
    );
    expect(result, Failure<Tactic>(refused));
    expect(tactics.stored.status, hidden);
  });

  test('refuses a change made on a status the tactic no longer has, even when the new status allows it', () async {
    final tactics = ChangedMeanwhile(seen: tactic(hidden), stored: tactic(hidden));

    final result = await ChangeTacticStatus(tactics: tactics, clock: FixedClock(now))(
      id: const TacticId('t-1'),
      action: TacticAction.archive,
      by: marko,
      from: TacticStatusKind.published,
    );

    expect(
      result,
      Failure<Tactic>(
        InvalidTransition(
          from: hidden,
          to: Archived(at: now),
        ),
      ),
    );
    expect(tactics.stored.status, hidden);
  });

  test('an archive that finds the tactic already archived is the same intent and keeps the first time', () async {
    final archived = Archived(at: now.subtract(const Duration(minutes: 5)));
    final tactics = ChangedMeanwhile(seen: tactic(published), stored: tactic(archived));

    final result = await ChangeTacticStatus(tactics: tactics, clock: FixedClock(now))(
      id: const TacticId('t-1'),
      action: TacticAction.archive,
      by: marko,
    );

    expect(result.valueOrNull?.status, archived);
  });

  test('an edit made on an older version is refused, unless the tactic already is what the edit asks for, even when both land at once', () async {
    final variant = TacticVariant(
      name: 'Ahri 8',
      playstyle: Playstyle.fast8,
      difficulty: Difficulty.medium,
      early: const Lineup.empty(),
      lineup: const Lineup.empty()
          .place(Placement(unit: Unit.parse(ahri).valueOrNull!, position: HexPosition.parse(0, 3).valueOrNull!))
          .valueOrNull!,
      flex: const [],
      itemPriority: const [],
      tip: '',
      stageTips: const {},
    );
    final draft = tactic(const Draft()).copyWith(variants: [variant]);
    final edit = EditTactic(
      tactics: ChangedMeanwhile(seen: draft, stored: draft),
      clock: FixedClock(now),
    );
    Future<Result<Tactic>> titled(String title) => edit(
      id: const TacticId('t-1'),
      by: marko,
      title: title,
      description: '',
      variants: [variant],
      basedOn: now.subtract(const Duration(hours: 1)),
    );

    expect((await titled('Ahri na nivou 9')).errorOrNull, const EditedMeanwhile());
    expect((await titled(draft.title)).valueOrNull, draft);

    Future<Result<Tactic>> meanwhile(Tactic stored) =>
        EditTactic(
          tactics: ChangedMeanwhile(seen: draft, stored: stored),
          clock: FixedClock(now),
        )(
          id: const TacticId('t-1'),
          by: marko,
          title: 'Ahri na nivou 9',
          description: '',
          variants: [variant],
          basedOn: now,
        );
    final landed = draft.copyWith(title: 'Ahri na nivou 9', updatedAt: now.add(const Duration(seconds: 1)));

    expect((await meanwhile(landed)).valueOrNull, landed);
    expect((await meanwhile(draft.copyWith(status: Archived(at: now)))).errorOrNull, const EditedMeanwhile());
  });
}
