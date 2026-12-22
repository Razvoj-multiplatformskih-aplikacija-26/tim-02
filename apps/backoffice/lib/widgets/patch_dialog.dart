import 'package:blocs/blocs.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ui/ui.dart';

Future<void> startNewPatch(BuildContext context, TierList tierList, User user) async {
  final bloc = context.read<TacticsBloc>();
  final patch = await showDialog<(PatchId, String)>(
    context: context,
    builder: (context) => _PatchDialog(tierList: tierList, user: user),
  );
  if (patch case (final id, final notes)) bloc.add(PatchStartRequested(id, patchNotes(notes)));
}

class _PatchDialog extends StatefulWidget {
  const _PatchDialog({required this.tierList, required this.user});

  final TierList tierList;
  final User user;

  @override
  State<_PatchDialog> createState() => _PatchDialogState();
}

class _PatchDialogState extends State<_PatchDialog> {
  final _id = TextEditingController();
  final _notes = TextEditingController();

  @override
  void dispose() {
    _id.dispose();
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: _id,
      builder: (context, value, child) {
        final id = PatchId(value.text.trim());
        final started = startPatch(widget.tierList, id, by: widget.user);
        void submit() => Navigator.pop(context, (id, _notes.text));
        return AlertDialog(
          title: const Text('Novi patch'),
          content: SizedBox(
            width: 480,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Trenutni patch je ${widget.tierList.patch.value}. U istom setu tier lista ostaje, '
                  'a novi set počinje sa praznom listom i bez starih patcheva.',
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _id,
                  autofocus: true,
                  decoration: InputDecoration(
                    labelText: 'Patch',
                    hintText: '19.3 ili 20.1',
                    errorText: value.text.isEmpty ? null : started.errorOrNull?.message,
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _notes,
                  minLines: 4,
                  maxLines: 8,
                  decoration: const InputDecoration(
                    labelText: 'Izmene',
                    helperText: 'Jedna po redu: + pojačanje, - slabljenje',
                    alignLabelWithHint: true,
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Odustani')),
            FilledButton(onPressed: started.isSuccess ? submit : null, child: const Text('Pokreni')),
          ],
        );
      },
    );
  }
}
