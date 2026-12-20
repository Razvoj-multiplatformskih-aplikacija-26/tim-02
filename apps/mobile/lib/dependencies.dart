import 'package:api_client/api_client.dart';
import 'package:domain/domain.dart';
import 'package:use_cases/use_cases.dart';

import 'data/fake_sessions.dart';
import 'data/fake_tactics.dart';
import 'data/local/local_database.dart';
import 'data/local_first_catalog.dart';
import 'data/local_first_sessions.dart';
import 'data/local_first_tactics.dart';
import 'data/plugin_screen_awake.dart';

final class AppDependencies {
  AppDependencies({
    required this.clock,
    required TacticsFeed feed,
    required TacticRepository tactics,
    required CatalogRepository catalog,
    required SessionRepository sessions,
    ScreenAwake? screen,
    this.queuesChanges = false,
    this.fakeTactics,
    this.fakeSessions,
  }) : watchTactics = WatchTactics(feed: feed),
       refreshTactics = RefreshTactics(feed: feed),
       acknowledgeRejection = AcknowledgeRejection(feed: feed),
       changeTacticStatus = ChangeTacticStatus(tactics: tactics, clock: clock),
       placeTactic = PlaceTactic(tactics: tactics),
       getCatalog = GetCatalog(catalog: catalog),
       saveDraft = SaveDraft(tactics: tactics, clock: clock),
       deleteDraft = DeleteDraft(tactics: tactics),
       logIn = LogIn(sessions: sessions),
       restoreSession = RestoreSession(sessions: sessions),
       logOut = LogOut(sessions: sessions),
       keepScreenOn = KeepScreenOn(screen: screen ?? PluginScreenAwake()),
       sessionExpirations = sessions.expirations;

  factory AppDependencies.server({
    required Uri baseUri,
    required TokenStore tokens,
    required LocalDatabase database,
    Clock clock = const SystemClock(),
  }) {
    final api = ApiClient(baseUri: baseUri, tokens: tokens);
    final remote = HttpTacticRepository(api);
    final catalog = LocalFirstCatalog(remote: HttpCatalogRepository(api), database: database);
    final tactics = LocalFirstTactics(
      remote: remote,
      sender: remote,
      catalog: catalog,
      database: database,
      clock: clock,
    );
    return AppDependencies(
      clock: clock,
      feed: tactics,
      tactics: tactics,
      catalog: catalog,
      sessions: LocalFirstSessions(remote: HttpSessionRepository(api), database: database),
      queuesChanges: true,
    );
  }

  factory AppDependencies.fake({
    Clock clock = const SystemClock(),
    Duration? latency,
    bool signedIn = true,
    ScreenAwake? screen,
  }) {
    final tactics = latency == null ? FakeTactics(clock: clock) : FakeTactics(clock: clock, latency: latency);
    final sessions = FakeSessions(marko, signedIn: signedIn);
    return AppDependencies(
      clock: clock,
      feed: OnlineTacticsFeed(tactics: tactics, clock: clock),
      tactics: tactics,
      catalog: tactics,
      sessions: sessions,
      fakeTactics: tactics,
      fakeSessions: sessions,
      screen: screen,
    );
  }

  static const marko = User(id: UserId('u-marko'), name: 'Marko', role: Role.creator);

  final Clock clock;
  final bool queuesChanges;
  final WatchTactics watchTactics;
  final RefreshTactics refreshTactics;
  final AcknowledgeRejection acknowledgeRejection;
  final ChangeTacticStatus changeTacticStatus;
  final PlaceTactic placeTactic;
  final GetCatalog getCatalog;
  final SaveDraft saveDraft;
  final DeleteDraft deleteDraft;
  final LogIn logIn;
  final RestoreSession restoreSession;
  final LogOut logOut;
  final KeepScreenOn keepScreenOn;
  final Stream<void> sessionExpirations;
  final FakeTactics? fakeTactics;
  final FakeSessions? fakeSessions;
}
