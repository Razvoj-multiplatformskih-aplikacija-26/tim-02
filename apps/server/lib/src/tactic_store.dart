import 'dart:convert';

import 'package:api_contract/api_contract.dart';
import 'package:api_mapping/api_mapping.dart';
import 'package:domain/domain.dart';
import 'package:postgres/postgres.dart';

const _select = '''
  SELECT t.id, t.author_id, u.name, t.title, t.description, c.id, c.name, c.cost, t.set_id,
         t.status, t.status_at, t.hidden_reason, t.hidden_by, t.updated_at, t.variants
  FROM tactics t
  JOIN users u ON u.id = t.author_id
  JOIN champions c ON c.id = t.carry_id
''';

final class TacticStore {
  const TacticStore(this._database);

  final Session _database;

  Future<bool> isEmpty() async {
    final rows = await _database.execute('SELECT count(*) FROM users');
    return rows.single[0] == 0;
  }

  Future<Catalog> catalog({SetId? set}) async {
    final chosen = set ?? (await tierList()).patch.set;
    final champions = await _database.execute(
      Sql.named('SELECT id, name, cost FROM champions WHERE set_id = @set ORDER BY name'),
      parameters: {'set': chosen.value},
    );
    final items = await _database.execute(
      Sql.named('SELECT id, name FROM items WHERE set_id = @set ORDER BY name'),
      parameters: {'set': chosen.value},
    );
    return Catalog(
      set: chosen,
      champions: [
        for (final [id, name, cost] in champions)
          Champion(id: ChampionId(id! as String), name: name! as String, cost: cost! as int),
      ],
      items: [for (final [id, name] in items) Item(id: ItemId(id! as String), name: name! as String)],
    );
  }

  Future<List<Tactic>> tactics() async {
    final rows = await _database.execute('$_select ORDER BY t.updated_at DESC');
    return [for (final row in rows) _tactic(row)];
  }

  Future<Tactic?> tactic(TacticId id) async {
    final rows = await _database.execute(Sql.named('$_select WHERE t.id = @id'), parameters: {'id': id.value});
    return rows.isEmpty ? null : _tactic(rows.single);
  }

  Future<TacticId> insert(Tactic tactic, {bool newId = false}) async {
    final rows = await _database.execute(
      Sql.named('''
        INSERT INTO tactics
          (id, author_id, title, description, carry_id, set_id, status, status_at, hidden_reason, hidden_by, updated_at,
           variants)
        VALUES
          (COALESCE(@id::text, 't-' || gen_random_uuid()), @author, @title, @description, @carry, @set, @status,
           @statusAt, @reason, @hiddenBy, @updatedAt, @variants::jsonb)
        RETURNING id
      '''),
      parameters: {
        ..._columns(tactic),
        'id': newId ? null : tactic.id.value,
        'author': tactic.authorId.value,
        'carry': tactic.carry.id.value,
        'set': tactic.set.value,
      },
    );
    return TacticId(rows.single[0]! as String);
  }

  Future<bool> update(Tactic tactic, {required TacticStatus from, required DateTime version}) async {
    final result = await _database.execute(
      Sql.named('''
        UPDATE tactics
        SET title = @title, description = @description, status = @status, status_at = @statusAt,
            hidden_reason = @reason, hidden_by = @hiddenBy, updated_at = @updatedAt, variants = @variants::jsonb
        WHERE id = @id AND status = @from AND updated_at = @version
      '''),
      parameters: {..._columns(tactic), 'id': tactic.id.value, 'from': from.toDto().kind, 'version': version},
    );
    return result.affectedRows == 1;
  }

  Future<bool> deleteDraft(TacticId id) async {
    final result = await _database.execute(
      Sql.named("DELETE FROM tactics WHERE id = @id AND status = 'draft'"),
      parameters: {'id': id.value},
    );
    return result.affectedRows == 1;
  }

  Future<TierList> tierList({bool locked = false}) async {
    final current = await _database.execute('SELECT id FROM patches WHERE is_current${locked ? ' FOR UPDATE' : ''}');
    if (current.isEmpty) return tierList(locked: locked);
    final patch = current.single[0]! as String;
    final rows = await _database.execute(
      Sql.named('SELECT tactic_id, tier FROM tier_placements WHERE patch_id = @patch ORDER BY position'),
      parameters: {'patch': patch},
    );
    return TierListDto(
      patch: patch,
      placements: [
        for (final [tactic, tier] in rows) TierPlacementDto(tacticId: tactic! as String, tier: tier! as String),
      ],
    ).toDomain();
  }

  Future<List<Patch>> patches() async {
    final current = (await tierList()).patch;
    final patches = await _database.execute(
      'SELECT id, released_on, notes FROM patches ORDER BY released_on DESC, id DESC',
    );
    final moves = await _database.execute('''
      SELECT m.patch_id, m.tactic_id, t.title, m.from_tier, m.to_tier
      FROM tier_moves m
      JOIN tactics t ON t.id = m.tactic_id
      ORDER BY m.moved_at DESC
    ''');
    return [
      for (final [id, releasedOn, notes] in patches)
        if (PatchId(id! as String).set == current.set)
          PatchDto(
            id: id as String,
            releasedOn: releasedOn! as DateTime,
            notes: [for (final note in notes! as List<Object?>) PatchNoteDto.fromJson(note! as Map<String, Object?>)],
            moves: [
              for (final [patch, tactic, title, from, to] in moves)
                if (patch == id)
                  TierMoveDto(
                    tacticId: tactic! as String,
                    title: title! as String,
                    from: from as String?,
                    to: to as String?,
                  ),
            ],
          ).toDomain(),
    ];
  }

  Future<void> insertPatch(Patch patch, {required bool current}) async {
    await _database.execute(
      Sql.named(
        'INSERT INTO patches (id, is_current, released_on, notes) VALUES (@id, @current, @releasedOn::date, @notes::jsonb)',
      ),
      parameters: {
        'id': patch.id.value,
        'current': current,
        'releasedOn': patch.releasedOn,
        'notes': jsonEncode([for (final note in patch.notes) note.toDto().toJson()]),
      },
    );
  }

  Future<void> startPatch(Patch patch, TierList tierList) async {
    await _database.execute('DELETE FROM tier_placements');
    await _database.execute('UPDATE patches SET is_current = false WHERE is_current');
    await _database.execute(
      Sql.named("DELETE FROM patches WHERE split_part(id, '.', 1) <> @set"),
      parameters: {'set': patch.id.set.value},
    );
    await insertPatch(patch, current: true);
    await replacePlacements(tierList);
  }

  Future<void> recordMove(PatchId patch, TacticId tactic, {required Tier? from, required Tier? to}) async {
    final key = {'patch': patch.value, 'tactic': tactic.value};
    await _database.execute(
      Sql.named('''
        INSERT INTO tier_moves (patch_id, tactic_id, from_tier, to_tier, moved_at)
        VALUES (@patch, @tactic, @from, @to, now())
        ON CONFLICT (patch_id, tactic_id) DO UPDATE SET to_tier = EXCLUDED.to_tier, moved_at = EXCLUDED.moved_at
      '''),
      parameters: {...key, 'from': from?.name, 'to': to?.name},
    );
    await _database.execute(
      Sql.named(
        'DELETE FROM tier_moves WHERE patch_id = @patch AND tactic_id = @tactic AND from_tier IS NOT DISTINCT FROM to_tier',
      ),
      parameters: key,
    );
  }

  Future<void> replacePlacements(TierList tierList) async {
    await _database.execute(
      Sql.named('DELETE FROM tier_placements WHERE patch_id = @patch'),
      parameters: {'patch': tierList.patch.value},
    );
    for (final (position, placement) in tierList.toDto().placements.indexed) {
      await _database.execute(
        Sql.named(
          'INSERT INTO tier_placements (patch_id, tactic_id, tier, position) VALUES (@patch, @tactic, @tier, @position)',
        ),
        parameters: {
          'patch': tierList.patch.value,
          'tactic': placement.tacticId,
          'tier': placement.tier,
          'position': position,
        },
      );
    }
  }
}

Map<String, Object?> _columns(Tactic tactic) {
  final dto = tactic.toDto();
  return {
    'title': dto.title,
    'description': dto.description,
    'status': dto.status.kind,
    'statusAt': dto.status.at,
    'reason': dto.status.reason,
    'hiddenBy': dto.status.by,
    'updatedAt': dto.updatedAt,
    'variants': jsonEncode([for (final variant in dto.variants) variant.toJson()]),
  };
}

Tactic _tactic(ResultRow row) {
  final [
    id,
    authorId,
    authorName,
    title,
    description,
    carryId,
    carryName,
    carryCost,
    set,
    status,
    statusAt,
    reason,
    hiddenBy,
    updatedAt,
    variants,
  ] = row;
  return TacticDto(
    id: id! as String,
    authorId: authorId! as String,
    authorName: authorName! as String,
    title: title! as String,
    description: description! as String,
    carry: ChampionDto(id: carryId! as String, name: carryName! as String, cost: carryCost! as int),
    set: set! as String,
    status: TacticStatusDto(
      kind: status! as String,
      at: statusAt as DateTime?,
      reason: reason as String?,
      by: hiddenBy as String?,
    ),
    updatedAt: updatedAt! as DateTime,
    variants: [
      for (final variant in variants! as List<Object?>) TacticVariantDto.fromJson(variant! as Map<String, Object?>),
    ],
  ).toDomain();
}
