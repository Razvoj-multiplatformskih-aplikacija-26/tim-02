import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    dartOut: 'lib/src/screen_awake_api.g.dart',
    kotlinOut: 'android/src/main/kotlin/rs/raf/rma/screen_awake/ScreenAwakeApi.g.kt',
    kotlinOptions: KotlinOptions(package: 'rs.raf.rma.screen_awake'),
  ),
)
@HostApi()
abstract class ScreenAwakeApi {
  void keepOn(bool on);
}
