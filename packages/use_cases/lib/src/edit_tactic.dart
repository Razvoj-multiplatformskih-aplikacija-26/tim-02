import 'package:domain/domain.dart';

import 'clock.dart';
import 'ports/tactic_repository.dart';

final class EditTactic {
  const EditTactic({required this.tactics, required this.clock});

  final TacticRepository tactics;
  final Clock clock;

  Future<Result<Tactic>> call({
    required TacticId id,
    required User by,
    required String title,
    required String description,
    required List<TacticVariant> variants,
    required DateTime basedOn,
  }) async {
    final tactic = await tactics.find(id);
    if (tactic == null) return const Failure(NotFound());
    return switch (editTactic(
      tactic,
      by: by,
      title: title,
      description: description,
      variants: variants,
      now: clock.now(),
    )) {
      Failure(:final error) => Failure(error),
      Success(:final value) when sameIntent(tactic, value) => Success(tactic),
      Success(:final value) => switch (await tactics.save(value, from: tactic.status, version: basedOn)) {
        Success() && final saved => saved,
        Failure(:final error) => switch (await tactics.find(id)) {
          final current? when sameIntent(current, value) => Success(current),
          _ when error is InvalidTransition => const Failure(EditedMeanwhile()),
          _ => Failure(error),
        },
      },
    };
  }
}
