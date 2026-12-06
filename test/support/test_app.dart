import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stocks_tracker/data/db/database.dart';
import 'package:stocks_tracker/data/settings/api_key_store.dart';
import 'package:stocks_tracker/features/market/market_data_providers.dart';
import 'package:stocks_tracker/features/portfolio/portfolio_providers.dart';
import 'package:stocks_tracker/features/settings/settings_providers.dart';

/// A fresh database in memory, with the default "Principal" portfolio.
AppDatabase memoryDb() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  return AppDatabase(NativeDatabase.memory());
}

/// The app's providers on an in-memory database, without network or timers.
List<Override> testOverrides(AppDatabase db) => [
  databaseProvider.overrideWithValue(db),
  apiKeyStoreProvider.overrideWithValue(MemoryApiKeyStore()),
  marketSyncEnabledProvider.overrideWithValue(false),
];

/// An iPhone-sized view for widget tests.
void phoneView(WidgetTester tester) {
  tester.view.physicalSize = const Size(1179, 2556);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}
