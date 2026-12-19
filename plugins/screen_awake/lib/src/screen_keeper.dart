import 'screen_awake_api.g.dart';

abstract interface class ScreenKeeper {
  bool get available;

  Future<void> keepOn(bool on);
}

abstract final class ScreenKeeperPlatform {
  static ScreenKeeper instance = ChannelScreenKeeper();
}

final class ChannelScreenKeeper implements ScreenKeeper {
  ChannelScreenKeeper({ScreenAwakeApi? api}) : _api = api ?? ScreenAwakeApi();

  final ScreenAwakeApi _api;

  @override
  bool get available => true;

  @override
  Future<void> keepOn(bool on) => _api.keepOn(on);
}

final class UnknownScreenKeeper implements ScreenKeeper {
  static void registerWith() => ScreenKeeperPlatform.instance = UnknownScreenKeeper();

  @override
  bool get available => false;

  @override
  Future<void> keepOn(bool on) async {}
}
