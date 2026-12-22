import 'package:api_contract/api_contract.dart';
import 'package:api_mapping/api_mapping.dart';
import 'package:domain/domain.dart';
import 'package:use_cases/use_cases.dart';

import 'api_client.dart';

final class HttpTacticRepository implements TacticRepository, TacticChangeSender {
  const HttpTacticRepository(this._api);

  final ApiClient _api;

  @override
  Future<List<Tactic>> all() async {
    final answer = await _api.get(ApiPaths.tactics);
    return accepted(answer, (json) => [for (final item in objects(json)) _tactic(item)]);
  }

  @override
  Future<TierList> currentTierList() async => accepted(await _api.get(ApiPaths.tierList), _tierList);

  @override
  Future<List<Patch>> patches() async => accepted(
    await _api.get(ApiPaths.patches),
    (json) => [for (final patch in objects(json)) PatchDto.fromJson(patch).toDomain()],
  );

  @override
  Future<Tactic?> find(TacticId id) async {
    final answer = await _api.get(ApiPaths.tactic(id.value));
    if (answer case ApiRejected(error: NotFound())) return null;
    return accepted(answer, _tactic);
  }

  @override
  Future<Result<Tactic>> create(Tactic draft) async {
    final body = NewTacticDto(title: draft.title, variants: [for (final variant in draft.variants) variant.toDto()]);
    return resultOf(await _api.post(ApiPaths.tactics, body: body.toJson()), _tactic);
  }

  @override
  Future<Result<Tactic>> save(Tactic tactic, {required TacticStatus from, required DateTime version}) async =>
      resultOf(await _change(tactic, from: from, version: version), _tactic);

  @override
  Future<Result<Tactic>> send(
    Tactic tactic, {
    required TacticStatus from,
    required DateTime version,
    required String idempotencyKey,
  }) async {
    final headers = {ApiHeaders.idempotencyKey: idempotencyKey};
    return resultOf(await _change(tactic, from: from, version: version, headers: headers), _tactic);
  }

  Future<ApiAnswer> _change(
    Tactic tactic, {
    required TacticStatus from,
    required DateTime version,
    Map<String, String> headers = const {},
  }) {
    final id = tactic.id.value;
    final change = StatusChangeDto(from: from.kind.name).toJson();
    return switch ((from, tactic.status)) {
      _ when from.kind == tactic.status.kind => _api.put(
        ApiPaths.tactic(id),
        body: _changes(tactic, version).toJson(),
        headers: headers,
      ),
      (Hidden(), Published()) => _api.post(ApiPaths.restoration(id), body: change, headers: headers),
      (_, Published()) => _api.post(ApiPaths.publication(id), body: change, headers: headers),
      (_, Hidden(:final reason)) => _api.post(
        ApiPaths.hiding(id),
        body: HideDto(reason: reason.text, from: from.kind.name).toJson(),
        headers: headers,
      ),
      (_, Archived()) => _api.post(ApiPaths.archive(id), body: change, headers: headers),
      (_, Draft()) => throw ArgumentError.value(tactic, 'tactic', 'A tactic never goes back to a draft'),
    };
  }

  @override
  Future<Result<TacticId>> delete(TacticId id) async =>
      resultOf(await _api.delete(ApiPaths.tactic(id.value)), (_) => id);

  @override
  Future<Result<TierList>> place(Tactic tactic, Tier? tier, {required User by}) async {
    final body = TierChangeDto(tier: tier?.name);
    return resultOf(await _api.put(ApiPaths.tierPlacement(tactic.id.value), body: body.toJson()), _tierList);
  }

  @override
  Future<Result<TierList>> release(Patch patch, {required User by}) async {
    final body = NewPatchDto(id: patch.id.value, notes: [for (final note in patch.notes) note.toDto()]);
    return resultOf(await _api.post(ApiPaths.patches, body: body.toJson()), _tierList);
  }

  TacticChangesDto _changes(Tactic tactic, DateTime basedOn) => TacticChangesDto(
    title: tactic.title,
    description: tactic.description,
    variants: [for (final variant in tactic.variants) variant.toDto()],
    basedOn: basedOn,
  );

  Tactic _tactic(Object? json) => TacticDto.fromJson(object(json)).toDomain();

  TierList _tierList(Object? json) => TierListDto.fromJson(object(json)).toDomain();
}
