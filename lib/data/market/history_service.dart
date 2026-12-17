import 'package:decimal/decimal.dart';

import '../../domain/models/models.dart';
import '../../domain/services/market_hours.dart';
import '../db/market_store.dart';
import 'massive_provider.dart';
import 'quote_provider.dart';

/// How a history sync went.
class HistorySyncResult {
  const HistorySyncResult({
    required this.updated,
    required this.pending,
    this.error,
  });

  /// Assets whose history was brought up to date.
  final int updated;

  /// Assets still behind (an error stopped the sync).
  final int pending;
  final String? error;
}

/// Fills the price history of the held US stocks and ETFs from Massive, so
/// every chart range uses real prices instead of the trade prices: the
/// daily closes of the last [years] (2 on the free plan) and hourly prices
/// of the last week, within the regular session. Each asset is synced at
/// most once per trading day; an asset already synced only fetches what
/// is new. Requests are spaced by [pause] to stay within the free plan's
/// 5 a minute. Without a key it does nothing.
class HistoryService {
  HistoryService({
    required this.store,
    required this.massive,
    DateTime Function()? now,
    Future<void> Function(Duration)? wait,
    this.pause = const Duration(seconds: 13),
  }) : _now = now ?? DateTime.now,
       _wait = wait ?? Future<void>.delayed;

  static const years = 2;
  static const hourlyDays = 7;

  final MarketStore store;
  final MassiveProvider massive;
  final Duration pause;
  final DateTime Function() _now;
  final Future<void> Function(Duration) _wait;

  /// The assets that [sync] would fetch now: the held ones, or just [only]
  /// (an asset's detail, held or not).
  Future<List<Asset>> due({Asset? only}) async {
    if (!await massive.hasKey()) return const [];
    final mark = _mark(_now());
    final candidates = only != null
        ? [only]
        : [for (final t in await store.trackedAssets()) t.asset];
    return [
      for (final a in candidates)
        if (a.market == Market.us && await store.setting(_key(a)) != mark) a,
    ];
  }

  Future<HistorySyncResult> sync({
    Asset? only,
    void Function(int done, int total)? onProgress,
  }) async {
    final assets = await due(only: only);
    var done = 0;
    var first = true;
    Future<List<({DateTime start, Decimal close})>> get(
      Asset a,
      String timespan,
      DateTime from,
      DateTime to,
    ) async {
      for (var attempt = 0; ; attempt++) {
        if (!first) await _wait(pause);
        first = false;
        try {
          return await massive.bars(
            a.symbol,
            timespan: timespan,
            from: from,
            to: to,
          );
        } on RateLimitedException {
          if (attempt > 0) rethrow;
          await _wait(const Duration(minutes: 1));
        }
      }
    }

    onProgress?.call(0, assets.length);
    for (final a in assets) {
      final now = _now();
      final since = DateTime.tryParse(await store.setting(_key(a)) ?? '');
      final dailyFrom =
          since?.subtract(const Duration(days: 3)) ??
          now.subtract(const Duration(days: 365 * years));
      final hourlyFrom = now.subtract(const Duration(days: hourlyDays));
      try {
        final points = <PricePoint>[
          // Today's bar while the session is open is not a close yet.
          for (final b in await get(a, 'day', dailyFrom, now))
            if (_dailyClose(b.start) case final at? when !at.isAfter(now))
              PricePoint(at, b.close),
        ];
        // The hourly prices are a bonus: if the plan refuses them, the
        // daily closes are still saved.
        try {
          for (final b in await get(a, 'hour', hourlyFrom, now)) {
            final at = _hourlyPoint(b.start);
            if (at != null && at.isBefore(now)) {
              points.add(PricePoint(at, b.close));
            }
          }
        } on RateLimitedException {
          rethrow;
        } on ProviderException {
          // Keep the daily closes.
        }
        await store.savePoints(a, points);
        await store.setSetting(_key(a), _mark(now));
        done++;
        onProgress?.call(done, assets.length);
      } on ProviderException catch (e) {
        return HistorySyncResult(
          updated: done,
          pending: assets.length - done,
          error: e.message,
        );
      }
    }
    return HistorySyncResult(updated: done, pending: 0);
  }

  /// A daily bar starts at midnight New York; its price is the close of
  /// that day's session.
  static DateTime? _dailyClose(DateTime start) => MarketHours.sessionOn(
    Market.us,
    start.add(const Duration(hours: 12)),
  )?.close;

  /// An hourly bar's price holds at its end, kept only within the regular
  /// session (the after-hours prices would differ from the official close).
  static DateTime? _hourlyPoint(DateTime start) {
    final s = MarketHours.sessionOn(Market.us, start);
    if (s == null) return null;
    final end = start.add(const Duration(hours: 1));
    if (!end.isAfter(s.open) || !start.isBefore(s.close)) return null;
    return end.isAfter(s.close) ? s.close : end;
  }

  /// The last close covered by a sync at [now]: a sync is due again once a
  /// new session has closed.
  static String _mark(DateTime now) =>
      (MarketHours.lastClose(Market.us, now) ?? now).toUtc().toIso8601String();

  static String _key(Asset a) => 'history:us:${a.symbol}';
}
