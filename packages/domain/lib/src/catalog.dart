import 'package:equatable/equatable.dart';

import 'identifiers.dart';

final class Champion extends Equatable {
  const Champion({required this.id, required this.name, required this.cost});

  final ChampionId id;
  final String name;
  final int cost;

  @override
  List<Object?> get props => [id, name, cost];
}

final class Item extends Equatable {
  const Item({required this.id, required this.name});

  final ItemId id;
  final String name;

  @override
  List<Object?> get props => [id, name];
}

final class Catalog extends Equatable {
  const Catalog({required this.set, required this.champions, required this.items});

  final SetId set;
  final List<Champion> champions;
  final List<Item> items;

  @override
  List<Object?> get props => [set, champions, items];
}
