import 'dart:async';

import 'clock.dart';
import 'ports/tactic_repository.dart';
import 'ports/tactics_feed.dart';

final class OnlineTacticsFeed implements TacticsFeed {
  OnlineTacticsFeed({required this.tactics, required this.clock});

  final TacticRepository tactics;
  final Clock clock;
  final _snapshots = StreamController<TacticsSnapshot>.broadcast();

  @override
  Stream<TacticsSnapshot?> watch() => _snapshots.stream;

  @override
  Future<void> refresh() async {
    final all = await tactics.all();
    final tierList = await tactics.currentTierList();
    final patches = await tactics.patches();
    _snapshots.add(TacticsSnapshot(tactics: all, tierList: tierList, patches: patches, refreshedAt: clock.now()));
  }

  @override
  Future<void> acknowledge(String changeKey) async {}
}
