import 'json.dart';

final class PatchNoteDto {
  const PatchNoteDto({required this.change, required this.text});

  final String change;
  final String text;

  Map<String, Object?> toJson() => {'change': change, 'text': text};

  factory PatchNoteDto.fromJson(Map<String, Object?> json) =>
      PatchNoteDto(change: jsonString(json, 'change'), text: jsonString(json, 'text'));
}

final class NewPatchDto {
  const NewPatchDto({required this.id, required this.notes});

  final String id;
  final List<PatchNoteDto> notes;

  Map<String, Object?> toJson() => {
    'id': id,
    'notes': [for (final note in notes) note.toJson()],
  };

  factory NewPatchDto.fromJson(Map<String, Object?> json) => NewPatchDto(
    id: jsonString(json, 'id'),
    notes: [for (final note in jsonObjects(json, 'notes')) PatchNoteDto.fromJson(note)],
  );
}

final class TierMoveDto {
  const TierMoveDto({required this.tacticId, required this.title, required this.from, required this.to});

  final String tacticId;
  final String title;
  final String? from;
  final String? to;

  Map<String, Object?> toJson() => {'tacticId': tacticId, 'title': title, 'from': from, 'to': to};

  factory TierMoveDto.fromJson(Map<String, Object?> json) => TierMoveDto(
    tacticId: jsonString(json, 'tacticId'),
    title: jsonString(json, 'title'),
    from: jsonOptionalString(json, 'from'),
    to: jsonOptionalString(json, 'to'),
  );
}

final class PatchDto {
  const PatchDto({required this.id, required this.releasedOn, required this.notes, required this.moves});

  final String id;
  final DateTime releasedOn;
  final List<PatchNoteDto> notes;
  final List<TierMoveDto> moves;

  Map<String, Object?> toJson() => {
    'id': id,
    'releasedOn': instantToJson(releasedOn),
    'notes': [for (final note in notes) note.toJson()],
    'moves': [for (final move in moves) move.toJson()],
  };

  factory PatchDto.fromJson(Map<String, Object?> json) => PatchDto(
    id: jsonString(json, 'id'),
    releasedOn: jsonInstant(json, 'releasedOn'),
    notes: [for (final note in jsonObjects(json, 'notes')) PatchNoteDto.fromJson(note)],
    moves: [for (final move in jsonObjects(json, 'moves')) TierMoveDto.fromJson(move)],
  );
}
