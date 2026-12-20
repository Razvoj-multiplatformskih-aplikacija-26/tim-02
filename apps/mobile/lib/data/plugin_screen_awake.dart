import 'package:screen_awake/screen_awake.dart';
import 'package:use_cases/use_cases.dart';

final class PluginScreenAwake implements ScreenAwake {
  PluginScreenAwake({this.keeper});

  final ScreenKeeper? keeper;

  ScreenKeeper get _keeper => keeper ?? ScreenKeeperPlatform.instance;

  @override
  bool get available => _keeper.available;

  @override
  Future<void> keepOn(bool on) => _keeper.keepOn(on);
}
