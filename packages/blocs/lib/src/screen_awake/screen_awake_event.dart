part of 'screen_awake_bloc.dart';

sealed class ScreenAwakeEvent {
  const ScreenAwakeEvent();
}

final class ScreenAwakeToggled extends ScreenAwakeEvent {
  const ScreenAwakeToggled();
}
