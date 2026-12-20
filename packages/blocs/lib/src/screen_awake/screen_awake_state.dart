part of 'screen_awake_bloc.dart';

final class ScreenAwakeState extends Equatable {
  const ScreenAwakeState({required this.available, this.on = false});

  final bool available;
  final bool on;

  @override
  List<Object?> get props => [available, on];

  @override
  String toString() => 'ScreenAwakeState(${available ? (on ? 'on' : 'off') : 'unavailable'})';
}
