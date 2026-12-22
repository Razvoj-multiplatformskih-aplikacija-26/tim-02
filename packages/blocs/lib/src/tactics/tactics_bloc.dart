import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:domain/domain.dart';
import 'package:equatable/equatable.dart';
import 'package:use_cases/use_cases.dart';

part 'tactics_event.dart';
part 'tactics_state.dart';

final class TacticsBloc extends Bloc<TacticsEvent, TacticsState> {
  TacticsBloc({
    required this.watchTactics,
    required this.refreshTactics,
    required this.changeStatus,
    required this.placeTactic,
    required this.clock,
    this.acknowledgeRejection,
    this.startPatch,
    this._user,
    Duration? refreshEvery,
  }) : super(const TacticsLoading()) {
    _feed = watchTactics().listen((snapshot) => add(_TacticsArrived(snapshot)));
    if (refreshEvery != null) _poll = Timer.periodic(refreshEvery, (_) => add(TacticsRefreshed()));
    on<_TacticsArrived>((event, emit) {
      _snapshot = event.snapshot;
      emit(_shown());
    });
    on<TacticRejectionAcknowledged>((event, emit) => acknowledgeRejection?.call(event.changeKey));
    on<TacticsUserChanged>((event, emit) async {
      _user = event.user;
      emit(_shown());
      await _refresh(emit);
    });
    on<TacticsRequested>((event, emit) async {
      emit(const TacticsLoading());
      await _refresh(emit);
    });
    on<TacticsRefreshed>((event, emit) async {
      try {
        await _refresh(emit);
      } finally {
        event._handled.complete();
      }
    });
    on<TacticSaved>((event, emit) {
      if (state case final TacticsLoaded current) {
        final saved = event.tactic;
        emit(
          TacticsLoaded(
            user: _user,
            tactics: [
              if (current.tactic(saved.id) == null) saved,
              for (final t in current.tactics) t.id == saved.id ? saved : t,
            ],
            tierList: current.tierList,
            patches: current.patches,
            actions: {...current.actions, saved.id: _actionsFor(saved, clock.now())},
            filter: current.filter,
            search: current.search,
            tier: current.tier,
            selectedId: current.selectedId,
            refreshedAt: current.refreshedAt,
            refreshFailure: current.refreshFailure,
            pending: current.pending,
            rejections: current.rejections,
          ),
        );
      }
    });
    on<TacticDeleted>((event, emit) {
      if (state case final TacticsLoaded current) {
        emit(
          TacticsLoaded(
            user: _user,
            tactics: [
              for (final t in current.tactics)
                if (t.id != event.id) t,
            ],
            tierList: current.tierList,
            patches: current.patches,
            actions: {...current.actions}..remove(event.id),
            filter: current.filter,
            search: current.search,
            tier: current.tier,
            selectedId: current.selectedId == event.id ? null : current.selectedId,
            refreshedAt: current.refreshedAt,
            refreshFailure: current.refreshFailure,
            pending: current.pending,
            rejections: current.rejections,
          ),
        );
      }
    });
    on<TacticsFilterChanged>((event, emit) {
      final current = state;
      if (current is TacticsLoaded) emit(current.withFilter(event.filter));
    });
    on<TacticsSearchChanged>((event, emit) {
      final current = state;
      if (current is TacticsLoaded) emit(current.withSearch(event.search));
    });
    on<TacticsTierFilterChanged>((event, emit) {
      final current = state;
      if (current is TacticsLoaded) emit(current.withTier(event.tier));
    });
    on<TacticSelected>((event, emit) {
      final current = state;
      if (current is TacticsLoaded) emit(current.withSelection(event.id));
    });
    on<TacticSelectionMoved>((event, emit) {
      final current = state;
      if (current is! TacticsLoaded) return;
      final visible = current.visible;
      if (visible.isEmpty) return;
      final index = visible.indexWhere((t) => t.id == current.selectedId);
      final next = index < 0 ? (event.delta > 0 ? 0 : visible.length - 1) : index + event.delta;
      emit(current.withSelection(visible[next.clamp(0, visible.length - 1)].id));
    });
    on<TacticActionRequested>(
      (event, emit) => _act(
        emit,
        event.id,
        (by) => changeStatus(id: event.id, action: event.action, by: by, reason: event.reason),
        (tactic) => TacticChanged(event.action, tactic),
      ),
    );
    on<TacticTierChanged>(
      (event, emit) => _act(
        emit,
        event.id,
        (by) => placeTactic(id: event.id, tier: event.tier, by: by),
        (_) => TacticPlaced(event.tier),
      ),
    );
    on<PatchStartRequested>((event, emit) async {
      final start = startPatch;
      if (start == null) return;
      await _act(
        emit,
        null,
        (by) => start(id: event.id, notes: event.notes, by: by),
        (tierList) => PatchStarted(tierList.patch),
      );
    });
    on<TacticsNoticeAcknowledged>((event, emit) {
      final current = state;
      if (current is TacticsLoaded && current.notice != null) emit(current.withNotice(null));
    });
  }

  final WatchTactics watchTactics;
  final RefreshTactics refreshTactics;
  final ChangeTacticStatus changeStatus;
  final PlaceTactic placeTactic;
  final AcknowledgeRejection? acknowledgeRejection;
  final StartPatch? startPatch;
  final Clock clock;
  User? _user;
  TacticsSnapshot? _snapshot;
  late final StreamSubscription<TacticsSnapshot?> _feed;
  Timer? _poll;

  Future<void> _act<T>(
    Emitter<TacticsState> emit,
    TacticId? id,
    Future<Result<T>> Function(User by) request,
    TacticsNotice Function(T value) done,
  ) async {
    final current = state;
    final by = _user;
    if (current is! TacticsLoaded || current.isBusy || by == null) return;
    emit(current.withInFlight(id));
    final TacticsNotice notice;
    try {
      notice = switch (await request(by)) {
        Success(:final value) => done(value),
        Failure(:final error) => TacticRejected(error),
      };
    } on Exception catch (cause) {
      if (state case final TacticsLoaded latest) emit(latest.withNotice(TacticRequestFailed(cause)));
      return;
    }
    await _refresh(emit);
    if (state case final TacticsLoaded latest) emit(latest.withNotice(notice));
  }

  Set<TacticAction> _actionsFor(Tactic tactic, DateTime now) => switch (_user) {
    final user? => allowedActions(tactic, user, now: now),
    null => const {},
  };

  TacticsState _shown() {
    final snapshot = _snapshot;
    if (snapshot == null) return const TacticsLoading();
    final tactics = visibleTactics(snapshot.tactics, _user, set: snapshot.tierList.patch.set);
    final refreshFailure = switch (state) {
      TacticsLoaded(:final refreshFailure) || TacticsEmpty(:final refreshFailure) => refreshFailure,
      TacticsFailure(:final cause) => cause,
      _ => null,
    };
    if (tactics.isEmpty) {
      return TacticsEmpty(refreshedAt: snapshot.refreshedAt, patches: snapshot.patches, refreshFailure: refreshFailure);
    }
    final current = switch (state) {
      final TacticsLoaded loaded => loaded,
      _ => null,
    };
    final now = clock.now();
    return TacticsLoaded(
      user: _user,
      tactics: tactics,
      tierList: snapshot.tierList,
      patches: snapshot.patches,
      actions: {for (final t in tactics) t.id: _actionsFor(t, now)},
      filter: current?.filter,
      search: current?.search ?? '',
      tier: current?.tier,
      selectedId: current?.selectedId,
      inFlightId: current?.inFlightId,
      notice: current?.notice,
      refreshedAt: snapshot.refreshedAt,
      refreshFailure: refreshFailure,
      pending: snapshot.pending,
      rejections: snapshot.rejections,
    );
  }

  Future<void> _refresh(Emitter<TacticsState> emit) async {
    try {
      await refreshTactics();
      if (state case final TacticsLoaded current when current.refreshFailure != null) {
        emit(current.withRefreshFailure(null));
      }
      if (state case final TacticsEmpty current when current.refreshFailure != null) {
        emit(current.withRefreshFailure(null));
      }
    } on Exception catch (cause) {
      emit(switch (state) {
        final TacticsLoaded current => current.withRefreshFailure(cause),
        final TacticsEmpty current => current.withRefreshFailure(cause),
        _ => TacticsFailure(cause),
      });
    }
  }

  @override
  Future<void> close() async {
    _poll?.cancel();
    await _feed.cancel();
    return super.close();
  }
}
