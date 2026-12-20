import 'ports/screen_awake.dart';

final class KeepScreenOn {
  const KeepScreenOn({required this.screen});

  final ScreenAwake screen;

  bool get available => screen.available;

  Future<void> call(bool on) => screen.keepOn(on);
}
