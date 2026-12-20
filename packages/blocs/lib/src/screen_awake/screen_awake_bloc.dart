import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:use_cases/use_cases.dart';

part 'screen_awake_event.dart';
part 'screen_awake_state.dart';

final class ScreenAwakeBloc extends Bloc<ScreenAwakeEvent, ScreenAwakeState> {
  ScreenAwakeBloc({required this.keepScreenOn}) : super(ScreenAwakeState(available: keepScreenOn.available)) {
    on<ScreenAwakeToggled>((event, emit) async {
      if (!state.available) return;
      final on = !state.on;
      emit(ScreenAwakeState(available: true, on: on));
      await keepScreenOn(on);
    });
  }

  final KeepScreenOn keepScreenOn;

  @override
  Future<void> close() async {
    if (state.on) await keepScreenOn(false);
    return super.close();
  }
}
