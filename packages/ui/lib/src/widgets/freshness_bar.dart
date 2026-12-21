import 'package:blocs/blocs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../text/failures.dart';
import '../text/serbian.dart';

class FreshnessBar extends StatelessWidget {
  const FreshnessBar({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return BlocBuilder<TacticsBloc, TacticsState>(
      builder: (context, state) {
        final (refreshedAt, failure) = switch (state) {
          TacticsLoaded(:final refreshedAt, :final refreshFailure) ||
          TacticsEmpty(:final refreshedAt, :final refreshFailure) => (refreshedAt, refreshFailure),
          _ => (null, null),
        };
        if (refreshedAt == null) return const SizedBox.shrink();
        final when = formatDayAndTime(refreshedAt);
        if (failure == null) {
          return ColoredBox(
            color: scheme.surfaceContainerLow,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
              child: Row(
                children: [
                  Icon(Icons.cloud_done_outlined, size: 18, color: scheme.onSurfaceVariant),
                  const SizedBox(width: 12),
                  Text('Osveženo $when', style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
                ],
              ),
            ),
          );
        }
        return Semantics(
          container: true,
          liveRegion: true,
          child: ColoredBox(
            color: scheme.surfaceContainerHighest,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
              child: Row(
                children: [
                  Icon(Icons.cloud_off_outlined, size: 18, color: scheme.error),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      '${failureMessage(failure)} Prikazani su podaci od $when.',
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                  TextButton(
                    onPressed: () => context.read<TacticsBloc>().add(TacticsRefreshed()),
                    child: const Text('Pokušaj ponovo'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
