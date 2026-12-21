import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:ui/ui.dart';

void main() {
  setUpAll(() => initializeDateFormatting(serbianLatin));

  testWidgets('shows each patch newest first with its tier moves and its notes', (tester) async {
    final patches = [
      Patch(
        id: const PatchId('19.2b'),
        releasedOn: DateTime.utc(2026, 12, 18),
        notes: const [PatchNote(change: NoteChange.nerf, text: 'Ahri: manje štete.')],
        moves: const [
          TierMove(tactic: TacticId('t-05'), title: 'Elderwood Ezreal', from: Tier.a, to: Tier.s),
          TierMove(tactic: TacticId('t-06'), title: 'Master Yi reroll', from: null, to: Tier.b),
          TierMove(tactic: TacticId('t-07'), title: 'Azir reroll', from: Tier.c, to: null),
        ],
      ),
      Patch(id: const PatchId('19.2'), releasedOn: DateTime.utc(2026, 12, 15)),
    ];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: PatchesView(patches: patches)),
      ),
    );

    expect(find.text('PATCH 19.2B'), findsOneWidget);
    expect(find.text('18. decembar 2026.'), findsOneWidget);
    expect(find.text('A → S'), findsOneWidget);
    expect(find.text('Novo → B'), findsOneWidget);
    expect(find.text('C → Van liste'), findsOneWidget);
    expect(find.text('Ahri: manje štete.'), findsOneWidget);
    expect(find.byIcon(Icons.arrow_downward), findsOneWidget);
    expect(find.text('PATCH 19.2'), findsOneWidget);
    expect(find.text('Bez promena na tier listi.'), findsOneWidget);
  });
}
