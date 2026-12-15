import 'package:domain/domain.dart';

import 'clock.dart';
import 'ports/tactic_repository.dart';

final class ChangeTacticStatus {
  const ChangeTacticStatus({required this.tactics, required this.clock});

  final TacticRepository tactics;
  final Clock clock;

  Future<Result<Tactic>> call({
    required TacticId id,
    required TacticAction action,
    required User by,
    HideReason? reason,
    TacticStatusKind? from,
  }) async {
    final tactic = await tactics.find(id);
    if (tactic == null) return const Failure(NotFound());
    final now = clock.now();
    final result = switch ((action, reason)) {
      (TacticAction.archive, _) => archiveTactic(tactic, by: by, now: now),
      (TacticAction.publish, _) => publishTactic(tactic, by: by, now: now),
      (TacticAction.hide, final reason?) => hideTactic(tactic, by: by, reason: reason, now: now),
      (TacticAction.hide, null) => const Failure<Tactic>(HideReasonTooShort(0, min: HideReason.minLength)),
      (TacticAction.restore, _) => restoreTactic(tactic, by: by, now: now),
    };
    final saved = switch (result) {
      Failure(:final error) => Failure<Tactic>(error),
      Success(:final value) when from != null && from != tactic.status.kind => Failure<Tactic>(
        InvalidTransition(from: tactic.status, to: value.status),
      ),
      Success(:final value) => await tactics.save(value, from: tactic.status, version: tactic.updatedAt),
    };
    if (saved case Failure(error: InvalidTransition(:final to))) {
      if (await tactics.find(id) case final current? when sameIntent(current, current.copyWith(status: to))) {
        return Success(current);
      }
    }
    return saved;
  }
}
