import 'dart:async';
import 'dart:io';

import 'package:postgres/postgres.dart';
import 'package:relic/relic.dart' show IOAdapter, RelicServer;
import 'package:server/server.dart';
import 'package:use_cases/use_cases.dart' show SystemClock;

Future<void> main() async {
  final config = ServerConfig.fromEnvironment(serverEnvironment());
  final database = Pool<void>.withUrl(config.databaseUrl);
  await seedDemoData(database, now: DateTime.now().toUtc(), demoPassword: config.demoPassword);
  await importMatches(database, FakeMatchSource(File.fromUri(Platform.script.resolve('../fixtures/matches.json'))));
  final handlers = TacticHandlers(tactics: PostgresTactics(database), clock: const SystemClock());
  final sessions = SessionHandlers(
    accounts: AccountStore(database),
    secret: config.jwtSecret,
    ttl: config.sessionTtl,
    secureCookie: config.secureCookie,
  );
  final server = RelicServer(() => IOAdapter.bind(InternetAddress(config.host), port: config.port));
  await server.mountAndStart(
    buildHandler(
      handlers,
      sessions,
      idempotency: IdempotencyKeys(database, clock: const SystemClock()),
      corsOrigins: config.corsOrigins,
    ),
  );
  stdout.writeln('TFT Insights server on http://${config.host}:${config.port}');
  await _stopSignal();
  await server.close();
  await database.close();
}

Future<void> _stopSignal() async {
  final stop = Completer<void>();
  final subscriptions = [
    for (final signal in [ProcessSignal.sigint, if (!Platform.isWindows) ProcessSignal.sigterm])
      signal.watch().listen((_) => stop.isCompleted ? null : stop.complete()),
  ];
  await stop.future;
  for (final subscription in subscriptions) {
    await subscription.cancel();
  }
}
