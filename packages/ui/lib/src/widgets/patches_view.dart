import 'package:domain/domain.dart';
import 'package:flutter/material.dart';

import '../text/serbian.dart';
import 'state_views.dart';
import 'tile_section.dart';

class PatchesView extends StatelessWidget {
  const PatchesView({super.key, required this.patches});

  final List<Patch> patches;

  @override
  Widget build(BuildContext context) {
    if (patches.isEmpty) return const EmptyView(title: 'Još nema patcheva ovog seta.');
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        for (final patch in patches)
          TileSection(
            label: 'Patch ${patch.id.value}',
            columns: 1,
            highlighted: patch == patches.first,
            children: [_PatchChanges(patch: patch)],
          ),
      ],
    );
  }
}

class _PatchChanges extends StatelessWidget {
  const _PatchChanges({required this.patch});

  final Patch patch;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final heading = theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Text(formatDate(patch.releasedOn), style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
        Text('Tier lista', style: heading),
        if (patch.moves.isEmpty) const Text('Bez promena na tier listi.'),
        for (final move in patch.moves)
          Row(
            children: [
              Expanded(child: Text(move.title)),
              Text(
                '${move.from?.label ?? 'Novo'} → ${move.to?.label ?? 'Van liste'}',
                style: TextStyle(color: scheme.primary, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        if (patch.notes.isNotEmpty) Text('Izmene u igri', style: heading),
        for (final note in patch.notes)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              switch (note.change) {
                NoteChange.buff => Icon(
                  Icons.arrow_upward,
                  size: 18,
                  color: scheme.tertiary,
                  semanticLabel: 'Pojačano',
                ),
                NoteChange.nerf => Icon(
                  Icons.arrow_downward,
                  size: 18,
                  color: scheme.error,
                  semanticLabel: 'Oslabljeno',
                ),
                NoteChange.adjust => Icon(
                  Icons.swap_vert,
                  size: 18,
                  color: scheme.onSurfaceVariant,
                  semanticLabel: 'Izmenjeno',
                ),
              },
              Expanded(child: Text(note.text)),
            ],
          ),
      ],
    );
  }
}
