import 'package:domain/domain.dart';

abstract interface class TacticChangeSender {
  Future<Result<Tactic>> send(
    Tactic tactic, {
    required TacticStatus from,
    required DateTime version,
    required String idempotencyKey,
  });
}
