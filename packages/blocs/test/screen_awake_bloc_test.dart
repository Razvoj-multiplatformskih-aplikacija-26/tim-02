import 'package:bloc_test/bloc_test.dart';
import 'package:blocs/blocs.dart';
import 'package:test/test.dart';
import 'package:use_cases/use_cases.dart';

final class RecordingScreen implements ScreenAwake {
  RecordingScreen({required this.available});

  @override
  final bool available;
  final calls = <bool>[];

  @override
  Future<void> keepOn(bool on) async => calls.add(on);
}

void main() {
  late RecordingScreen screen;

  blocTest<ScreenAwakeBloc, ScreenAwakeState>(
    'ScreenAwakeBloc keeps the screen on, lets it go again, and lets it go when it closes',
    build: () => ScreenAwakeBloc(keepScreenOn: KeepScreenOn(screen: screen = RecordingScreen(available: true))),
    act: (bloc) => bloc
      ..add(const ScreenAwakeToggled())
      ..add(const ScreenAwakeToggled())
      ..add(const ScreenAwakeToggled()),
    expect: () => const [
      ScreenAwakeState(available: true, on: true),
      ScreenAwakeState(available: true),
      ScreenAwakeState(available: true, on: true),
    ],
    verify: (_) => expect(screen.calls, [true, false, true, false]),
  );

  blocTest<ScreenAwakeBloc, ScreenAwakeState>(
    'ScreenAwakeBloc does nothing on a device that cannot keep the screen on',
    build: () => ScreenAwakeBloc(keepScreenOn: KeepScreenOn(screen: screen = RecordingScreen(available: false))),
    act: (bloc) => bloc.add(const ScreenAwakeToggled()),
    expect: () => const <ScreenAwakeState>[],
    verify: (bloc) {
      expect(bloc.state, const ScreenAwakeState(available: false));
      expect(screen.calls, isEmpty);
    },
  );
}
