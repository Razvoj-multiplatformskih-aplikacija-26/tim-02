import 'package:demo_data/demo_data.dart';
import 'package:domain/domain.dart';
import 'package:test/test.dart';

void main() {
  final tactics = seedTactics(DateTime.utc(2026, 12, 21));

  test('gives every seeded tactic a variant with an early and a final board', () {
    for (final tactic in tactics) {
      expect(tactic.variants, isNotEmpty, reason: tactic.title);
      for (final variant in tactic.variants) {
        expect(variant.early.placements, isNotEmpty, reason: variant.name);
        expect(variant.lineup.placements, isNotEmpty, reason: variant.name);
      }
    }
  });

  test("builds each set's tactics only from that set's catalog", () {
    expect(tactics.map((tactic) => tactic.set).toSet(), {set19});
    for (final tactic in tactics) {
      final catalog = seedCatalogs.singleWhere((catalog) => catalog.set == tactic.set);
      for (final variant in tactic.variants) {
        final placed = [...variant.early.placements, ...variant.lineup.placements].map((placement) => placement.unit);
        for (final unit in [...placed, ...variant.flex]) {
          expect(catalog.champions, contains(unit.champion), reason: tactic.title);
          expect(unit.items, everyElement(isIn(catalog.items)), reason: tactic.title);
        }
        expect(variant.itemPriority, everyElement(isIn(catalog.items)), reason: tactic.title);
      }
    }
  });

  test("places only the current set's published and hidden tactics, at most three in S", () {
    final byId = {for (final tactic in tactics) tactic.id: tactic};
    for (final placement in seedTierList.placements) {
      final tactic = byId[placement.tactic]!;
      expect(tactic.set, seedTierList.patch.set, reason: tactic.title);
      expect(tactic.status, anyOf(isA<Published>(), isA<Hidden>()), reason: tactic.title);
    }
    expect(
      seedTierList.placements.where((placement) => placement.tier == Tier.s),
      hasLength(lessThanOrEqualTo(TierList.sCapacity)),
    );
    expect(seedPatches.first.id, seedTierList.patch);
  });
}
