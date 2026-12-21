import 'package:blocs/blocs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ui/ui.dart';

import 'sign_in_screen.dart';

class PatchesScreen extends StatelessWidget {
  const PatchesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('PATCHEVI')),
      body: BlocBuilder<TacticsBloc, TacticsState>(
        builder: (context, state) => switch (state) {
          TacticsLoaded(:final patches) || TacticsEmpty(:final patches) => PatchesView(patches: patches),
          TacticsFailure(:final cause) => FailureView(cause: cause, onRetry: () => retryTactics(context)),
          TacticsLoading() => const LoadingView(),
        },
      ),
      bottomNavigationBar: const SafeArea(child: FreshnessBar()),
    );
  }
}
