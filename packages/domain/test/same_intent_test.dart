import 'package:domain/domain.dart';
import 'package:test/test.dart';

void main() {
  final now = DateTime.utc(2026, 12, 14, 18);
  const marko = User(id: UserId('u-marko'), name: 'Marko', role: Role.creator);
  const ahri = Champion(id: ChampionId('ahri'), name: 'Ahri', cost: 4);
  final reason = HideReason.parse('Postava više ne radi na ovom patchu.').valueOrNull!;
  final tactic = Tactic(
    id: const TacticId('t-1'),
    authorId: marko.id,
    authorName: marko.name,
    title: 'Ahri na nivou 8',
    description: '',
    carry: ahri,
    set: const SetId('19'),
    status: Archived(at: now),
    updatedAt: now,
  );
  final later = now.add(const Duration(hours: 1));

  test('a tactic that already has the status a change leads to is the same intent, whenever it got there', () {
    expect(
      sameIntent(
        tactic,
        tactic.copyWith(
          status: Archived(at: later),
          updatedAt: later,
        ),
      ),
      isTrue,
    );
    expect(sameIntent(tactic, tactic.copyWith(status: Published(at: later))), isFalse);
  });

  test('a hide is the same intent only with the same reason from the same admin', () {
    final hidden = tactic.copyWith(
      status: Hidden(reason: reason, by: const UserId('u-ana'), at: now),
    );

    expect(
      sameIntent(
        hidden,
        hidden.copyWith(
          status: Hidden(reason: reason, by: const UserId('u-ana'), at: later),
        ),
      ),
      isTrue,
    );
    expect(
      sameIntent(
        hidden,
        hidden.copyWith(
          status: Hidden(reason: reason, by: const UserId('u-ivana'), at: later),
        ),
      ),
      isFalse,
    );
  });

  test('an edit is the same intent only when the tactic already reads the same', () {
    expect(sameIntent(tactic, tactic.copyWith(updatedAt: later)), isTrue);
    expect(sameIntent(tactic, tactic.copyWith(title: 'Ahri na nivou 9', updatedAt: later)), isFalse);
  });
}
