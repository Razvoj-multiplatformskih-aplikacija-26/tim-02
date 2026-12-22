import 'package:api_contract/api_contract.dart';
import 'package:domain/domain.dart';

import 'values.dart';

extension PatchMapping on Patch {
  PatchDto toDto() => PatchDto(
    id: id.value,
    releasedOn: releasedOn,
    notes: [for (final note in notes) note.toDto()],
    moves: [
      for (final move in moves)
        TierMoveDto(tacticId: move.tactic.value, title: move.title, from: move.from?.name, to: move.to?.name),
    ],
  );
}

extension PatchNoteMapping on PatchNote {
  PatchNoteDto toDto() => PatchNoteDto(change: change.name, text: text);
}

extension PatchNoteDtoMapping on PatchNoteDto {
  PatchNote toDomain() => PatchNote(change: byName(NoteChange.values, change), text: text);
}

extension PatchDtoMapping on PatchDto {
  Patch toDomain() => Patch(
    id: PatchId(id),
    releasedOn: releasedOn,
    notes: [for (final note in notes) note.toDomain()],
    moves: [
      for (final move in moves)
        TierMove(tactic: TacticId(move.tacticId), title: move.title, from: _tier(move.from), to: _tier(move.to)),
    ],
  );
}

Tier? _tier(String? name) => name == null ? null : byName(Tier.values, name);
