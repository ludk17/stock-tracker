import 'package:drift/drift.dart';

import '../../domain/services/market_hours.dart';
import '../../domain/models/models.dart';
import 'database.dart';
import 'db_portfolio_repository.dart';

/// Prices, exchange rates and settings, as the price and FX services need
/// them.
class MarketStore {
  MarketStore(this._db);
  final AppDatabase _db;

  /// A new price point is saved only if the last one is at least this old,
  /// so the 60 s loop does not store one row per minute per asset.
  static const pointSpacing = Duration(minutes: 2);

  /// Assets with at least one movement, plus the favorites (R-34), with
  /// when their price was fetched.
  Future<List<({Asset asset, DateTime? fetchedAt})>> trackedAssets() async {
    final query = _db.selectOnly(_db.movements, distinct: true)
      ..addColumns([_db.movements.assetId])
      ..where(_db.movements.assetId.isNotNull());
    final ids = {
      for (final r in await query.get()) r.read(_db.movements.assetId)!,
      for (final w in await _db.select(_db.watchlist).get()) w.assetId,
    };
    if (ids.isEmpty) return [];
    final assets = await (_db.select(
      _db.assets,
    )..where((a) => a.id.isIn(ids))).get();
    final quotes = {
      for (final q in await (_db.select(
        _db.priceQuotes,
      )..where((q) => q.assetId.isIn(ids))).get())
        q.assetId: q.fetchedAt,
    };
    return [
      for (final a in assets) (asset: assetFromRow(a), fetchedAt: quotes[a.id]),
    ];
  }

  /// Saves [quote] as the asset's last price and, spaced by
  /// [pointSpacing], as a point of its history. The previous close becomes a
  /// point too, at the time it was set: without it, a day's change before
  /// the app had saved a whole day of prices would compare against the last
  /// trade price.
  Future<void> saveQuote(Asset asset, Quote quote, DateTime fetchedAt) async {
    final id = await upsertAsset(_db, asset);
    await _db
        .into(_db.priceQuotes)
        .insertOnConflictUpdate(
          PriceQuotesCompanion.insert(
            assetId: Value(id),
            price: quote.price,
            previousClose: Value(quote.previousClose),
            quotedAt: quote.quotedAt,
            fetchedAt: fetchedAt,
            source: QuoteSource.api,
          ),
        );
    if (quote.previousClose case final previous?) {
      final at = MarketHours.previousCloseTime(asset.market, quote.quotedAt);
      // A session's close has a fixed time, so saving it again changes
      // nothing. Crypto's "24 h ago" moves with every quote: it is saved
      // only where the history has no point in the hour before it.
      final covered =
          asset.market == Market.crypto &&
          await (_db.select(_db.pricePoints)
                    ..where(
                      (p) =>
                          p.assetId.equals(id) &
                          p.at.isBetweenValues(
                            at.subtract(const Duration(hours: 1)),
                            at,
                          ),
                    )
                    ..limit(1))
                  .getSingleOrNull() !=
              null;
      if (!covered) {
        await _db
            .into(_db.pricePoints)
            .insert(
              PricePointsCompanion.insert(assetId: id, at: at, price: previous),
              mode: InsertMode.insertOrIgnore,
            );
      }
    }
    final last =
        await (_db.select(_db.pricePoints)
              ..where((p) => p.assetId.equals(id))
              ..orderBy([(p) => OrderingTerm.desc(p.at)])
              ..limit(1))
            .getSingleOrNull();
    if (last == null || quote.quotedAt.difference(last.at) >= pointSpacing) {
      await _db
          .into(_db.pricePoints)
          .insertOnConflictUpdate(
            PricePointsCompanion.insert(
              assetId: id,
              at: quote.quotedAt,
              price: quote.price,
            ),
          );
    }
  }

  /// Adds history points (e.g. backfilled from an API); existing ones stay.
  Future<void> savePoints(Asset asset, List<PricePoint> points) async {
    final id = await upsertAsset(_db, asset);
    await _db.batch((b) {
      b.insertAll(_db.pricePoints, [
        for (final p in points)
          PricePointsCompanion.insert(assetId: id, at: p.time, price: p.value),
      ], mode: InsertMode.insertOrIgnore);
    });
  }

  /// Thins old history: older than 2 days keeps the last point of each
  /// hour, older than 60 days the last point of each day.
  Future<void> compactPoints(DateTime now) async {
    Future<void> thin(DateTime before, int bucketSeconds) =>
        _db.customStatement(
          '''
          DELETE FROM price_points
          WHERE at < ?1
            AND (asset_id, at) NOT IN (
              SELECT asset_id, MAX(at) FROM price_points
              WHERE at < ?1
              GROUP BY asset_id, at / ?2
            )
          ''',
          [before.millisecondsSinceEpoch ~/ 1000, bucketSeconds],
        );
    await thin(now.subtract(const Duration(days: 2)), 3600);
    await thin(now.subtract(const Duration(days: 60)), 86400);
  }

  // ── Exchange rate ─────────────────────────────────────────────────────

  Future<FxRate?> latestFx() => queryLatestFx(_db);

  Future<void> saveFx(FxRate rate, DateTime fetchedAt) => _db
      .into(_db.fxRates)
      .insertOnConflictUpdate(
        FxRatesCompanion.insert(
          base: 'USD',
          quote: 'PEN',
          rateDate: DateTime(rate.date.year, rate.date.month, rate.date.day),
          rate: rate.usdPen,
          source: rate.source,
          fetchedAt: fetchedAt,
        ),
      );

  // ── Settings ──────────────────────────────────────────────────────────

  Future<String?> setting(String key) async => (await (_db.select(
    _db.settings,
  )..where((s) => s.key.equals(key))).getSingleOrNull())?.value;

  Future<void> setSetting(String key, String value) => _db
      .into(_db.settings)
      .insertOnConflictUpdate(SettingsCompanion.insert(key: key, value: value));
}
