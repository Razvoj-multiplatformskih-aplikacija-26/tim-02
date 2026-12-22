import 'package:domain/domain.dart';
import 'package:test/test.dart';

void main() {
  const ana = User(id: UserId('u-ana'), name: 'Ana', role: Role.admin);
  const marko = User(id: UserId('u-marko'), name: 'Marko', role: Role.creator);
  const current = TierList(
    patch: PatchId('19.2b'),
    placements: [TierPlacement(tactic: TacticId('t-1'), tier: Tier.s)],
  );

  test('a newer patch of the same set keeps the tier list, and a new set starts it empty', () {
    expect(
      startPatch(current, const PatchId('19.3'), by: ana),
      const Success(
        TierList(
          patch: PatchId('19.3'),
          placements: [TierPlacement(tactic: TacticId('t-1'), tier: Tier.s)],
        ),
      ),
    );
    expect(startPatch(current, const PatchId('19.2c'), by: ana).valueOrNull?.placements, current.placements);
    expect(
      startPatch(current, const PatchId('20.1'), by: ana),
      const Success(TierList(patch: PatchId('20.1'), placements: [])),
    );
  });

  test('refuses an older or malformed patch, and anyone but an admin', () {
    for (final id in ['19.2b', '19.2', '19.1c', '18.6', '19', '19.3B', '019.3', '19.03', 'set 20', '']) {
      expect(startPatch(current, PatchId(id), by: ana), const Failure<TierList>(InvalidPatch()), reason: id);
    }
    expect(startPatch(current, const PatchId('19.3'), by: marko), const Failure<TierList>(NotAllowed()));
  });

  test('reads one note per line, + for a buff and - for a nerf', () {
    expect(patchNotes('+ Jinx: više štete.\n\n  - Annie: slabiji štit.\nNovi susret.  '), const [
      PatchNote(change: NoteChange.buff, text: 'Jinx: više štete.'),
      PatchNote(change: NoteChange.nerf, text: 'Annie: slabiji štit.'),
      PatchNote(change: NoteChange.adjust, text: 'Novi susret.'),
    ]);
  });
}
