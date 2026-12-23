import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:ui/ui.dart';

import 'support.dart';

void main() {
  setUpAll(() => initializeDateFormatting(serbianLatin));

  testWidgets('shows everyone in Kompozicije and only Marko in Moje kompozicije', (tester) async {
    await pumpApp(tester);
    expect(find.text("Draven Kai'Sa"), findsOneWidget);
    expect(find.text('Jazz Vayne'), findsNothing);

    await openTab(tester, 'Moje kompozicije');
    await tester.scrollUntilVisible(find.text('Jazz Vayne'), 300);
    expect(find.text('Jazz Vayne'), findsOneWidget);
    expect(find.text("Draven Kai'Sa"), findsNothing);
  });

  testWidgets('chooses an older set in Moje kompozicije once a new set starts, and only the new one gets Novi nacrt', (
    tester,
  ) async {
    final dependencies = await pumpApp(tester);
    await openTab(tester, 'Moje kompozicije');
    expect(find.text('Set 19'), findsNothing);
    expect(find.text('Novi nacrt'), findsOneWidget);

    await tester.runAsync(
      () => dependencies.fakeTactics!.release(
        Patch(id: const PatchId('20.1'), releasedOn: DateTime.utc(2026, 12, 23)),
        by: const User(id: UserId('u-ana'), name: 'Ana', role: Role.admin),
      ),
    );
    await tester.fling(find.text('Swiftstriker Kayle'), const Offset(0, 300), 1000);
    await tester.pumpAndSettle();
    expect(find.text('Set 20'), findsOneWidget);
    expect(find.text('Swiftstriker Kayle'), findsNothing);

    await tester.tap(find.text('Set 20'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Set 19').last);
    await tester.pumpAndSettle();
    expect(find.text('Swiftstriker Kayle'), findsOneWidget);
    expect(find.text('Novi nacrt'), findsNothing);

    await tester.tap(find.byTooltip('Arhivirane'));
    await tester.pumpAndSettle();
    expect(find.text('ReneGraves'), findsOneWidget);
  });

  testWidgets('opens the patches of the set from the patch card', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('Patch 19.2b'));
    await tester.pumpAndSettle();

    expect(find.text('PATCHEVI'), findsOneWidget);
    expect(find.text('PATCH 19.2B'), findsOneWidget);
    expect(find.text('JAXDD'), findsOneWidget);
    expect(find.text('S → A'), findsOneWidget);
  });

  testWidgets('simulates a failed request from the debug menu and retries', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simuliraj grešku'));
    await tester.pumpAndSettle();
    expect(find.text('Podaci trenutno nisu dostupni.'), findsOneWidget);

    await tester.tap(find.text('Pokušaj ponovo'));
    await tester.pumpAndSettle();
    expect(find.text("Draven Kai'Sa"), findsOneWidget);
  });

  testWidgets('keeps the comps with the reason when a pull fails and refreshes again from the bar', (tester) async {
    final dependencies = await pumpApp(tester);
    expect(find.textContaining('Osveženo'), findsOneWidget);

    dependencies.fakeTactics!.failingRequests = 1;
    await tester.fling(find.byType(CompsView), const Offset(0, 300), 1000);
    await tester.pumpAndSettle();
    expect(find.text("Draven Kai'Sa"), findsOneWidget);
    expect(find.textContaining('Podaci trenutno nisu dostupni. Prikazani su podaci od'), findsOneWidget);

    await tester.tap(find.text('Pokušaj ponovo'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Osveženo'), findsOneWidget);
  });

  testWidgets('simulates an empty answer from the debug menu and pulls the comps back', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Prazan odgovor'));
    await tester.pumpAndSettle();
    expect(find.text('Za ovaj patch još nema kompozicija.'), findsOneWidget);

    await tester.fling(find.text('Za ovaj patch još nema kompozicija.'), const Offset(0, 300), 1000);
    await tester.pumpAndSettle();
    expect(find.text("Draven Kai'Sa"), findsOneWidget);
  });

  testWidgets('opens a tactic from Kompozicije and switches its variant and board', (tester) async {
    await pumpApp(tester);

    await tester.scrollUntilVisible(find.text('Backstage Access').hitTestable(), 300);
    await tester.tap(find.text('Backstage Access'));
    await tester.pumpAndSettle();
    expect(find.text('Backstage Access · Brzi nivo 8 · Srednje'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Alistar sa Horizon Focus'));
    await tester.pumpAndSettle();
    expect(find.text('Alistar sa Horizon Focus · Brzi nivo 8 · Srednje'), findsOneWidget);
    final units = find.descendant(of: find.byType(LineupBoard), matching: find.byType(UnitHex));
    expect(units, findsNWidgets(8));

    await tester.scrollUntilVisible(find.text('Rana igra').hitTestable(), 100);
    await tester.tap(find.text('Rana igra'));
    await tester.pumpAndSettle();
    expect(find.text('Alistar sa Horizon Focus · Brzi nivo 8 · Srednje'), findsOneWidget);
    expect(units, findsNWidgets(4));

    await tester.ensureVisible(units.first);
    await tester.pumpAndSettle();
    await tester.tap(units.first);
    await tester.pumpAndSettle();
    expect(find.textContaining('jedinica od'), findsOneWidget);
    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('KOMPOZICIJE'), findsOneWidget);
  });

  testWidgets('archives my tactic after confirming in a dialog and keeps it when the request fails', (tester) async {
    await pumpApp(tester);
    await openTab(tester, 'Moje kompozicije');
    await tester.scrollUntilVisible(find.text('Swiftstriker Kayle').hitTestable(), 300);
    await tester.tap(find.text('Swiftstriker Kayle'));
    await tester.pumpAndSettle();
    expect(find.text('Sačuvaj kao postavu'), findsNothing);

    Future<void> archive() async {
      await tester.tap(find.text('Arhiviraj'));
      await tester.pumpAndSettle();
      expect(find.text('Arhivirati taktiku?'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Arhiviraj'));
      await tester.pumpAndSettle();
    }

    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simuliraj grešku'));
    await tester.pumpAndSettle();
    await archive();
    expect(find.text('Izmena nije sačuvana. Podaci trenutno nisu dostupni.'), findsOneWidget);
    expect(find.text('Objavljena'), findsNothing);
    expect(find.text('Tier A'), findsOneWidget);

    await tester.pump(const Duration(seconds: 5));
    await archive();
    expect(find.text('Taktika je arhivirana.'), findsOneWidget);
    expect(find.text('Arhivirana'), findsOneWidget);
    expect(find.text('Tier A'), findsNothing);
    expect(find.text('Arhiviraj'), findsNothing);
  });

  testWidgets('lists my published tactics and drafts with no separate lineups', (tester) async {
    await pumpApp(tester);
    await openTab(tester, 'Moje kompozicije');
    expect(find.text('MOJE KOMPOZICIJE'), findsOneWidget);
    expect(find.text('OBJAVLJENE'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Jazz Vayne'), 300);
    expect(find.text('NACRTI'), findsOneWidget);
    expect(find.text('POSTAVE'), findsNothing);
  });

  testWidgets('shows my archived tactics only behind the archive toggle', (tester) async {
    await pumpApp(tester);
    await openTab(tester, 'Moje kompozicije');
    expect(find.text('PentaKayle'), findsOneWidget);
    expect(find.text('ReneGraves'), findsNothing);

    await tester.tap(find.byTooltip('Arhivirane'));
    await tester.pumpAndSettle();
    expect(find.text('ReneGraves'), findsOneWidget);
    expect(find.text('Swiftstriker Kayle'), findsNothing);
    expect(find.text('Novi nacrt'), findsNothing);

    await tester.tap(find.byTooltip('Arhivirane'));
    await tester.pumpAndSettle();
    expect(find.text('Swiftstriker Kayle'), findsOneWidget);
  });

  testWidgets('goes back from the archive to Moje kompozicije and from there to Kompozicije', (tester) async {
    await pumpApp(tester);
    await openTab(tester, 'Moje kompozicije');
    await tester.tap(find.byTooltip('Arhivirane'));
    await tester.pumpAndSettle();

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Swiftstriker Kayle'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('KOMPOZICIJE'), findsOneWidget);
    expect(find.text("Draven Kai'Sa"), findsOneWidget);
  });
}
