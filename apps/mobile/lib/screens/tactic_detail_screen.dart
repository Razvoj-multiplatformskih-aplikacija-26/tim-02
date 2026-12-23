import 'package:blocs/blocs.dart';
import 'package:domain/domain.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:ui/ui.dart';

import '../dependencies.dart';
import 'debug_menu.dart';
import 'sign_in_screen.dart';

class TacticDetailScreen extends StatelessWidget {
  const TacticDetailScreen({super.key, required this.id, required this.variant, required this.early});

  static String pathFor(TacticId id, {int variant = 0, bool early = false}) {
    final query = {if (variant > 0) 'variant': '$variant', if (early) 'early': '1'};
    return Uri(path: '/tactics/${id.value}', queryParameters: query.isEmpty ? null : query).toString();
  }

  final TacticId id;
  final int variant;
  final bool early;

  void _showNotice(BuildContext context, TacticsNotice notice) {
    final message = switch (notice) {
      TacticChanged(action: TacticAction.archive) when context.read<AppDependencies>().queuesChanges =>
        'Arhiviranje je sačuvano na telefonu i šalje se na server.',
      TacticChanged(:final action) => action.doneMessage,
      TacticRejected(:final error) => error.message,
      TacticPlaced(:final tier) => tierChangedMessage(tier),
      PatchStarted(:final patch) => patchStartedMessage(patch),
      TacticRequestFailed(:final cause) => 'Izmena nije sačuvana. ${failureMessage(cause)}',
    };
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    context.read<TacticsBloc>().add(const TacticsNoticeAcknowledged());
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<TacticsBloc, TacticsState>(
      listenWhen: (previous, current) => current is TacticsLoaded && current.notice != null,
      listener: (context, state) => _showNotice(context, (state as TacticsLoaded).notice!),
      builder: (context, state) => Scaffold(
        appBar: AppBar(actions: const [_KeepScreenOnButton(), if (kDebugMode) DebugMenu(reloads: false)]),
        body: switch (state) {
          TacticsLoading() => const LoadingView(),
          TacticsFailure(:final cause) => FailureView(cause: cause, onRetry: () => retryTactics(context)),
          TacticsEmpty() => const EmptyView(title: 'Taktika nije pronađena.'),
          TacticsLoaded() => switch (state.tactic(id)) {
            null => const EmptyView(title: 'Taktika nije pronađena.'),
            final tactic => TacticDetails(
              tactic: tactic,
              tier: state.tierList.tierOf(tactic),
              variant: variant,
              early: early,
              pending: state.pending.contains(tactic.id),
              onVariantSelected: (index) => context.replace(pathFor(id, variant: index, early: early)),
              onEarlySelected: (value) => context.replace(pathFor(id, variant: variant, early: value)),
            ),
          },
        },
        bottomNavigationBar: switch (state) {
          TacticsLoaded() => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const RejectedChanges(),
              const FreshnessBar(),
              switch (_action(context, state)) {
                final action? => SafeArea(minimum: const EdgeInsets.fromLTRB(16, 12, 16, 16), child: action),
                null => const SafeArea(child: SizedBox.shrink()),
              },
            ],
          ),
          _ => null,
        },
      ),
    );
  }

  Widget? _action(BuildContext context, TacticsLoaded state) {
    final tactic = state.tactic(id);
    if (tactic == null) return null;
    if (state.actionsFor(id).contains(TacticAction.archive)) {
      return state.inFlightId == id
          ? OutlinedButton.icon(
              onPressed: null,
              icon: const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2.5)),
              label: const Text('Arhiviranje…'),
            )
          : OutlinedButton.icon(
              onPressed: state.isBusy ? null : () => _confirmArchive(context, tactic),
              icon: const Icon(Icons.archive_outlined),
              label: Text(TacticAction.archive.label),
            );
    } else if (tactic.authorId != state.user?.id && tactic.status is Published && tactic.variants.isNotEmpty) {
      final query = {'from': id.value, if (variant > 0) 'variant': '$variant'};
      return FilledButton.tonalIcon(
        onPressed: () => _saveAsDraft(context, tactic, Uri(path: '/drafts/new', queryParameters: query).toString()),
        icon: const Icon(Icons.bookmark_add_outlined),
        label: const Text('Sačuvaj kao nacrt'),
      );
    }
    return null;
  }
}

class _KeepScreenOnButton extends StatelessWidget {
  const _KeepScreenOnButton();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ScreenAwakeBloc>().state;
    return IconButton(
      isSelected: state.on,
      tooltip: state.on ? 'Pusti ekran da se ugasi' : 'Drži ekran uključen',
      icon: const Icon(Icons.light_mode_outlined),
      selectedIcon: const Icon(Icons.light_mode),
      onPressed: state.available
          ? () => context.read<ScreenAwakeBloc>().add(const ScreenAwakeToggled())
          : () =>
                ScaffoldMessenger.of(context)
                    .showSnackBar(const SnackBar(content: Text('Ovaj uređaj ne može da drži ekran uključen.'))),
    );
  }
}

Future<void> _confirmArchive(BuildContext context, Tactic tactic) async {
  final bloc = context.read<TacticsBloc>();
  if (await confirmArchive(context, tactic)) bloc.add(TacticActionRequested(tactic.id, TacticAction.archive));
}

Future<void> _saveAsDraft(BuildContext context, Tactic tactic, String path) async {
  final session = context.read<SessionBloc>();
  final tactics = context.read<TacticsBloc>();
  if (session.state is! SignedIn) {
    await context.push('/login');
    if (!context.mounted) return;
  }
  if (session.state case SignedIn(:final user) when user.id != tactic.authorId) {
    if (tactics.state is TacticsLoading) await tactics.stream.firstWhere((state) => state is! TacticsLoading);
    if (context.mounted) await context.push(path);
  }
}
