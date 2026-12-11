import 'package:blocs/blocs.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:path_provider/path_provider.dart';
import 'package:ui/ui.dart';

import 'app.dart';
import 'data/local/local_database.dart';
import 'data/secure_token_store.dart';
import 'dependencies.dart';
import 'server_address.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting(serbianLatin);
  if (kDebugMode) Bloc.observer = ConsoleBlocObserver(debugPrint);
  runApp(
    TftInsightsApp(
      dependencies: AppDependencies.server(
        baseUri: serverAddress(),
        tokens: const SecureTokenStore(),
        database: LocalDatabase(
          driftDatabase(
            name: 'tft_insights',
            native: const DriftNativeOptions(databaseDirectory: getApplicationSupportDirectory),
          ),
        ),
      ),
    ),
  );
}
