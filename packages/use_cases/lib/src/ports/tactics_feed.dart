import 'package:domain/domain.dart';

abstract interface class TacticsFeed {
  Stream<TacticsSnapshot?> watch();

  Future<void> refresh();
}

final class TacticsSnapshot {
  const TacticsSnapshot({
    required this.tactics,
    required this.tierList,
    required this.refreshedAt,
    this.pending = const {},
  });

  final List<Tactic> tactics;
  final TierList tierList;
  final DateTime refreshedAt;
  final Set<TacticId> pending;
}
