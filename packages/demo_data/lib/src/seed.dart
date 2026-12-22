import 'package:domain/domain.dart';

import 'set19/catalog.dart' show set19Catalog;
import 'set19/tactics.dart';

const seedCatalogs = [set19Catalog];

List<Tactic> seedTactics(DateTime now) => set19Tactics(now);
