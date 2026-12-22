import 'package:demo_data/demo_data.dart';
import 'package:domain/domain.dart';
import 'package:use_cases/use_cases.dart';

final class FakeTactics implements TacticRepository, CatalogRepository {
  FakeTactics({required Clock clock, this.latency = const Duration(milliseconds: 700)})
    : _tactics = seedTactics(clock.now());

  final Duration latency;
  final List<Tactic> _tactics;
  TierList _tierList = seedTierList;
  List<Patch> _patches = seedPatches;
  int failingRequests = 0;
  int emptyResponses = 0;

  Future<void> _roundTrip() async {
    await Future<void>.delayed(latency);
    if (failingRequests > 0) {
      failingRequests--;
      throw const RepositoryException('Simulated outage');
    }
  }

  @override
  Future<List<Tactic>> all() async {
    await _roundTrip();
    if (emptyResponses > 0) {
      emptyResponses--;
      return const [];
    }
    return List.of(_tactics);
  }

  @override
  Future<TierList> currentTierList() async {
    await _roundTrip();
    return _tierList;
  }

  @override
  Future<List<Patch>> patches() async {
    await _roundTrip();
    return _patches;
  }

  @override
  Future<Tactic?> find(TacticId id) async {
    await _roundTrip();
    return _tactics.where((t) => t.id == id).firstOrNull;
  }

  @override
  Future<Result<Tactic>> create(Tactic draft) async {
    await _roundTrip();
    _tactics.insert(0, draft);
    return Success(draft);
  }

  @override
  Future<Result<Tactic>> save(Tactic tactic, {required TacticStatus from, required DateTime version}) async {
    await _roundTrip();
    final index = _tactics.indexWhere((t) => t.id == tactic.id);
    if (index < 0) return const Failure(NotFound());
    final stored = _tactics[index];
    if (stored.status != from) return Failure(InvalidTransition(from: stored.status, to: tactic.status));
    if (from.kind == tactic.status.kind && stored.updatedAt != version) return const Failure(EditedMeanwhile());
    _tactics[index] = tactic;
    return Success(tactic);
  }

  @override
  Future<Result<TacticId>> delete(TacticId id) async {
    await _roundTrip();
    final index = _tactics.indexWhere((t) => t.id == id);
    if (index < 0) return const Failure(NotFound());
    if (_tactics[index].status is! Draft) return const Failure(NotAllowed());
    _tactics.removeAt(index);
    return Success(id);
  }

  @override
  Future<Result<TierList>> place(Tactic tactic, Tier? tier, {required User by}) async {
    await _roundTrip();
    final stored = _tactics.where((t) => t.id == tactic.id).firstOrNull;
    if (stored == null) return const Failure(NotFound());
    final placed = placeTactic(_tierList, stored, tier: tier, tactics: _tactics, by: by);
    if (placed case Success(:final value)) _tierList = value;
    return placed;
  }

  @override
  Future<Result<TierList>> release(Patch patch, {required User by}) async {
    await _roundTrip();
    final started = startPatch(_tierList, patch.id, by: by);
    if (started case Success(:final value)) {
      _patches = [patch, if (patch.id.set == _tierList.patch.set) ..._patches];
      _tierList = value;
    }
    return started;
  }

  @override
  Future<Catalog> catalog({SetId? set}) async {
    await _roundTrip();
    final wanted = set ?? _tierList.patch.set;
    return seedCatalogs.firstWhere(
      (catalog) => catalog.set == wanted,
      orElse: () => Catalog(set: wanted, champions: const [], items: const []),
    );
  }
}
