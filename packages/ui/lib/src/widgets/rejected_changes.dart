import 'package:blocs/blocs.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:use_cases/use_cases.dart';

import '../text/domain_errors.dart';

class RejectedChanges extends StatelessWidget {
  const RejectedChanges({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return BlocBuilder<TacticsBloc, TacticsState>(
      builder: (context, state) {
        final rejections = state is TacticsLoaded ? state.rejections : const <RejectedChange>[];
        if (rejections.isEmpty) return const SizedBox.shrink();
        return Semantics(
          liveRegion: true,
          container: true,
          child: Material(
            color: scheme.errorContainer,
            child: Column(
              children: [
                for (final change in rejections)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 6, 8, 6),
                    child: Row(
                      children: [
                        Icon(Icons.error_outline, color: scheme.onErrorContainer),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            rejectionMessage(change),
                            style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onErrorContainer),
                          ),
                        ),
                        TextButton(
                          onPressed: () => context.read<TacticsBloc>().add(TacticRejectionAcknowledged(change.key)),
                          child: const Text('U redu'),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

String rejectionMessage(RejectedChange change) {
  final action = switch (change.intended.status) {
    Archived() => 'arhiviranje',
    Draft() => 'izmenu nacrta',
    _ => 'izmenu',
  };
  final reason = switch (change.reason) {
    InvalidTransition(from: Hidden()) => 'Taktiku je u međuvremenu sakrio administrator.',
    InvalidTransition() => 'Taktika je u međuvremenu promenjena.',
    final error? => error.message,
    null => 'Razlog nije poznat ovoj verziji aplikacije.',
  };
  return 'Server nije prihvatio $action „${change.intended.title}“. $reason Prikazano je stanje sa servera.';
}
