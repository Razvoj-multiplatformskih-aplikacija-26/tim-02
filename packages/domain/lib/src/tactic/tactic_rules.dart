import '../errors.dart';
import '../identifiers.dart';
import '../result.dart';
import '../user.dart';
import 'hide_reason.dart';
import 'tactic.dart';
import 'tactic_status.dart';
import 'tactic_variant.dart';
import 'tier_list.dart';

enum TacticAction { archive, publish, hide, restore }

abstract final class AccessPolicy {
  static bool canView(User user, Tactic tactic) =>
      user.role == Role.admin || tactic.authorId == user.id || tactic.status is Published;

  static bool canArchive(User user, Tactic tactic) => tactic.authorId == user.id;

  static bool canPublish(User user, Tactic tactic) => user.role == Role.creator && tactic.authorId == user.id;

  static bool canModerate(User user) => user.role == Role.admin;

  static bool canEdit(User user, Tactic tactic) => user.role == Role.admin || tactic.authorId == user.id;

  static bool canUseMobile(User user) => user.role == Role.user || user.role == Role.creator;

  static bool canUseBackoffice(User user) => user.role == Role.creator || user.role == Role.admin;
}

List<Tactic> visibleTactics(Iterable<Tactic> tactics, User? user, {required SetId set}) =>
    tactics
        .where(
          (t) =>
              t.authorId == user?.id ||
              t.set == set && (user == null ? t.status is Published : AccessPolicy.canView(user, t)),
        )
        .toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

Result<Tactic> archiveTactic(Tactic tactic, {required User by, required DateTime now}) {
  if (!AccessPolicy.canArchive(by, tactic)) return const Failure(NotAllowed());
  final next = Archived(at: now.toUtc());
  if (!canTransition(tactic.status, next)) return Failure(InvalidTransition(from: tactic.status, to: next));
  return Success(tactic.copyWith(status: next, updatedAt: now.toUtc()));
}

Result<Tactic> publishTactic(Tactic tactic, {required User by, required DateTime now}) {
  if (!AccessPolicy.canPublish(by, tactic)) return const Failure(NotAllowed());
  if (tactic.status is Hidden) return const Failure(HiddenByAdmin());
  final next = Published(at: now.toUtc());
  if (!canTransition(tactic.status, next)) return Failure(InvalidTransition(from: tactic.status, to: next));
  return Success(tactic.copyWith(status: next, updatedAt: now.toUtc()));
}

Result<Tactic> hideTactic(Tactic tactic, {required User by, required HideReason reason, required DateTime now}) {
  if (!AccessPolicy.canModerate(by)) return const Failure(NotAllowed());
  final next = Hidden(reason: reason, by: by.id, at: now.toUtc());
  if (!canTransition(tactic.status, next)) return Failure(InvalidTransition(from: tactic.status, to: next));
  return Success(tactic.copyWith(status: next, updatedAt: now.toUtc()));
}

Result<Tactic> restoreTactic(Tactic tactic, {required User by, required DateTime now}) {
  if (!AccessPolicy.canModerate(by)) return const Failure(NotAllowed());
  final next = Published(at: now.toUtc());
  if (tactic.status is! Hidden) return Failure(InvalidTransition(from: tactic.status, to: next));
  return Success(tactic.copyWith(status: next, updatedAt: now.toUtc()));
}

Result<Tactic> editTactic(
  Tactic tactic, {
  required User by,
  required String title,
  required String description,
  required List<TacticVariant> variants,
  required DateTime now,
}) {
  if (!AccessPolicy.canEdit(by, tactic)) return const Failure(NotAllowed());
  if (tactic.status is Archived) return const Failure(TacticArchived());
  return switch (Tactic.parseTitle(title)) {
    Failure(:final error) => Failure(error),
    _ when !_boardsFilled(variants) => const Failure(EmptyBoard()),
    Success(value: final title) => Success(
      tactic.copyWith(title: title, description: description.trim(), variants: variants, updatedAt: now.toUtc()),
    ),
  };
}

Result<Tactic> draftTactic({
  required TacticId id,
  required SetId set,
  required User by,
  required String title,
  required List<TacticVariant> variants,
  required DateTime now,
}) => switch (Tactic.parseTitle(title)) {
  Failure(:final error) => Failure(error),
  _ when !_boardsFilled(variants) => const Failure(EmptyBoard()),
  Success(value: final title) => Success(
    Tactic(
      id: id,
      authorId: by.id,
      authorName: by.name,
      title: title,
      description: '',
      carry: variants.first.lineup.carry!,
      set: set,
      status: const Draft(),
      updatedAt: now.toUtc(),
      variants: variants,
    ),
  ),
};

Result<TacticId> deleteDraft(Tactic tactic, {required User by}) {
  if (tactic.authorId != by.id || tactic.status is! Draft) return const Failure(NotAllowed());
  return Success(tactic.id);
}

bool sameIntent(Tactic stored, Tactic wanted) =>
    switch ((stored.status, wanted.status)) {
      (Hidden(:final reason, :final by), Hidden(reason: final wantedReason, by: final wantedBy)) =>
        reason == wantedReason && by == wantedBy,
      (final kept, final asked) => kept.kind == asked.kind,
    } &&
    stored.copyWith(status: wanted.status, updatedAt: wanted.updatedAt) == wanted;

bool _boardsFilled(List<TacticVariant> variants) =>
    variants.isNotEmpty && variants.every((v) => v.lineup.placements.isNotEmpty);

bool mayEdit(Tactic tactic, User user) => AccessPolicy.canEdit(user, tactic) && tactic.status is! Archived;

Result<TierList> placeTactic(
  TierList tierList,
  Tactic tactic, {
  required Tier? tier,
  required Iterable<Tactic> tactics,
  required User by,
}) {
  if (!AccessPolicy.canModerate(by)) return const Failure(NotAllowed());
  if (tactic.status is! Published || tactic.set != tierList.patch.set) return const Failure(NotPlaceable());
  if (tier == Tier.s && _takenInS(tierList, tactics, besides: tactic.id) >= TierList.sCapacity) {
    return const Failure(TierFull(Tier.s, max: TierList.sCapacity));
  }
  return Success(tierList.place(tactic.id, tier));
}

Result<TierList> startPatch(TierList current, PatchId next, {required User by}) {
  if (!AccessPolicy.canModerate(by)) return const Failure(NotAllowed());
  final (wanted, now) = (_version(next), _version(current.patch));
  if (wanted == null || now == null || !_newer(wanted, now)) return const Failure(InvalidPatch());
  return Success(TierList(patch: next, placements: next.set == current.patch.set ? current.placements : const []));
}

(int, int, String)? _version(PatchId id) =>
    switch (RegExp(r'^([1-9]\d*)\.(0|[1-9]\d*)([a-z]?)$').firstMatch(id.value)) {
      final match? => (int.parse(match[1]!), int.parse(match[2]!), match[3]!),
      null => null,
    };

bool _newer((int, int, String) a, (int, int, String) b) =>
    a.$1 != b.$1 ? a.$1 > b.$1 : (a.$2 != b.$2 ? a.$2 > b.$2 : a.$3.compareTo(b.$3) > 0);

int _takenInS(TierList tierList, Iterable<Tactic> tactics, {required TacticId besides}) {
  final archived = {
    for (final tactic in tactics)
      if (tactic.status is Archived) tactic.id,
  };
  return tierList.placements
      .where((p) => p.tier == Tier.s && p.tactic != besides && !archived.contains(p.tactic))
      .length;
}

Set<Tier?> placeableTiers(TierList tierList, Tactic tactic, Iterable<Tactic> tactics, User user) => {
  for (final tier in [...Tier.values, null])
    if (placeTactic(tierList, tactic, tier: tier, tactics: tactics, by: user).isSuccess) tier,
};

final _anyReason = HideReason.parse('x' * HideReason.minLength).valueOrNull!;

Set<TacticAction> allowedActions(Tactic tactic, User user, {required DateTime now}) => {
  if (archiveTactic(tactic, by: user, now: now).isSuccess) TacticAction.archive,
  if (publishTactic(tactic, by: user, now: now).isSuccess) TacticAction.publish,
  if (hideTactic(tactic, by: user, reason: _anyReason, now: now).isSuccess) TacticAction.hide,
  if (restoreTactic(tactic, by: user, now: now).isSuccess) TacticAction.restore,
};
