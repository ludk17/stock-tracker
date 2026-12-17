import 'dart:async';
import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/market/bcrp_fx_provider.dart';
import '../../data/market/bvl_provider.dart';
import '../../data/market/coingecko_provider.dart';
import '../../data/market/finnhub_provider.dart';
import '../../data/market/history_service.dart';
import '../../data/market/massive_provider.dart';
import '../../data/market/logo_service.dart';
import '../../data/market/price_service.dart';
import '../../data/settings/api_key_store.dart';
import '../../domain/models/models.dart';
import '../asset_detail/asset_detail_providers.dart';
import '../portfolio/portfolio_providers.dart';
import '../search/search_providers.dart';
import '../settings/settings_providers.dart';
import '../transaction/transaction_providers.dart';
import '../watchlist/watchlist_providers.dart';

final priceServiceProvider = Provider<PriceService>((ref) {
  final client = ref.watch(httpClientProvider);
  final keys = ref.watch(apiKeyStoreProvider);
  final coinGecko = CoinGeckoProvider(
    client,
    () => keys.read(ApiKeyId.coingecko),
  );
  return PriceService(
    store: ref.watch(marketStoreProvider),
    providers: [
      FinnhubProvider(client, () => keys.read(ApiKeyId.finnhub)),
      BvlProvider(client),
      coinGecko,
    ],
    coinHistory: coinGecko,
  );
});

final logoServiceProvider = Provider<LogoService>((ref) {
  final keys = ref.watch(apiKeyStoreProvider);
  final client = ref.watch(httpClientProvider);
  return LogoService(
    db: ref.watch(databaseProvider),
    client: client,
    coinGecko: CoinGeckoProvider(client, () => keys.read(ApiKeyId.coingecko)),
  );
});

/// Every logo downloaded, by [logoKey]. Screens pass them to the avatars.
final logosProvider = FutureProvider<Map<String, AssetLogo>>(
  (ref) => ref.watch(logoServiceProvider).all(),
);

/// The logo of an asset, or null. Screens hand it to the avatars.
final logoOfProvider = Provider<AssetLogo? Function(Asset)>((ref) {
  final logos = ref.watch(logosProvider).value ?? const {};
  return (asset) => switch (logoKey(asset)) {
    final key? => logos[key],
    null => null,
  };
});

final historyServiceProvider = Provider<HistoryService>((ref) {
  final keys = ref.watch(apiKeyStoreProvider);
  return HistoryService(
    store: ref.watch(marketStoreProvider),
    massive: MassiveProvider(
      ref.watch(httpClientProvider),
      () => keys.read(ApiKeyId.massive),
    ),
  );
});

/// Progress of the price history download, for Ajustes.
class HistoryStatus {
  const HistoryStatus({
    this.running = false,
    this.done = 0,
    this.total = 0,
    this.error,
    this.at,
  });
  final bool running;
  final int done;
  final int total;
  final String? error;

  /// When the last run ended.
  final DateTime? at;
}

class HistorySync extends Notifier<HistoryStatus> {
  @override
  HistoryStatus build() => const HistoryStatus();

  /// Brings the history of the held US assets up to date (see
  /// [HistoryService]). Takes about 30 s per asset the first time, because
  /// of the free plan's limit; the charts fill in as it goes.
  ///
  /// With [again] (after a restore), a run already going is followed by a
  /// new pass: it chose its assets before the data changed.
  Future<void> run({bool again = false}) async {
    if (state.running) {
      if (again) _again = true;
      return;
    }
    state = const HistoryStatus(running: true);
    final market = ref.read(marketRefreshProvider.notifier);
    try {
      final result = await ref
          .read(historyServiceProvider)
          .sync(
            onProgress: (done, total) {
              state = HistoryStatus(running: true, done: done, total: total);
              if (done > 0) market.invalidateMarketViews();
            },
          );
      state = HistoryStatus(
        done: result.updated,
        total: result.updated + result.pending,
        error: result.error,
        at: DateTime.now(),
      );
    } catch (e) {
      state = HistoryStatus(error: '$e', at: DateTime.now());
    }
    if (_again) {
      _again = false;
      await run();
    }
  }

  bool _again = false;
}

final historySyncProvider = NotifierProvider<HistorySync, HistoryStatus>(
  HistorySync.new,
);

final fxServiceProvider = Provider<FxService>(
  (ref) => FxService(
    store: ref.watch(marketStoreProvider),
    provider: BcrpFxProvider(ref.watch(httpClientProvider)),
  ),
);

/// Whether the app talks to the price APIs on its own (startup, the 60 s
/// loop). Widget tests turn it off.
final marketSyncEnabledProvider = Provider<bool>((ref) => true);

final fxRateProvider = FutureProvider<FxRate?>(
  (ref) => ref.watch(marketStoreProvider).latestFx(),
);

/// The 60 s refresh (R-60): on by default, can be turned off in Ajustes.
class AutoRefresh extends AsyncNotifier<bool> {
  static const _key = 'auto_refresh';

  @override
  Future<bool> build() async =>
      await ref.watch(marketStoreProvider).setting(_key) != 'false';

  Future<void> set(bool on) async {
    await ref.read(marketStoreProvider).setSetting(_key, '$on');
    state = AsyncData(on);
  }
}

final autoRefreshProvider = AsyncNotifierProvider<AutoRefresh, bool>(
  AutoRefresh.new,
);

/// The state of the last price refresh, for the "Actualizado" line and the
/// warnings.
class RefreshStatus {
  const RefreshStatus({this.running = false, this.at, this.errors = const {}});
  final bool running;
  final DateTime? at;
  final Map<Market, String> errors;
}

class MarketRefresh extends Notifier<RefreshStatus> {
  @override
  RefreshStatus build() => const RefreshStatus();

  /// Refreshes prices and every view built on them. Calls made while a
  /// refresh runs are skipped.
  Future<void> refresh({bool force = false}) async {
    if (state.running) return;
    state = RefreshStatus(running: true, at: state.at, errors: state.errors);
    try {
      final result = await ref.read(priceServiceProvider).refresh(force: force);
      state = RefreshStatus(at: DateTime.now(), errors: result.errors);
      // After the prices, not with them: CoinGecko without a key refuses a
      // burst of requests.
      unawaited(syncLogos());
    } catch (e) {
      state = RefreshStatus(
        at: state.at,
        errors: {for (final m in Market.values) m: '$e'},
      );
    }
    invalidateMarketViews();
  }

  /// The pull-to-refresh of an asset's detail: its price now, then its
  /// history in the background (Massive's free plan spaces requests ~12 s
  /// apart, too long to hold the spinner). Returns an error to show, or
  /// null.
  Future<String?> refreshAsset(Asset asset) async {
    String? error;
    try {
      final result = await ref.read(priceServiceProvider).refreshAsset(asset);
      error = result.errors[asset.market];
    } catch (e) {
      error = '$e';
    }
    invalidateMarketViews();
    // The full sync of Ajustes is already fetching it; don't double up on
    // the rate limit.
    if (!ref.read(historySyncProvider).running) {
      unawaited(
        ref
            .read(historyServiceProvider)
            .sync(only: asset)
            .then((r) {
              if (r.updated > 0) invalidateMarketViews();
            })
            .catchError((Object _) {}),
      );
    }
    return error;
  }

  /// Downloads the logos still missing for the assets with movements. Runs
  /// after every refresh: with nothing missing it makes no request, and
  /// after a failure [LogoService] waits a few minutes.
  Future<void> syncLogos() async {
    try {
      final tracked = await ref.read(marketStoreProvider).trackedAssets();
      final fresh = await ref
          .read(logoServiceProvider)
          .sync(tracked.map((t) => t.asset));
      if (fresh) ref.invalidate(logosProvider);
    } catch (_) {
      // Logos are cosmetic: the avatars keep the initials.
    }
  }

  /// Fetches today's exchange rate if this is the first open of the day.
  Future<void> fxIfDue() async {
    if (await ref.read(fxServiceProvider).autoFetchIfDue()) {
      ref.invalidate(fxRateProvider);
      invalidateMarketViews();
    }
  }

  Future<FxFetch> fetchFx() async {
    final result = await ref.read(fxServiceProvider).fetchNow();
    ref.invalidate(fxRateProvider);
    invalidateMarketViews();
    return result;
  }

  Future<void> setManualFx(Decimal usdPen) async {
    await ref.read(fxServiceProvider).setManual(usdPen);
    ref.invalidate(fxRateProvider);
    invalidateMarketViews();
  }

  void invalidateMarketViews() {
    ref.invalidate(overviewProvider);
    ref.invalidate(assetDetailProvider);
    ref.invalidate(tradeContextProvider);
    ref.invalidate(portfolioCashProvider);
    ref.invalidate(watchlistProvider);
  }
}

final marketRefreshProvider = NotifierProvider<MarketRefresh, RefreshStatus>(
  MarketRefresh.new,
);
