import 'package:decimal/decimal.dart';

import '../../domain/models/models.dart';
import '../../domain/services/market_hours.dart';
import '../db/market_store.dart';
import 'bcrp_fx_provider.dart';
import 'coingecko_provider.dart';
import 'quote_provider.dart';

/// What a price refresh did.
class RefreshResult {
  const RefreshResult({required this.updated, required this.errors});
  final int updated;

  /// Market → reason, for the markets that could not be refreshed. Their
  /// cached prices stay in use (R-63).
  final Map<Market, String> errors;
}

/// Keeps the cached prices of the held assets up to date (R-60 to R-64).
class PriceService {
  PriceService({
    required this.store,
    required this.providers,
    this.coinHistory,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final MarketStore store;
  final List<QuoteProvider> providers;

  /// Used once per coin to backfill its chart; null disables the backfill.
  final CoinGeckoProvider? coinHistory;
  final DateTime Function() _now;

  /// Fetches every held asset whose market is trading, or that has no
  /// price since the last close. With [force] (pull-to-refresh, the
  /// refresh button) fetches all of them.
  Future<RefreshResult> refresh({bool force = false}) async {
    final now = _now();
    final tracked = await store.trackedAssets();
    final errors = <Market, String>{};
    var updated = 0;
    for (final provider in providers) {
      final due = [
        for (final t in tracked)
          if (t.asset.market == provider.market &&
              (force ||
                  MarketHours.needsFetch(t.asset.market, t.fetchedAt, now)))
            t.asset,
      ];
      if (due.isEmpty) continue;
      try {
        final quotes = await provider.quotes(due);
        for (final a in due) {
          final q = quotes[a.id];
          if (q == null) continue;
          await store.saveQuote(a, q, now);
          updated++;
        }
        final missing = due.where((a) => !quotes.containsKey(a.id)).length;
        if (missing > 0) {
          errors[provider.market] = missing == 1
              ? 'Un activo no tiene precio en el proveedor'
              : '$missing activos no tienen precio en el proveedor';
        }
      } on ProviderException catch (e) {
        errors[provider.market] = e.message;
      } catch (_) {
        errors[provider.market] = 'No se pudieron actualizar los precios';
      }
    }
    await _backfillCrypto(tracked.map((t) => t.asset));
    return RefreshResult(updated: updated, errors: errors);
  }

  /// Fetches the price of one asset now, held or not (the pull-to-refresh
  /// of its detail), and backfills its chart if it is a coin.
  Future<RefreshResult> refreshAsset(Asset asset) async {
    final now = _now();
    final provider = providers
        .where((p) => p.market == asset.market)
        .firstOrNull;
    if (provider == null) return const RefreshResult(updated: 0, errors: {});
    final errors = <Market, String>{};
    var updated = 0;
    try {
      final q = (await provider.quotes([asset]))[asset.id];
      if (q == null) {
        errors[asset.market] = 'El activo no tiene precio en el proveedor';
      } else {
        await store.saveQuote(asset, q, now);
        updated = 1;
      }
    } on ProviderException catch (e) {
      errors[asset.market] = e.message;
    } catch (_) {
      errors[asset.market] = 'No se pudo actualizar el precio';
    }
    await _backfillCrypto([asset]);
    return RefreshResult(updated: updated, errors: errors);
  }

  /// Saves CoinGecko's history of each held coin once: hourly for the last
  /// 30 days and daily for the last year. Failures are retried on the next
  /// refresh.
  Future<void> _backfillCrypto(Iterable<Asset> assets) async {
    final api = coinHistory;
    if (api == null) return;
    for (final a in assets) {
      final ref = a.providerRef;
      if (a.market != Market.crypto || ref == null) continue;
      final flag = 'backfill:${a.id}';
      if (await store.setting(flag) != null) continue;
      try {
        await store.savePoints(a, await api.history(ref, 365));
        await store.savePoints(a, await api.history(ref, 30));
        await store.setSetting(flag, _now().toIso8601String());
      } catch (_) {
        // Rate limited or offline: the chart fills in on a later refresh.
      }
    }
  }

  /// Thins old price history; call once per app start.
  Future<void> compact() => store.compactPoints(_now());
}

/// USD/PEN: automatically at most once per calendar day, on the first app
/// open of that day; otherwise only when the user asks (R-66).
class FxService {
  FxService({
    required this.store,
    required this.provider,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final MarketStore store;
  final BcrpFxProvider provider;
  final DateTime Function() _now;

  static const _lastAutoFetch = 'fx_last_auto_fetch_date';

  /// Fetches today's rate if this is the first open of the day. Returns
  /// whether it fetched. A failure is retried on the next open.
  Future<bool> autoFetchIfDue() async {
    final now = _now();
    final today = _day(now);
    if (await store.setting(_lastAutoFetch) == today) return false;
    try {
      await store.saveFx(await provider.latest(now), now);
      await store.setSetting(_lastAutoFetch, today);
      return true;
    } catch (_) {
      return false;
    }
  }

  /// The refresh button. Throws [ProviderException] on failure.
  Future<FxFetch> fetchNow() async {
    final now = _now();
    final before = await store.latestFx();
    final rate = await provider.latest(now);
    await store.saveFx(rate, now);
    return FxFetch(
      rate: rate,
      newer: before == null || rate.date.isAfter(before.date),
    );
  }

  /// A rate typed by the user; it wins until a newer BCRP date arrives.
  Future<void> setManual(Decimal usdPen) {
    final now = _now();
    return store.saveFx(
      FxRate(usdPen: usdPen, date: now, source: FxSource.manual),
      now,
    );
  }

  static String _day(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
}

/// What the refresh button got: the BCRP's latest rate, and whether its
/// date is later than the rate in use before. The BCRP publishes with a
/// lag, so a refresh often brings the same date again.
class FxFetch {
  const FxFetch({required this.rate, required this.newer});
  final FxRate rate;
  final bool newer;
}
