import 'package:blocs/blocs.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:ui/ui.dart';
import 'package:use_cases/use_cases.dart';

import '../dependencies.dart';

class SignInScreen extends StatelessWidget {
  const SignInScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.read<SessionBloc>();
    return BlocConsumer<SessionBloc, SessionState>(
      listenWhen: (previous, current) => current is SignedIn,
      listener: (context, state) => context.pop(),
      builder: (context, state) => LoginScreen(
        appBar: AppBar(),
        logIn: context.read<AppDependencies>().logIn,
        reason: switch (state) {
          SignedOut(:final reason) => reason,
          _ => null,
        },
        roleNotAllowedMessage: 'Mobilna aplikacija je za korisnike i kreatore.',
        onSignedIn: (user) => session.add(SessionStarted(user)),
      ),
    );
  }
}

class AccountButton extends StatelessWidget {
  const AccountButton({super.key});

  @override
  Widget build(BuildContext context) {
    return switch (context.watch<SessionBloc>().state) {
      SignedIn(:final user) => AccountMenu(user: user, onLogOut: () => _logOut(context, user)),
      SignedOut() => TextButton(onPressed: () => signIn(context), child: const Text('Prijavi se')),
      SessionUnknown() => const SizedBox.shrink(),
    };
  }
}

Future<void> _logOut(BuildContext context, User user) async {
  final session = context.read<SessionBloc>();
  final state = context.read<TacticsBloc>().state;
  final failure = switch (state) {
    TacticsLoaded(:final refreshFailure) || TacticsEmpty(:final refreshFailure) => refreshFailure,
    TacticsFailure(:final cause) => cause,
    TacticsLoading() => null,
  };
  final offline = failure is RepositoryException && failure.failure == RepositoryFailure.unreachable;
  final waiting = state is TacticsLoaded && state.pending.isNotEmpty;
  if ((offline || waiting) && !await confirmLogOut(context, user, offline: offline, waiting: waiting)) return;
  session.add(const SessionLogOutRequested());
}

void retryTactics(BuildContext context) {
  final session = context.read<SessionBloc>();
  if (session.state case SignedOut(reason: SignOutReason.unreachable)) {
    session.add(const SessionRestoreRequested());
  } else {
    context.read<TacticsBloc>().add(const TacticsRequested());
  }
}

Future<void> signIn(BuildContext context) async {
  final router = GoRouter.of(context);
  final session = context.read<SessionBloc>();
  await router.push('/login');
  if (session.state is SignedIn) router.go('/');
}
