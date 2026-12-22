import 'package:backoffice/app.dart';
import 'package:backoffice/dependencies.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:ui/ui.dart';

Future<BackofficeDependencies> pumpBackoffice(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1280, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final dependencies = BackofficeDependencies.fake(latency: Duration.zero);
  await tester.pumpWidget(BackofficeApp(dependencies: dependencies));
  await tester.pumpAndSettle();
  return dependencies;
}

void main() {
  setUpAll(() => initializeDateFormatting(serbianLatin));

  testWidgets('lists every tactic for the admin and filters the hidden ones', (tester) async {
    await pumpBackoffice(tester);
    expect(find.text('Jazz Vayne'), findsOneWidget);

    await tester.tap(find.text('Sakrivene'));
    await tester.pumpAndSettle();
    expect(find.text('PentaKayle'), findsOneWidget);
    expect(find.text('Jazz Vayne'), findsNothing);
  });

  testWidgets('keeps the table with the reason when Osveži fails and refreshes again from the bar', (tester) async {
    final dependencies = await pumpBackoffice(tester);
    expect(find.textContaining('Osveženo'), findsOneWidget);

    dependencies.fakeTactics!.failingRequests = 1;
    await tester.tap(find.byTooltip('Osveži (F5)'));
    await tester.pumpAndSettle();
    expect(find.text('Jazz Vayne'), findsOneWidget);
    expect(find.textContaining('Podaci trenutno nisu dostupni. Prikazani su podaci od'), findsOneWidget);

    await tester.tap(find.text('Pokušaj ponovo'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Osveženo'), findsOneWidget);
  });

  testWidgets('opens a tactic in the side panel and closes it', (tester) async {
    await pumpBackoffice(tester);

    await tester.tap(find.text('Renegade Reroll'));
    await tester.pumpAndSettle();
    expect(find.text('Renegade Reroll'), findsNWidgets(3));

    await tester.tap(find.byTooltip('Zatvori (Esc)'));
    await tester.pumpAndSettle();
    expect(find.text('Renegade Reroll'), findsOneWidget);
  });

  testWidgets('hides a tactic only with a long enough reason and restores it', (tester) async {
    await pumpBackoffice(tester);
    await tester.tap(find.text('Renegade Reroll'));
    await tester.pumpAndSettle();
    expect(find.text('Vrati u javni prikaz (R)'), findsNothing);

    await tester.tap(find.text('Sakrij (H)'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Obrazloženje'), 'Kopija');
    await tester.pump();
    expect(find.text('Obrazloženje mora imati bar 10 znakova.'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextField, 'Obrazloženje'), 'Kopija tuđe taktike');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Sakrij'));
    await tester.pumpAndSettle();
    expect(find.text('Taktika je sakrivena.'), findsOneWidget);
    expect(find.text('Kopija tuđe taktike'), findsOneWidget);

    await tester.tap(find.text('Vrati u javni prikaz (R)'));
    await tester.pumpAndSettle();
    expect(find.text('Vrati u javni prikaz (R)'), findsNothing);
    expect(find.text('Sakrij (H)'), findsOneWidget);
  });

  testWidgets('edits the title and a board of a tactic and saves it', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpBackoffice(tester);
    await tester.tap(find.text('Renegade Reroll'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Uredi (E)'));
    await tester.pumpAndSettle();
    expect(find.text('UREDI TAKTIKU'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextFormField, 'Naslov'), 'Draven i Ezreal');
    await tester.tap(find.bySemanticsLabel(RegExp('^Red 1, kolona 3')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Šampion'));
    await tester.pumpAndSettle();
    final sheet = find.byType(BottomSheet);
    await tester.enterText(find.descendant(of: sheet, matching: find.byType(TextField)), 'Ahri');
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(of: sheet, matching: find.widgetWithText(ListTile, 'Ahri')).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Postavi na tablu'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel(RegExp(r'^Red 1, kolona 3\nAhri')), findsOneWidget);
    await tester.tap(find.text('Sačuvaj'));
    await tester.pumpAndSettle();

    expect(find.text('Taktika je sačuvana.'), findsOneWidget);
    expect(find.text('Draven i Ezreal'), findsNWidgets(2));
    semantics.dispose();
  });

  testWidgets('asks before throwing away an edited tactic', (tester) async {
    await pumpBackoffice(tester);
    await tester.tap(find.text('Renegade Reroll'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Uredi (E)'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'Naslov'), 'Draven i Ezreal');
    await tester.pump();

    await tester.tap(find.text('Odustani'));
    await tester.pumpAndSettle();
    expect(find.text('Odbaciti izmene?'), findsOneWidget);
    await tester.tap(find.text('Odbaci'));
    await tester.pumpAndSettle();
    expect(find.text('UREDI TAKTIKU'), findsNothing);
    expect(find.text('Renegade Reroll'), findsNWidgets(3));
  });

  testWidgets('starts a newer patch only, and the table keeps its comps', (tester) async {
    await pumpBackoffice(tester);
    await tester.tap(find.byTooltip('Novi patch'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Trenutni patch je 19.2b.'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextField, 'Patch'), '19.2');
    await tester.pump();
    expect(find.text('Patch mora biti noviji od trenutnog, u obliku 19.3 ili 20.1.'), findsOneWidget);
    expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Pokreni')).onPressed, isNull);

    await tester.enterText(find.widgetWithText(TextField, 'Patch'), '19.3');
    await tester.enterText(find.widgetWithText(TextField, 'Izmene'), '+ Jinx: više štete.');
    await tester.pump();
    await tester.tap(find.text('Pokreni'));
    await tester.pumpAndSettle();

    expect(find.text('Počeo je patch 19.3.'), findsOneWidget);
    expect(find.text('Renegade Reroll'), findsOneWidget);
  });

  testWidgets('says why a hide was not saved', (tester) async {
    final dependencies = await pumpBackoffice(tester);
    await tester.tap(find.text('Renegade Reroll'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sakrij (H)'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Obrazloženje'), 'Kopija tuđe taktike');
    await tester.pump();

    dependencies.fakeTactics!.failingRequests = 1;
    await tester.tap(find.widgetWithText(FilledButton, 'Sakrij'));
    await tester.pumpAndSettle();
    expect(find.text('Izmena nije sačuvana. Podaci trenutno nisu dostupni.'), findsOneWidget);
    expect(find.text('Sakrij (H)'), findsOneWidget);
  });

  testWidgets('keeps the edits and says why when a tactic cannot be saved', (tester) async {
    final dependencies = await pumpBackoffice(tester);
    await tester.tap(find.text('Renegade Reroll'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Uredi (E)'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'Naslov'), 'Draven i Ezreal');

    dependencies.fakeTactics!.failingRequests = 1;
    await tester.tap(find.text('Sačuvaj'));
    await tester.pumpAndSettle();
    expect(find.text('Izmena nije sačuvana. Podaci trenutno nisu dostupni.'), findsOneWidget);
    expect(find.text('UREDI TAKTIKU'), findsOneWidget);
    expect(find.text('Draven i Ezreal'), findsOneWidget);
  });

  testWidgets('lets the admin move a published tactic to another tier', (tester) async {
    await pumpBackoffice(tester);
    await tester.tap(find.text('Renegade Reroll'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tier: S'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(MenuItemButton, 'A'));
    await tester.pumpAndSettle();

    expect(find.text('Taktika je sada u tieru A.'), findsOneWidget);
    expect(find.text('Tier: A'), findsOneWidget);
  });

  testWidgets('moves the selection with the arrows, hides with H, edits with E and clears it with Esc', (tester) async {
    await pumpBackoffice(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(find.text('Jazz Vayne'), findsNWidgets(3));

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(find.text('Ahri Yuumi'), findsNWidgets(2));

    await tester.sendKeyEvent(LogicalKeyboardKey.keyH);
    await tester.pumpAndSettle();
    expect(find.text('Sakriti taktiku?'), findsOneWidget);
    await tester.tap(find.text('Odustani'));
    await tester.pumpAndSettle();

    await tester.sendKeyEvent(LogicalKeyboardKey.keyE);
    await tester.pumpAndSettle();
    expect(find.text('UREDI TAKTIKU'), findsOneWidget);
    await tester.tap(find.text('Odustani'));
    await tester.pumpAndSettle();

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Ahri Yuumi'), findsOneWidget);
  });

  testWidgets('outlines the table only after an arrow key and drops the outline on a click', (tester) async {
    final outline = find.byWidgetPredicate(
      (widget) => switch (widget) {
        DecoratedBox(position: DecorationPosition.foreground, decoration: BoxDecoration(border: _?)) => true,
        _ => false,
      },
    );
    await pumpBackoffice(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pump();
    expect(outline, findsNothing);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(outline, findsOneWidget);

    await tester.tap(find.text('Ahri Yuumi'));
    await tester.pumpAndSettle();
    expect(outline, findsNothing);
  });

  testWidgets('shows a list with a bottom panel in a narrow window and keeps the selection when widened', (
    tester,
  ) async {
    await pumpBackoffice(tester);
    tester.view.physicalSize = const Size(700, 900);
    await tester.pumpAndSettle();
    expect(find.byType(ListTile), findsWidgets);

    await tester.tap(find.text('Renegade Reroll'));
    await tester.pumpAndSettle();
    expect(find.text('Renegade Reroll'), findsNWidgets(3));

    tester.view.physicalSize = const Size(1280, 800);
    await tester.pumpAndSettle();
    expect(find.byType(ListTile), findsNothing);
    expect(find.text('Renegade Reroll'), findsNWidgets(3));
  });

  testWidgets('searches the tactics by title or author', (tester) async {
    await pumpBackoffice(tester);
    final search = find.widgetWithText(TextField, 'Naslov ili autor');
    await tester.enterText(search, 'luka');
    await tester.pumpAndSettle();
    expect(find.text('JAXDD'), findsOneWidget);
    expect(find.text('Jazz Vayne'), findsNothing);

    await tester.enterText(search, 'renegade');
    await tester.pumpAndSettle();
    expect(find.text('Renegade Reroll'), findsOneWidget);
    expect(find.text('JAXDD'), findsNothing);
  });

  testWidgets('types H into the search without hiding the selected tactic', (tester) async {
    await pumpBackoffice(tester);
    await tester.tap(find.text('Renegade Reroll'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextField, 'Naslov ili autor'));
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.keyH);
    await tester.pumpAndSettle();
    expect(find.text('Sakriti taktiku?'), findsNothing);
  });

  testWidgets('shows only the tactics of the chosen tier', (tester) async {
    await pumpBackoffice(tester);
    await tester.tap(find.text('Svi tierovi'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(MenuItemButton, 'A'));
    await tester.pumpAndSettle();
    expect(find.text('Tier: A'), findsOneWidget);
    expect(find.text("Draven Kai'Sa"), findsOneWidget);
    expect(find.text('Renegade Reroll'), findsNothing);
  });
}
