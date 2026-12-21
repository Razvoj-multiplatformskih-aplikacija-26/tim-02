import 'package:api_contract/api_contract.dart';
import 'package:domain/domain.dart';

import 'values.dart';

extension PatchMapping on Patch {
  PatchDto toDto() => PatchDto(
    id: id.value,
    releasedOn: releasedOn,
    notes: [for (final note in notes) PatchNoteDto(change: note.change.name, text: note.text)],
    moves: [
      for (final move in moves)
        TierMoveDto(tacticId: move.tactic.value, title: move.title, from: move.from?.name, to: move.to?.name),
    ],
  );
}

extension PatchDtoMapping on PatchDto {
  Patch toDomain() => Patch(
    id: PatchId(id),
    releasedOn: releasedOn,
    notes: [for (final note in notes) PatchNote(change: byName(NoteChange.values, note.change), text: note.text)],
    moves: [
      for (final move in moves)
        TierMove(tactic: TacticId(move.tacticId), title: move.title, from: _tier(move.from), to: _tier(move.to)),
    ],
  );
}

Tier? _tier(String? name) => name == null ? null : byName(Tier.values, name);
