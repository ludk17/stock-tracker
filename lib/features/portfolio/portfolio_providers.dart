import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/db/database.dart';
import '../../data/db/db_portfolio_repository.dart';
import '../../data/db/market_store.dart';
import '../../data/portfolio_repository.dart';
import '../../domain/models/models.dart';

/// The SQLite database on the device. Tests override it with an in-memory
/// one.
final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase.open();
  ref.onDispose(db.close);
  return db;
});

/// The single place that decides which repository the app uses.
final portfolioRepositoryProvider = Provider<PortfolioRepository>(
  (ref) => DbPortfolioRepository(ref.watch(databaseProvider)),
);

final marketStoreProvider = Provider<MarketStore>(
  (ref) => MarketStore(ref.watch(databaseProvider)),
);

final portfoliosProvider = FutureProvider<List<Portfolio>>(
  (ref) => ref.watch(portfolioRepositoryProvider).portfolios(),
);

class SelectedScope extends Notifier<PortfolioScope> {
  @override
  PortfolioScope build() => const AllPortfolios();
  void select(PortfolioScope scope) => state = scope;
}

final selectedScopeProvider = NotifierProvider<SelectedScope, PortfolioScope>(
  SelectedScope.new,
);

class SelectedRange extends Notifier<ChartRange> {
  @override
  ChartRange build() => ChartRange.d1;
  void select(ChartRange range) => state = range;
}

final selectedRangeProvider = NotifierProvider<SelectedRange, ChartRange>(
  SelectedRange.new,
);

final overviewProvider = FutureProvider<PortfolioOverview>((ref) {
  final scope = ref.watch(selectedScopeProvider);
  final range = ref.watch(selectedRangeProvider);
  return ref.watch(portfolioRepositoryProvider).overview(scope, range);
});
