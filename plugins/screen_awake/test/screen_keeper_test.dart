import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_awake/screen_awake.dart';

const channel = 'dev.flutter.pigeon.screen_awake.ScreenAwakeApi.keepOn';

List<bool> answerOnChannel() {
  final requests = <bool>[];
  const codec = ScreenAwakeApi.pigeonChannelCodec;
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMessageHandler(channel, (message) async {
    final arguments = codec.decodeMessage(message)! as List<Object?>;
    requests.add(arguments.single! as bool);
    return codec.encodeMessage(<Object?>[]);
  });
  addTearDown(
    () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMessageHandler(channel, null),
  );
  return requests;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('turning the screen on and off again crosses the channel in order', () async {
    final requests = answerOnChannel();
    final keeper = ChannelScreenKeeper();

    await keeper.keepOn(true);
    await keeper.keepOn(false);

    expect(keeper.available, isTrue);
    expect(requests, [true, false]);
  });

  test('a platform without an implementation registers the Dart class that cannot keep the screen on', () async {
    UnknownScreenKeeper.registerWith();
    addTearDown(() => ScreenKeeperPlatform.instance = ChannelScreenKeeper());

    expect(ScreenKeeperPlatform.instance.available, isFalse);
    await ScreenKeeperPlatform.instance.keepOn(true);
  });

  test('a channel without a receiver fails loudly instead of answering for the platform', () async {
    await expectLater(ChannelScreenKeeper().keepOn(true), throwsA(isA<PlatformException>()));
  });
}
