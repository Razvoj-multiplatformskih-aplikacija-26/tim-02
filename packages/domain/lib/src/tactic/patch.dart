import 'package:equatable/equatable.dart';

import '../identifiers.dart';
import 'tier_list.dart';

enum NoteChange { buff, nerf, adjust }

final class PatchNote extends Equatable {
  const PatchNote({required this.change, required this.text});

  final NoteChange change;
  final String text;

  @override
  List<Object?> get props => [change, text];
}

List<PatchNote> patchNotes(String text) => [
  for (final line in text.split('\n').map((line) => line.trim()))
    if (line.isNotEmpty)
      switch (line[0]) {
        '+' => PatchNote(change: NoteChange.buff, text: line.substring(1).trim()),
        '-' => PatchNote(change: NoteChange.nerf, text: line.substring(1).trim()),
        _ => PatchNote(change: NoteChange.adjust, text: line),
      },
];

final class TierMove extends Equatable {
  const TierMove({required this.tactic, required this.title, required this.from, required this.to});

  final TacticId tactic;
  final String title;
  final Tier? from;
  final Tier? to;

  @override
  List<Object?> get props => [tactic, title, from, to];
}

final class Patch extends Equatable {
  const Patch({required this.id, required this.releasedOn, this.notes = const [], this.moves = const []});

  final PatchId id;
  final DateTime releasedOn;
  final List<PatchNote> notes;
  final List<TierMove> moves;

  @override
  List<Object?> get props => [id, releasedOn, notes, moves];
}
