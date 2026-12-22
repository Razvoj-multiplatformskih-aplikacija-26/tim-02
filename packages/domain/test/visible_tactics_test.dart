import 'package:domain/domain.dart';
import 'package:test/test.dart';

void main() {
  final now = DateTime.utc(2026, 10, 28, 12);
  const marko = User(id: UserId('u-marko'), name: 'Marko', role: Role.creator);
  const luka = User(id: UserId('u-luka'), name: 'Luka', role: Role.creator);
  const ana = User(id: UserId('u-ana'), name: 'Ana', role: Role.admin);
  const visitor = User(id: UserId('u-visitor'), name: 'Posetilac', role: Role.user);
  const ahri = Champion(id: ChampionId('ahri'), name: 'Ahri', cost: 4);

  Tactic tactic(String id, User author, TacticStatus status, {int daysAgo = 0, String set = '19'}) => Tactic(
    id: TacticId(id),
    authorId: author.id,
    authorName: author.name,
    title: id,
    description: '',
    carry: ahri,
    set: SetId(set),
    status: status,
    updatedAt: now.subtract(Duration(days: daysAgo)),
  );

  final tactics = [
    tactic('t-1', marko, const Draft()),
    tactic('t-2', marko, Published(at: now), daysAgo: 2),
    tactic('t-3', luka, Published(at: now), daysAgo: 1),
    tactic('t-4', luka, Archived(at: now), daysAgo: 3),
  ];

  const current = SetId('19');

  List<String> ids(List<Tactic> tactics) => [for (final t in tactics) t.id.value];

  group('visibleTactics', () {
    test('shows a user only published tactics', () {
      expect(ids(visibleTactics(tactics, visitor, set: current)), ['t-3', 't-2']);
    });

    test('shows a visitor who is not signed in only published tactics', () {
      expect(ids(visibleTactics(tactics, null, set: current)), ['t-3', 't-2']);
    });

    test('shows an author every own tactic and the published tactics of others', () {
      expect(ids(visibleTactics(tactics, marko, set: current)), ['t-1', 't-3', 't-2']);
    });

    test('shows an admin every tactic, newest first', () {
      expect(ids(visibleTactics(tactics, ana, set: current)), ['t-1', 't-3', 't-2', 't-4']);
    });

    test('shows a tactic of an older set only to its author', () {
      final old = [tactic('t-5', marko, Published(at: now), set: '17')];
      expect(ids(visibleTactics(old, marko, set: current)), ['t-5']);
      for (final user in [luka, ana, visitor, null]) {
        expect(visibleTactics(old, user, set: current), isEmpty);
      }
    });
  });
}
