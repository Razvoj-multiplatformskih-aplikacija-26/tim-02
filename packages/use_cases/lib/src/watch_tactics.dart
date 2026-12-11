import 'ports/tactics_feed.dart';

final class WatchTactics {
  const WatchTactics({required this.feed});

  final TacticsFeed feed;

  Stream<TacticsSnapshot?> call() => feed.watch();
}

final class RefreshTactics {
  const RefreshTactics({required this.feed});

  final TacticsFeed feed;

  Future<void> call() => feed.refresh();
}
