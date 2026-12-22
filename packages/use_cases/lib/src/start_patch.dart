import 'package:domain/domain.dart';

import 'clock.dart';
import 'ports/tactic_repository.dart';

final class StartPatch {
  const StartPatch({required this.tactics, required this.clock});

  final TacticRepository tactics;
  final Clock clock;

  Future<Result<TierList>> call({required PatchId id, required List<PatchNote> notes, required User by}) async =>
      switch (startPatch(await tactics.currentTierList(), id, by: by)) {
        Failure(:final error) => Failure(error),
        Success() => await tactics.release(
          Patch(id: id, releasedOn: clock.now(), notes: notes),
          by: by,
        ),
      };
}
