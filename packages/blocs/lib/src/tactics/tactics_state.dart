part of 'tactics_bloc.dart';

sealed class TacticsState extends Equatable {
  const TacticsState();

  @override
  List<Object?> get props => const [];

  @override
  String toString() => '$runtimeType';
}

final class TacticsLoading extends TacticsState {
  const TacticsLoading();
}

final class TacticsFailure extends TacticsState {
  const TacticsFailure(this.cause);

  final Object cause;

  @override
  List<Object?> get props => [cause];

  @override
  String toString() => 'TacticsFailure($cause)';
}

final class TacticsEmpty extends TacticsState {
  const TacticsEmpty({required this.refreshedAt, this.patches = const [], this.refreshFailure});

  final DateTime refreshedAt;
  final List<Patch> patches;
  final Object? refreshFailure;

  @override
  List<Object?> get props => [refreshedAt, patches, refreshFailure];

  TacticsEmpty withRefreshFailure(Object? failure) =>
      TacticsEmpty(refreshedAt: refreshedAt, patches: patches, refreshFailure: failure);
}

final class TacticsLoaded extends TacticsState {
  const TacticsLoaded({
    required this.user,
    required this.tactics,
    required this.tierList,
    required this.refreshedAt,
    this.patches = const [],
    this.actions = const {},
    this.filter,
    this.search = '',
    this.tier,
    this.selectedId,
    this.inFlightId,
    this.notice,
    this.refreshFailure,
    this.pending = const {},
    this.rejections = const [],
  });

  final User? user;
  final List<Tactic> tactics;
  final TierList tierList;
  final List<Patch> patches;
  final Map<TacticId, Set<TacticAction>> actions;
  final TacticStatusKind? filter;
  final String search;
  final Tier? tier;
  final TacticId? selectedId;
  final TacticId? inFlightId;
  final TacticsNotice? notice;
  final DateTime refreshedAt;
  final Object? refreshFailure;
  final Set<TacticId> pending;
  final List<RejectedChange> rejections;

  @override
  List<Object?> get props => [
    user,
    tactics,
    tierList,
    patches,
    actions,
    filter,
    search,
    tier,
    selectedId,
    inFlightId,
    notice,
    refreshedAt,
    refreshFailure,
    pending,
    rejections,
  ];

  @override
  String toString() => [
    'TacticsLoaded(${tactics.length} tactics, patch ${tierList.patch.value}',
    if (filter case final filter?) ', only ${filter.name}',
    if (search.isNotEmpty) ', matching "$search"',
    if (tier case final tier?) ', in tier ${tier.name}',
    if (selectedId case final id?) ', selected ${id.value}',
    if (inFlightId case final id?) ', in flight ${id.value}',
    if (notice case final notice?) ', ${notice.runtimeType}',
    if (refreshFailure != null) ', refresh failed',
    if (pending.isNotEmpty) ', ${pending.length} pending',
    if (rejections.isNotEmpty) ', ${rejections.length} refused',
    ')',
  ].join();

  List<Tactic> get visible {
    final words = search.trim().toLowerCase();
    return [
      for (final t in user?.role == Role.creator ? mine : tactics)
        if (t.set == tierList.patch.set &&
            (filter == null || t.status.kind == filter) &&
            (tier == null || tierList.tierOf(t) == tier) &&
            (t.title.toLowerCase().contains(words) || t.authorName.toLowerCase().contains(words)))
          t,
    ];
  }

  List<Tactic> get mine => tactics.where((t) => t.authorId == user?.id).toList();

  Map<Tier, List<Tactic>> get comps => tierList.comps(tactics);

  Tactic? get selected => switch (selectedId) {
    final id? => tactic(id),
    null => null,
  };

  bool get isBusy => inFlightId != null;

  Tactic? tactic(TacticId id) => tactics.where((t) => t.id == id).firstOrNull;

  Set<TacticAction> actionsFor(TacticId id) => actions[id] ?? const {};

  bool canEdit(TacticId id) => switch ((tactic(id), user)) {
    (final tactic?, final user?) => mayEdit(tactic, user),
    _ => false,
  };

  Set<Tier?> placeableTiersFor(TacticId id) => switch ((tactic(id), user)) {
    (final tactic?, final user?) => placeableTiers(tierList, tactic, tactics, user),
    _ => const {},
  };

  TacticsLoaded withFilter(TacticStatusKind? filter) => TacticsLoaded(
    user: user,
    tactics: tactics,
    tierList: tierList,
    patches: patches,
    actions: actions,
    filter: filter,
    search: search,
    tier: tier,
    selectedId: selectedId,
    refreshedAt: refreshedAt,
    refreshFailure: refreshFailure,
    pending: pending,
    rejections: rejections,
  );

  TacticsLoaded withSelection(TacticId? id) => TacticsLoaded(
    user: user,
    tactics: tactics,
    tierList: tierList,
    patches: patches,
    actions: actions,
    filter: filter,
    search: search,
    tier: tier,
    selectedId: id,
    refreshedAt: refreshedAt,
    refreshFailure: refreshFailure,
    pending: pending,
    rejections: rejections,
  );

  TacticsLoaded withTier(Tier? tier) => TacticsLoaded(
    user: user,
    tactics: tactics,
    tierList: tierList,
    patches: patches,
    actions: actions,
    filter: filter,
    search: search,
    tier: tier,
    selectedId: selectedId,
    refreshedAt: refreshedAt,
    refreshFailure: refreshFailure,
    pending: pending,
    rejections: rejections,
  );

  TacticsLoaded withSearch(String search) => TacticsLoaded(
    user: user,
    tactics: tactics,
    tierList: tierList,
    patches: patches,
    actions: actions,
    filter: filter,
    search: search,
    tier: tier,
    selectedId: selectedId,
    refreshedAt: refreshedAt,
    refreshFailure: refreshFailure,
    pending: pending,
    rejections: rejections,
  );

  TacticsLoaded withInFlight(TacticId? id) => TacticsLoaded(
    user: user,
    tactics: tactics,
    tierList: tierList,
    patches: patches,
    actions: actions,
    filter: filter,
    search: search,
    tier: tier,
    selectedId: selectedId,
    inFlightId: id,
    refreshedAt: refreshedAt,
    refreshFailure: refreshFailure,
    pending: pending,
    rejections: rejections,
  );

  TacticsLoaded withNotice(TacticsNotice? notice) => TacticsLoaded(
    user: user,
    tactics: tactics,
    tierList: tierList,
    patches: patches,
    actions: actions,
    filter: filter,
    search: search,
    tier: tier,
    selectedId: selectedId,
    notice: notice,
    refreshedAt: refreshedAt,
    refreshFailure: refreshFailure,
    pending: pending,
    rejections: rejections,
  );

  TacticsLoaded withRefreshFailure(Object? failure) => TacticsLoaded(
    user: user,
    tactics: tactics,
    tierList: tierList,
    patches: patches,
    actions: actions,
    filter: filter,
    search: search,
    tier: tier,
    selectedId: selectedId,
    inFlightId: inFlightId,
    notice: notice,
    refreshedAt: refreshedAt,
    refreshFailure: failure,
    pending: pending,
    rejections: rejections,
  );
}

sealed class TacticsNotice extends Equatable {
  const TacticsNotice();

  @override
  List<Object?> get props => const [];
}

final class TacticChanged extends TacticsNotice {
  const TacticChanged(this.action, this.tactic);

  final TacticAction action;
  final Tactic tactic;

  @override
  List<Object?> get props => [action, tactic];
}

final class TacticPlaced extends TacticsNotice {
  const TacticPlaced(this.tier);

  final Tier? tier;

  @override
  List<Object?> get props => [tier];
}

final class PatchStarted extends TacticsNotice {
  const PatchStarted(this.patch);

  final PatchId patch;

  @override
  List<Object?> get props => [patch];
}

final class TacticRejected extends TacticsNotice {
  const TacticRejected(this.error);

  final DomainError error;

  @override
  List<Object?> get props => [error];
}

final class TacticRequestFailed extends TacticsNotice {
  const TacticRequestFailed(this.cause);

  final Object cause;

  @override
  List<Object?> get props => [cause];
}
