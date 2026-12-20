import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:ui/ui.dart';
import 'package:use_cases/use_cases.dart';

import 'support.dart';

final class RecordingScreen implements ScreenAwake {
  RecordingScreen({required this.available});

  @override
  final bool available;
  final calls = <bool>[];

  @override
  Future<void> keepOn(bool on) async => calls.add(on);
}

void main() {
  setUpAll(() => initializeDateFormatting(serbianLatin));

  Future<void> openComp(WidgetTester tester, RecordingScreen screen) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    await pumpApp(tester, screen: screen);
    await tester.tap(find.text('Elderwood Ezreal'));
    await tester.pumpAndSettle();
  }

  testWidgets('keeps the screen on while the comp is open, also across its variants, and lets it go on leaving', (
    tester,
  ) async {
    final screen = RecordingScreen(available: true);
    await openComp(tester, screen);

    await tester.tap(find.byTooltip('Drži ekran uključen'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Pusti ekran da se ugasi'), findsOneWidget);

    await tester.tap(find.byType(ChoiceChip).last);
    await tester.pumpAndSettle();
    expect(screen.calls, [true]);
    expect(find.byTooltip('Pusti ekran da se ugasi'), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(screen.calls, [true, false]);
  });

  testWidgets('says that a device without the feature cannot keep the screen on', (tester) async {
    final screen = RecordingScreen(available: false);
    await openComp(tester, screen);

    await tester.tap(find.byTooltip('Drži ekran uključen'));
    await tester.pumpAndSettle();
    expect(find.text('Ovaj uređaj ne može da drži ekran uključen.'), findsOneWidget);
    expect(find.byTooltip('Pusti ekran da se ugasi'), findsNothing);
    expect(screen.calls, isEmpty);
  });
}
