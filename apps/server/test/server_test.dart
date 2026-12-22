@Tags(['db'])
library;

import 'dart:convert';
import 'dart:io';

import 'package:api_contract/api_contract.dart';
import 'package:demo_data/demo_data.dart';
import 'package:http/http.dart' as http;
import 'package:postgres/postgres.dart';
import 'package:relic/relic.dart' show IOAdapter, RelicServer;
import 'package:server/server.dart';
import 'package:test/test.dart';
import 'package:use_cases/use_cases.dart' show SystemClock;

late Pool<void> database;
late RelicServer server;
late Uri base;
late String demoPassword;

Future<String> logIn(String login) async {
  final answer = await http.post(
    base.replace(path: ApiPaths.sessions),
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode(LoginDto(username: login, password: demoPassword).toJson()),
  );
  return SessionDto.fromJson(jsonDecode(answer.body) as Map<String, Object?>).token!;
}

Map<String, String> as(String token) => {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'};

Future<http.Response> place(String token, String id, String? tier) => http.put(
  base.replace(path: ApiPaths.tierPlacement(id)),
  headers: as(token),
  body: jsonEncode(TierChangeDto(tier: tier).toJson()),
);

Future<http.Response> hide(String token, String id) => http.post(
  base.replace(path: ApiPaths.hiding(id)),
  headers: as(token),
  body: jsonEncode(
    const HideDto(reason: 'Postava više ne radi na ovom patchu.', from: TacticStatusDto.published).toJson(),
  ),
);

String changedFrom(String kind) => jsonEncode(StatusChangeDto(from: kind).toJson());

Future<TacticDto> tactic(String token, String id) async {
  final answer = await http.get(base.replace(path: ApiPaths.tactic(id)), headers: as(token));
  return TacticDto.fromJson(bodyOf(answer));
}

Future<http.Response> edit(String token, TacticDto stored, List<PlacementDto> lineup) {
  final variant = stored.variants.first;
  final changes = TacticChangesDto(
    title: stored.title,
    description: stored.description,
    variants: [
      TacticVariantDto(
        name: variant.name,
        playstyle: variant.playstyle,
        difficulty: variant.difficulty,
        early: variant.early,
        lineup: lineup,
        flex: variant.flex,
        itemPriority: variant.itemPriority,
        tip: variant.tip,
        stageTips: variant.stageTips,
      ),
    ],
    basedOn: stored.updatedAt,
  );
  return http.put(
    base.replace(path: ApiPaths.tactic(stored.id)),
    headers: as(token),
    body: jsonEncode(changes.toJson()),
  );
}

Map<String, Object?> bodyOf(http.Response response) => jsonDecode(response.body) as Map<String, Object?>;

Object? codeOf(http.Response response) => bodyOf(response)['code'];

Future<void> migrateWithDbmate(Uri databaseUrl) async {
  final insideCompose = databaseUrl.replace(host: 'db', port: 5432, path: '/tft_insights_test');
  final result = await Process.run(
    'docker',
    ['compose', 'run', '--rm', '-e', 'DATABASE_URL=$insideCompose', 'migrate'],
    workingDirectory: '../..',
    runInShell: true,
  );
  if (result.exitCode != 0) throw StateError('dbmate failed: ${result.stderr}');
}

void main() {
  setUpAll(() async {
    final config = ServerConfig.fromEnvironment(serverEnvironment());
    demoPassword = config.demoPassword!;
    final admin = Pool<void>.withUrl(config.databaseUrl);
    await admin.execute('DROP DATABASE IF EXISTS tft_insights_test WITH (FORCE)');
    await admin.execute('CREATE DATABASE tft_insights_test');
    await admin.close();
    database = Pool<void>.withUrl(Uri.parse(config.databaseUrl).replace(path: '/tft_insights_test').toString());
    await migrateWithDbmate(Uri.parse(config.databaseUrl));
    await seedDemoData(database, now: DateTime.now().toUtc(), demoPassword: demoPassword);
    await importMatches(database, FakeMatchSource(File('fixtures/matches.json')));
    final handlers = TacticHandlers(tactics: PostgresTactics(database), clock: const SystemClock());
    final sessions = SessionHandlers(
      accounts: AccountStore(database),
      secret: config.jwtSecret,
      ttl: const Duration(hours: 1),
    );
    server = RelicServer(() => IOAdapter.bind(InternetAddress.loopbackIPv4, port: 0));
    await server.mountAndStart(
      buildHandler(
        handlers,
        sessions,
        idempotency: IdempotencyKeys(database, clock: const SystemClock()),
        corsOrigins: const [],
      ),
    );
    base = Uri.parse('http://localhost:${server.port}');
  });

  tearDownAll(() async {
    await server.close();
    await database.close();
  });

  test('two admins putting a comp into the last place in S at the same moment: exactly one gets it', () async {
    final ana = await logIn('ana');
    final ivana = await logIn('admin2');
    expect((await place(ana, 't-37', 's')).statusCode, 200);

    final answers = await Future.wait([place(ana, 't-35', 's'), place(ivana, 't-36', 's')]);

    expect(answers.map((answer) => answer.statusCode), unorderedEquals([200, 409]));
    final refused = bodyOf(answers.firstWhere((answer) => answer.statusCode == 409));
    expect(refused, containsPair('code', ErrorCodes.tierFull));
    expect(refused, containsPair('max', 3));
    final tierList = TierListDto.fromJson(bodyOf(await http.get(base.replace(path: ApiPaths.tierList))));
    expect(tierList.placements.where((placement) => placement.tier == 's'), hasLength(3));
  });

  test('two admins hiding the same comp at once: one wins, the other is told it already changed', () async {
    final ana = await logIn('ana');
    final ivana = await logIn('admin2');

    final answers = await Future.wait([hide(ana, 't-34'), hide(ivana, 't-34')]);

    expect(answers.map((answer) => answer.statusCode), unorderedEquals([200, 409]));
    expect(
      bodyOf(answers.firstWhere((answer) => answer.statusCode == 409)),
      containsPair('code', ErrorCodes.invalidTransition),
    );
  });

  test(
    'a player may neither hide a comp nor learn that a draft exists, and a creator may not archive the comp of another',
    () async {
      final player = await logIn('korisnik1');
      final hidden = await hide(player, 't-37');
      final placed = await place(player, 't-32', 'a');
      final archived = await http.post(
        base.replace(path: ApiPaths.archive('t-37')),
        headers: as(await logIn('luka')),
        body: changedFrom(TacticStatusDto.published),
      );

      expect([hidden.statusCode, placed.statusCode, archived.statusCode], [403, 404, 403]);
      expect(bodyOf(archived), containsPair('code', ErrorCodes.notAllowed));
    },
  );

  test('a unit with four items sent around the app is refused by the same rule as in the app', () async {
    final marko = await logIn('marko');
    final stored = await tactic(marko, 't-37');
    final [first, ...rest] = stored.variants.first.lineup;
    final overloaded = PlacementDto(
      row: first.row,
      column: first.column,
      unit: UnitDto(
        champion: first.unit.champion,
        stars: first.unit.stars,
        items: List.filled(4, stored.variants.first.itemPriority.first),
      ),
    );

    final answer = await edit(marko, stored, [overloaded, ...rest]);

    expect(answer.statusCode, 422);
    expect(bodyOf(answer), containsPair('code', ErrorCodes.tooManyItems));
    expect(bodyOf(answer), containsPair('max', 3));
  });

  test('a champion the catalog lacks or with a changed name or cost is refused; the stored board is saved', () async {
    final marko = await logIn('marko');
    final stored = await tactic(marko, 't-37');
    final [first, ...rest] = stored.variants.first.lineup;
    PlacementDto withChampion(ChampionDto champion) => PlacementDto(
      row: first.row,
      column: first.column,
      unit: UnitDto(champion: champion, stars: first.unit.stars, items: first.unit.items),
    );
    final carry = first.unit.champion;

    final unknown = await edit(marko, stored, [
      withChampion(const ChampionDto(id: 'TFT_Fake', name: 'Fake', cost: 9)),
      ...rest,
    ]);
    final renamed = await edit(marko, stored, [
      withChampion(ChampionDto(id: carry.id, name: 'Lažni', cost: 1)),
      ...rest,
    ]);
    final kept = await edit(marko, stored, stored.variants.first.lineup);

    expect([unknown.statusCode, renamed.statusCode, kept.statusCode], [400, 400, 200]);
    expect(bodyOf(unknown), containsPair('code', ErrorCodes.badRequest));
  });

  test('the catalog is the current set unless another set is asked for', () async {
    Future<Map<String, Object?>> catalog([String? set]) async =>
        bodyOf(await http.get(base.replace(path: ApiPaths.catalog, queryParameters: {'set': ?set})));
    Set<String> champions(Map<String, Object?> json) => {
      for (final champion in CatalogDto.fromJson(json).champions) champion.id,
    };

    expect(champions(await catalog()), {for (final champion in set19Catalog.champions) champion.id.value});
    expect(await catalog('17'), {'set': '17', 'champions': <Object?>[], 'items': <Object?>[]});
  });

  test('a comp moved twice in one patch shows one move from where the patch began, and none once back', () async {
    final ana = await logIn('ana');
    Future<TierMoveDto?> moveOf(String id) async {
      final answer = await http.get(base.replace(path: ApiPaths.patches));
      final current = PatchDto.fromJson((jsonDecode(answer.body) as List<Object?>).first! as Map<String, Object?>);
      return current.moves.where((move) => move.tacticId == id).firstOrNull;
    }

    final tierList = TierListDto.fromJson(bodyOf(await http.get(base.replace(path: ApiPaths.tierList))));
    final start = tierList.placements.firstWhere((placement) => placement.tacticId == 't-42').tier;
    final other = start == 'b' ? 'c' : 'b';
    await place(ana, 't-42', 'situational');
    await place(ana, 't-42', other);
    final moved = await moveOf('t-42');
    await place(ana, 't-42', start);
    final back = await moveOf('t-42');

    expect([moved?.from, moved?.to], [start, other]);
    expect(back, isNull);
  });

  test('another creator neither sees nor deletes a draft, and its author deletes it', () async {
    final luka = await logIn('luka');
    final marko = await logIn('marko');
    final draft = base.replace(path: ApiPaths.tactic('t-31'));

    final seen = await http.get(draft, headers: as(luka));
    final deletedByLuka = await http.delete(draft, headers: as(luka));
    final deletedByMarko = await http.delete(draft, headers: as(marko));

    expect([seen.statusCode, deletedByLuka.statusCode, deletedByMarko.statusCode], [404, 404, 204]);
  });

  test('the public list serves a visitor but refuses a token the server did not issue as expired', () async {
    final tactics = base.replace(path: ApiPaths.tactics);

    final visitor = await http.get(tactics);
    final forged = await http.get(tactics, headers: as('abc.def.ghi'));

    expect([visitor.statusCode, forged.statusCode], [200, 401]);
    expect(bodyOf(forged), containsPair('code', ErrorCodes.sessionExpired));
  });

  test('a repeated change with the same Idempotency-Key gets the first answer, even after another change', () async {
    final marko = {...as(await logIn('marko')), ApiHeaders.idempotencyKey: 'publish-t-32'};
    final publication = base.replace(path: ApiPaths.publication('t-32'));

    final fromDraft = changedFrom(TacticStatusDto.draft);
    final first = await http.post(publication, headers: marko, body: fromDraft);
    await hide(await logIn('ana'), 't-32');
    final repeated = await http.post(publication, headers: marko, body: fromDraft);
    final withoutKey = await http.post(publication, headers: as(await logIn('marko')), body: fromDraft);

    expect([first.statusCode, repeated.statusCode, withoutKey.statusCode], [200, 200, 409]);
    expect(repeated.body, first.body);
    expect(repeated.headers['idempotent-replayed'], 'true');
    expect((await tactic(await logIn('ana'), 't-32')).status.kind, TacticStatusDto.hidden);
  });

  test('one key is one request: another request is refused, a running one waits, an abandoned one runs', () async {
    final token = await logIn('marko');
    final headers = {...as(token), ApiHeaders.idempotencyKey: 'edit-t-33'};
    final key = {'key': 'edit-t-33'};
    final stored = await tactic(token, 't-33');
    final changes = TacticChangesDto(
      title: 'Nacrt za kasnu igru',
      description: '',
      variants: stored.variants,
      basedOn: stored.updatedAt,
    );
    Future<http.Response> edit() => http.put(
      base.replace(path: ApiPaths.tactic('t-33')),
      headers: headers,
      body: jsonEncode(changes.toJson()),
    );

    final first = await edit();
    final other = await http.post(base.replace(path: ApiPaths.archive('t-33')), headers: headers);
    await database.execute(
      Sql.named('UPDATE idempotency_keys SET status = NULL, body = NULL WHERE key = @key'),
      parameters: key,
    );
    final running = await edit();
    await database.execute(
      Sql.named("UPDATE idempotency_keys SET created_at = now() - interval '2 minutes' WHERE key = @key"),
      parameters: key,
    );
    final abandoned = await edit();

    expect([first, other, running, abandoned].map((answer) => answer.statusCode), [200, 422, 409, 200]);
    expect([codeOf(other), codeOf(running)], [ErrorCodes.idempotencyKeyReused, ErrorCodes.idempotencyKeyInUse]);
    expect(TacticDto.fromJson(bodyOf(abandoned)).title, 'Nacrt za kasnu igru');
  });

  test(
    'an archive and a hide of the same comp at once: the first wins, the other is told it already changed',
    () async {
      final marko = await logIn('marko');
      final ana = await logIn('ana');

      final answers = await Future.wait([
        http.post(
          base.replace(path: ApiPaths.archive('t-36')),
          headers: as(marko),
          body: changedFrom(TacticStatusDto.published),
        ),
        hide(ana, 't-36'),
      ]);

      expect(answers.map((answer) => answer.statusCode), unorderedEquals([200, 409]));
      expect(
        bodyOf(answers.firstWhere((answer) => answer.statusCode == 409)),
        containsPair('code', ErrorCodes.invalidTransition),
      );
    },
  );

  test('two edits made on the same version: the first is kept, the second is told the comp was edited', () async {
    final marko = await logIn('marko');
    final stored = await tactic(marko, 't-37');
    final [first, ...rest] = stored.variants.first.lineup;

    final kept = await edit(marko, stored, rest);
    final late = await edit(marko, stored, [first]);

    expect([kept.statusCode, late.statusCode], [200, 409]);
    expect(bodyOf(late), containsPair('code', ErrorCodes.editedMeanwhile));
    expect((await tactic(marko, 't-37')).variants.first.lineup, hasLength(rest.length));
  });

  test('archiving an archived comp again is the same intent and keeps the time of the first archive', () async {
    final marko = await logIn('marko');
    final archive = base.replace(path: ApiPaths.archive('t-39'));

    final first = await http.post(archive, headers: as(marko), body: changedFrom(TacticStatusDto.hidden));
    final again = await http.post(archive, headers: as(marko), body: changedFrom(TacticStatusDto.hidden));

    expect([first.statusCode, again.statusCode], [200, 200]);
    expect(TacticDto.fromJson(bodyOf(again)).status.toJson(), TacticDto.fromJson(bodyOf(first)).status.toJson());
  });

  test('an archive made on a published comp is refused once the comp has been hidden since', () async {
    final marko = await logIn('marko');
    await hide(await logIn('ana'), 't-35');

    final archived = await http.post(
      base.replace(path: ApiPaths.archive('t-35')),
      headers: as(marko),
      body: changedFrom(TacticStatusDto.published),
    );

    expect(archived.statusCode, 409);
    expect(codeOf(archived), ErrorCodes.invalidTransition);
    expect((await tactic(marko, 't-35')).status.kind, TacticStatusDto.hidden);
  });

  test('the matches from the source are stored once, however often the server starts', () async {
    await importMatches(database, FakeMatchSource(File('fixtures/matches.json')));

    final rows = await database.execute(
      "SELECT id, data -> 'boards' -> 0 -> 'placement' FROM matches ORDER BY played_at DESC",
    );

    expect(rows.map((row) => row[0]), ['EUN1_3810452291', 'EUN1_3810398874', 'EUN1_3810331507']);
    expect(rows.first[1], 1);
  });
  test('an admin starts a patch that keeps the list, then a set that starts empty and drops the old patches', () async {
    final ana = await logIn('ana');
    Future<http.Response> start(String token, String id) => http.post(
      base.replace(path: ApiPaths.patches),
      headers: as(token),
      body: jsonEncode(
        NewPatchDto(
          id: id,
          notes: const [PatchNoteDto(change: 'buff', text: 'Jinx: više štete.')],
        ).toJson(),
      ),
    );
    Future<List<PatchDto>> patches() async => [
      for (final patch in jsonDecode((await http.get(base.replace(path: ApiPaths.patches))).body) as List<Object?>)
        PatchDto.fromJson(patch! as Map<String, Object?>),
    ];
    final before = TierListDto.fromJson(bodyOf(await http.get(base.replace(path: ApiPaths.tierList))));

    expect((await start(await logIn('marko'), '19.3')).statusCode, 403);
    expect(codeOf(await start(ana, '19.2')), ErrorCodes.invalidPatch);
    final kept = await start(ana, '19.3');
    expect(kept.statusCode, 200);
    expect(
      TierListDto.fromJson(bodyOf(kept)).placements.map((p) => p.tacticId),
      before.placements.map((p) => p.tacticId),
    );
    expect((await patches()).map((patch) => patch.id), ['19.3', '19.2b', '19.2', '19.1c', '19.1b', '19.1']);
    expect((await patches()).first.notes.single.text, 'Jinx: više štete.');

    final emptied = TierListDto.fromJson(bodyOf(await start(ana, '20.1')));
    expect(emptied.patch, '20.1');
    expect(emptied.placements, isEmpty);
    expect((await patches()).map((patch) => patch.id), ['20.1']);
  });
}
