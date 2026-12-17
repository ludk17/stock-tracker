import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/models.dart';
import '../market/market_data_providers.dart';
import '../portfolio/portfolio_providers.dart';

/// The favorites with their prices (R-34). The market refresh invalidates
/// it, so it follows the 60 s loop like the holdings.
final watchlistProvider = FutureProvider<List<WatchItem>>(
  (ref) => ref.watch(portfolioRepositoryProvider).watchlist(),
);

final isWatchedProvider = FutureProvider.autoDispose.family<bool, Asset>(
  (ref, asset) => ref.watch(portfolioRepositoryProvider).isWatched(asset),
);

/// Adds and removes favorites, keeping the views in step.
final watchlistActionsProvider = Provider<WatchlistActions>(
  WatchlistActions.new,
);

class WatchlistActions {
  WatchlistActions(this._ref);
  final Ref _ref;

  Future<void> set(AssetQuote quote, {required bool on}) async {
    final repo = _ref.read(portfolioRepositoryProvider);
    if (on) {
      await repo.watch(quote);
    } else {
      await repo.unwatch(quote.asset);
    }
    _ref
      ..invalidate(watchlistProvider)
      ..invalidate(isWatchedProvider(quote.asset));
    if (!on || !_ref.read(marketSyncEnabledProvider)) return;
    // The search's price has no previous close: fetch a full quote now, so
    // the day's change shows without waiting for the next refresh.
    unawaited(
      _ref
          .read(marketRefreshProvider.notifier)
          .refreshAsset(quote.asset)
          .catchError((Object _) => null),
    );
  }
}
