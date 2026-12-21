import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui/ui.dart';
import 'package:use_cases/use_cases.dart';

void main() {
  final now = DateTime.utc(2026, 12, 15, 18);
  final tactic = Tactic(
    id: const TacticId('t-05'),
    authorId: const UserId('u-marko'),
    authorName: 'Marko',
    title: 'Fae Ezreal',
    description: '',
    carry: const Champion(id: ChampionId('TFT18_Ezreal'), name: 'Ezreal', cost: 4),
    set: const SetId('18'),
    status: Archived(at: now),
    updatedAt: now,
  );

  test('a refused archive names the tactic, the reason and that the server state is shown', () {
    final hidden = Hidden(
      reason: HideReason.parse('Kopija tuđe taktike').valueOrNull!,
      by: const UserId('u-ana'),
      at: now,
    );
    final change = RejectedChange(
      key: 'key-1',
      intended: tactic,
      reason: InvalidTransition(from: hidden, to: tactic.status),
    );

    expect(
      rejectionMessage(change),
      'Server nije prihvatio arhiviranje „Fae Ezreal“. Taktiku je u međuvremenu sakrio administrator. '
      'Prikazano je stanje sa servera.',
    );
  });

  test('a refused draft edit gives the reason the server sent', () {
    final change = RejectedChange(
      key: 'key-2',
      intended: tactic.copyWith(status: const Draft()),
      reason: const EditedMeanwhile(),
    );

    expect(
      rejectionMessage(change),
      'Server nije prihvatio izmenu nacrta „Fae Ezreal“. Taktika je u međuvremenu izmenjena. '
      'Prikazano je stanje sa servera.',
    );
  });
}
