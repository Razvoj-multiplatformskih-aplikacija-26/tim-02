import 'package:domain/domain.dart';

abstract interface class TacticsFeed {
  Stream<TacticsSnapshot?> watch();

  Future<void> refresh();

  Future<void> acknowledge(String changeKey);
}

final class TacticsSnapshot {
  const TacticsSnapshot({
    required this.tactics,
    required this.tierList,
    required this.refreshedAt,
    this.patches = const [],
    this.pending = const {},
    this.rejections = const [],
  });

  final List<Tactic> tactics;
  final TierList tierList;
  final DateTime refreshedAt;
  final List<Patch> patches;
  final Set<TacticId> pending;
  final List<RejectedChange> rejections;
}

final class RejectedChange {
  const RejectedChange({required this.key, required this.intended, required this.reason});

  final String key;
  final Tactic intended;
  final DomainError? reason;

  @override
  bool operator ==(Object other) => other is RejectedChange && other.key == key && other.reason == reason;

  @override
  int get hashCode => Object.hash(key, reason);

  @override
  String toString() => 'RejectedChange($key, ${intended.id.value}, $reason)';
}
