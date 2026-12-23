import 'package:domain/domain.dart';
import 'package:flutter/material.dart';

import '../text/serbian.dart';

class AccountMenu extends StatelessWidget {
  const AccountMenu({super.key, required this.user, required this.onLogOut});

  final User user;
  final VoidCallback onLogOut;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PopupMenuButton<void>(
      tooltip: user.name,
      itemBuilder: (context) => [
        PopupMenuItem(
          enabled: false,
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(user.name, style: theme.textTheme.titleSmall),
            subtitle: Text(user.role.label),
          ),
        ),
        const PopupMenuDivider(),
        PopupMenuItem(
          onTap: onLogOut,
          child: const ListTile(contentPadding: EdgeInsets.zero, leading: Icon(Icons.logout), title: Text('Odjavi se')),
        ),
      ],
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: CircleAvatar(
          radius: 16,
          backgroundColor: theme.colorScheme.primaryContainer,
          foregroundColor: theme.colorScheme.onPrimaryContainer,
          child: Text(user.name.characters.first.toUpperCase(), style: theme.textTheme.labelLarge),
        ),
      ),
    );
  }
}

Future<bool> confirmLogOut(BuildContext context, User user, {required bool offline, required bool waiting}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog.adaptive(
      title: Text(offline ? 'Odjaviti se bez veze sa serverom?' : 'Odjaviti se?'),
      content: Text(
        [
          if (offline) ...[
            'Prijava traži vezu sa serverom, pa se do povratka veze na ovom telefonu niko ne može prijaviti.',
            'Odjava briše kompozicije sačuvane na telefonu.',
          ],
          if (waiting)
            'Imate izmene koje čekaju slanje. Ostaju na telefonu i šalju se kada se ponovo prijavite kao ${user.name}.',
        ].join(' '),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Odustani')),
        FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Odjavi se')),
      ],
    ),
  );
  return confirmed ?? false;
}
