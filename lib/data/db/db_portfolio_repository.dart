import 'package:decimal/decimal.dart';
import 'package:drift/drift.dart';

import '../../domain/models/ledger.dart';
import '../../domain/models/models.dart';
import '../../domain/models/movements.dart';
import '../../domain/services/history.dart';
import '../../domain/services/market_hours.dart';
import '../../domain/services/portfolio_math.dart';
import '../../domain/services/position_engine.dart';
import '../../domain/services/trade_preview.dart';
import '../portfolio_repository.dart';
import 'database.dart';

/// [PortfolioRepository] on the local SQLite database. Positions, cash and
/// history are always derived by replaying the movements (never stored).
class DbPortfolioRepository implements PortfolioRepository {
  DbPortfolioRepository(this._db, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _now;

  // ── Portfolios ────────────────────────────────────────────────────────

  @override
  Future<List<Portfolio>> portfolios() async {
    final rows =
        await (_db.select(_db.portfolios)
              ..where((p) => p.archivedAt.isNull())
              ..orderBy([(p) => OrderingTerm.asc(p.id)]))
            .get();
    return [for (final r in rows) Portfolio(id: '${r.id}', name: r.name)];
  }

  @override
  Future<Portfolio> createPortfolio(String name) async {
    final clean = name.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (clean.isEmpty) throw ArgumentError.value(name, 'name', 'vacío');
    final all = await _db.select(_db.portfolios).get();
    if (all.any((p) => p.name.toLowerCase() == clean.toLowerCase())) {
      throw DuplicatePortfolioException(clean);
    }
    final id = await _db
        .into(_db.portfolios)
        .insert(PortfoliosCompanion.insert(name: clean, createdAt: _now()));
    return Portfolio(id: '$id', name: clean);
  }

  // ── Views ─────────────────────────────────────────────────────────────

  @override
  Future<PortfolioOverview> overview(
    PortfolioScope scope,
    ChartRange range,
  ) async {
    final now = _now();
    final ledger = await _ledger(await _portfolioIds(scope));
    final usdPen = (await queryLatestFx(_db))?.usdPen;

    final firstEvent = ledger.firstEvent;
    final start = rangeStart(
      range,
      now,
      firstEvent: firstEvent,
      markets: [
        for (final e in ledger.byAsset.values)
          if (heldAt(e.movements, now) != Decimal.zero) e.asset.market,
      ],
    );
    final tracks = <AssetTrack>[];
    final holdings = <Holding>[];
    DateTime? oldestPrice;

    for (final entry in ledger.byAsset.entries) {
      final asset = entry.value.asset;
      final movements = entry.value.movements;
      final quote = await _quote(entry.key);
      final current = quote?.price ?? _lastTradePrice(movements);
      final track = AssetTrack(
        asset: asset,
        movements: movements,
        prices: await _points(entry.key, start),
        current: current,
      );
      tracks.add(track);

      final qty = heldAt(movements, now);
      if (qty == Decimal.zero) continue;
      Decimal usd(Decimal amount) =>
          toUsd(amount, asset.currency, usdPen: usdPen);
      final ({Decimal amount, Decimal pct}) change;
      if (range == ChartRange.all) {
        final position = computePosition(movements, current).summary;
        // Against the average cost, plus every net dividend received (the
        // other ranges add theirs too), in money and as a % of the cost.
        final gain = position.unrealized + position.dividendsNet;
        change = (
          amount: gain,
          pct: position.costBasis == Decimal.zero
              ? Decimal.zero
              : (gain / position.costBasis).toDecimal(
                  scaleOnInfinitePrecision: 10,
                ),
        );
      } else {
        // The % is the stock's own move over the range; the amount is what
        // the position made in it, buys counted from their price. Bought
        // at the year's low: down 20% YTD, yet a gain. "1D" starts at the
        // asset's own previous close.
        final from = range == ChartRange.d1
            ? MarketHours.dayReference(asset.market, now)
            : start;
        final before = track.priceAt(from, now);
        change = (
          amount: positionChange(track, from, now),
          pct: before == Decimal.zero
              ? Decimal.zero
              : ((current - before) / before).toDecimal(
                  scaleOnInfinitePrecision: 10,
                ),
        );
      }
      holdings.add(
        Holding(
          asset: asset,
          quantity: qty,
          price: current,
          marketValueUsd: usd(qty * current),
          changePct: change.pct,
          changeUsd: usd(change.amount),
        ),
      );
      final fetched = quote?.fetchedAt;
      if (fetched != null &&
          (oldestPrice == null || fetched.isBefore(oldestPrice))) {
        oldestPrice = fetched;
      }
    }

    final cash = ledger.cashAt(now);
    final cashUsd = cash.fold(
      Decimal.zero,
      (sum, c) => sum + toUsd(c.amount, c.currency, usdPen: usdPen),
    );
    final sorted = mergeAndSortHoldings(holdings);
    final total = sorted.fold(cashUsd, (sum, h) => sum + h.marketValueUsd);

    final history = firstEvent == null
        ? (values: <PricePoint>[], netFlows: <Decimal>[])
        : portfolioHistory(
            grid: timeGrid(start, now, maxPoints: _chartPoints(range)),
            now: now,
            tracks: tracks,
            cashMovements: ledger.cash,
            usdPen: usdPen,
          );

    return PortfolioOverview(
      totalValueUsd: total,
      cashUsd: cashUsd,
      cashByCurrency: cash,
      holdings: sorted,
      history: history.values,
      netFlowsUsd: history.netFlows,
      pricesUpdatedAt: oldestPrice,
    );
  }

  @override
  Future<AssetDetail> assetDetail(
    PortfolioScope scope,
    Asset asset,
    ChartRange range,
  ) async {
    final now = _now();
    final ids = await _portfolioIds(scope);
    final row = await _assetRow(asset);
    final movements = row == null
        ? <AssetMovement>[]
        : (await _ledger(ids)).byAsset[row.id]?.movements ?? [];
    final quote = row == null ? null : await _quote(row.id);
    final price = quote?.price ?? _lastTradePrice(movements);

    var series = const <PricePoint>[];
    if (row != null) {
      final first = await _firstPointTime(row.id);
      final start = rangeStart(
        range,
        now,
        firstEvent: range == ChartRange.all ? first : null,
        markets: [asset.market],
      );
      series = rangeSeries(await _points(row.id, start), start, now, price);
    }

    return AssetDetail(
      price: price,
      priceHistory: series.length < 2 ? const [] : series,
      position: computePosition(movements, price),
      portfolioNames: {
        for (final p in await _db.select(_db.portfolios).get())
          '${p.id}': p.name,
      },
    );
  }

  @override
  Future<MovementHistory> history(PortfolioScope scope) async {
    final ledger = await _ledger(await _portfolioIds(scope));
    final entries = <LedgerEntry>[];
    for (final MapEntry(key: assetId, value: e) in ledger.byAsset.entries) {
      // The price only feeds each buy's informative P&L.
      final price =
          (await _quote(assetId))?.price ?? _lastTradePrice(e.movements);
      for (final line in computePosition(e.movements, price).lines) {
        entries.add(TradeEntry(e.asset, line));
      }
    }
    entries
      ..addAll(ledger.cash.map(CashEntry.new))
      ..sort(newestEntryFirst);
    return MovementHistory(
      entries: entries,
      portfolioNames: {
        for (final p in await _db.select(_db.portfolios).get())
          '${p.id}': p.name,
      },
    );
  }

  // ── Assets and prices ─────────────────────────────────────────────────

  @override
  Future<void> registerAsset(AssetQuote quote) async {
    final id = await upsertAsset(_db, quote.asset);
    final now = _now();
    await _db
        .into(_db.priceQuotes)
        .insertOnConflictUpdate(
          PriceQuotesCompanion.insert(
            assetId: Value(id),
            price: quote.price,
            quotedAt: now,
            fetchedAt: now,
            source: QuoteSource.api,
          ),
        );
  }

  @override
  Future<Decimal> price(Asset asset) async {
    final row = await _assetRow(asset);
    final quote = row == null ? null : await _quote(row.id);
    if (quote != null) return quote.price;
    if (row == null) return Decimal.zero;
    final movements = (await _ledger(null)).byAsset[row.id]?.movements;
    return _lastTradePrice(movements ?? const []);
  }

  // ── Favorites ─────────────────────────────────────────────────────────

  @override
  Future<List<WatchItem>> watchlist() async {
    final now = _now();
    final rows = await (_db.select(_db.watchlist).join([
      innerJoin(_db.assets, _db.assets.id.equalsExp(_db.watchlist.assetId)),
    ])..orderBy([OrderingTerm.asc(_db.watchlist.addedAt)])).get();
    return [
      for (final r in rows)
        await _watchItem(assetFromRow(r.readTable(_db.assets)), now),
    ];
  }

  /// The day's change works as in the holdings' "1D": against the price at
  /// the market's previous close, from the stored history.
  Future<WatchItem> _watchItem(Asset asset, DateTime now) async {
    final id = (await _assetRow(asset))!.id;
    final quote = await _quote(id);
    final current = quote?.price ?? Decimal.zero;
    final reference = MarketHours.dayReference(asset.market, now);
    final track = AssetTrack(
      asset: asset,
      movements: const [],
      prices: await _points(id, reference),
      current: current,
    );
    final before = track.priceAt(reference, now);
    return WatchItem(
      asset: asset,
      price: current,
      quotedAt: quote?.quotedAt,
      dayChangePct: before == Decimal.zero || current == Decimal.zero
          ? Decimal.zero
          : ((current - before) / before).toDecimal(
              scaleOnInfinitePrecision: 10,
            ),
    );
  }

  @override
  Future<bool> isWatched(Asset asset) async {
    final row = await _assetRow(asset);
    if (row == null) return false;
    final item = await (_db.select(
      _db.watchlist,
    )..where((w) => w.assetId.equals(row.id))).getSingleOrNull();
    return item != null;
  }

  @override
  Future<void> watch(AssetQuote quote) async {
    final row = await _assetRow(quote.asset);
    // A held asset already has a price; don't overwrite it with the
    // search's, which may be older.
    if (row == null || await _quote(row.id) == null) {
      await registerAsset(quote);
    }
    final id = (await _assetRow(quote.asset))!.id;
    await _db
        .into(_db.watchlist)
        .insert(
          WatchlistCompanion.insert(assetId: Value(id), addedAt: _now()),
          mode: InsertMode.insertOrIgnore,
        );
  }

  @override
  Future<void> unwatch(Asset asset) async {
    final row = await _assetRow(asset);
    if (row == null) return;
    await (_db.delete(
      _db.watchlist,
    )..where((w) => w.assetId.equals(row.id))).go();
  }

  // ── Movements and cash ────────────────────────────────────────────────

  @override
  Future<List<AssetMovement>> movementsOf(
    String portfolioId,
    Asset asset,
  ) async {
    final row = await _assetRow(asset);
    if (row == null) return [];
    final ledger = await _ledger({int.parse(portfolioId)});
    return ledger.byAsset[row.id]?.movements ?? [];
  }

  @override
  Future<List<CashBalance>> cash(String portfolioId) async =>
      (await _ledger({int.parse(portfolioId)})).cashAt(null);

  @override
  Future<void> addMovement(Asset asset, AssetMovement movement) async {
    final existing = await movementsOf(movement.portfolioId, asset);
    // Throws OversellException if the movement is not valid.
    computePosition([...existing, movement], Decimal.zero);
    await _insertTrade(asset, movement);
  }

  Future<void> _insertTrade(Asset asset, AssetMovement movement) async {
    final assetId = await upsertAsset(_db, asset);
    final now = _now();
    await _db
        .into(_db.movements)
        .insert(
          _tradeRow(asset, movement).copyWith(
            assetId: Value(assetId),
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );
  }

  /// The columns of a buy, sell or dividend, without ids or timestamps.
  static MovementsCompanion _tradeRow(Asset asset, AssetMovement movement) {
    final isDividend = movement.type == MovementType.dividend;
    return MovementsCompanion(
      portfolioId: Value(int.parse(movement.portfolioId)),
      type: Value(switch (movement.type) {
        MovementType.buy => MovementKind.buy,
        MovementType.sell => MovementKind.sell,
        MovementType.dividend => MovementKind.dividend,
      }),
      occurredAt: Value(movement.occurredAt),
      quantity: Value(isDividend ? null : movement.quantity),
      unitPrice: Value(isDividend ? null : movement.unitPrice),
      fee: Value(movement.fee),
      currency: Value(asset.currency),
      amount: Value(isDividend ? movement.netAmount : null),
      taxWithheld: Value(isDividend ? movement.taxWithheld : null),
      note: Value(movement.note),
    );
  }

  /// The columns of a deposit, withdrawal or exchange, without timestamps.
  static MovementsCompanion _cashRow(CashMovement movement) =>
      MovementsCompanion(
        portfolioId: Value(int.parse(movement.portfolioId)),
        type: Value(switch (movement.type) {
          CashMovementType.deposit => MovementKind.deposit,
          CashMovementType.withdrawal => MovementKind.withdrawal,
          CashMovementType.exchange => MovementKind.exchange,
        }),
        occurredAt: Value(movement.occurredAt),
        fee: Value(Decimal.zero),
        currency: Value(movement.currency),
        amount: Value(movement.amount),
        counterCurrency: Value(movement.counterCurrency),
        counterAmount: Value(movement.counterAmount),
        note: Value(movement.note),
      );

  @override
  Future<void> updateMovement(Asset asset, AssetMovement movement) =>
      _db.transaction(() async {
        final old = await _movementRow(movement.id);
        if (old.assetId == null) {
          throw ArgumentError.value(movement.id, 'id', 'no es una operación');
        }
        await (_db.update(
          _db.movements,
        )..where((r) => r.id.equals(old.id))).write(
          _tradeRow(asset, movement).copyWith(updatedAt: Value(_now())),
        );
        // Both the portfolio it left and the one it is in now.
        for (final pid in {'${old.portfolioId}', movement.portfolioId}) {
          computePosition(await movementsOf(pid, asset), Decimal.zero);
        }
      });

  @override
  Future<void> updateCashMovement(CashMovement movement) async {
    if (movement.amount <= Decimal.zero) {
      throw ArgumentError.value(movement.amount, 'amount', 'debe ser > 0');
    }
    final old = await _movementRow(movement.id);
    if (old.assetId != null) {
      throw ArgumentError.value(
        movement.id,
        'id',
        'no es un movimiento de cash',
      );
    }
    await (_db.update(_db.movements)..where((r) => r.id.equals(old.id))).write(
      _cashRow(movement).copyWith(updatedAt: Value(_now())),
    );
  }

  @override
  Future<void> deleteMovement(String id) => _db.transaction(() async {
    final old = await _movementRow(id);
    await (_db.delete(_db.movements)..where((r) => r.id.equals(old.id))).go();
    final assetId = old.assetId;
    if (assetId == null) return;
    final asset = assetFromRow(
      await (_db.select(
        _db.assets,
      )..where((a) => a.id.equals(assetId))).getSingle(),
    );
    // Deleting a buy can leave a later sell without enough held.
    computePosition(
      await movementsOf('${old.portfolioId}', asset),
      Decimal.zero,
    );
  });

  Future<MovementRow> _movementRow(String id) => (_db.select(
    _db.movements,
  )..where((r) => r.id.equals(int.parse(id)))).getSingle();

  @override
  Future<void> addCashMovement(CashMovement movement) async {
    if (movement.amount <= Decimal.zero) {
      throw ArgumentError.value(movement.amount, 'amount', 'debe ser > 0');
    }
    await _insertCash(movement);
  }

  @override
  Future<void> importMovements({
    required List<({Asset asset, AssetMovement movement})> trades,
    required List<CashMovement> cash,
  }) => _db.transaction(() async {
    for (final c in cash) {
      if (c.amount <= Decimal.zero) {
        throw ArgumentError.value(c.amount, 'amount', 'debe ser > 0');
      }
      await _insertCash(c);
    }
    for (final t in trades) {
      await _insertTrade(t.asset, t.movement);
    }
    // Every position touched, replayed with what was already there: an
    // oversell anywhere rolls the whole import back.
    final touched = {for (final t in trades) (t.movement.portfolioId, t.asset)};
    for (final (pid, asset) in touched) {
      computePosition(await movementsOf(pid, asset), Decimal.zero);
    }
  });

  Future<void> _insertCash(CashMovement movement) async {
    final now = _now();
    await _db
        .into(_db.movements)
        .insert(
          _cashRow(
            movement,
          ).copyWith(createdAt: Value(now), updatedAt: Value(now)),
        );
  }

  // ── Helpers ───────────────────────────────────────────────────────────

  /// Points per range in the portfolio chart.
  static int _chartPoints(ChartRange range) => switch (range) {
    ChartRange.h1 => 61,
    ChartRange.d1 => 97,
    ChartRange.w1 => 169,
    ChartRange.m1 => 121,
    _ => 200,
  };

  /// Portfolio ids in [scope]; "Todos" covers the ones not archived.
  Future<Set<int>> _portfolioIds(PortfolioScope scope) async => switch (scope) {
    SinglePortfolio(:final portfolioId) => {int.parse(portfolioId)},
    AllPortfolios() => {for (final p in await portfolios()) int.parse(p.id)},
  };

  /// Every movement of [ids] (all portfolios when null), in replay order.
  Future<_Ledger> _ledger(Set<int>? ids) async {
    final query = _db.select(_db.movements)
      ..orderBy([
        (m) => OrderingTerm.asc(m.occurredAt),
        (m) => OrderingTerm.asc(m.id),
      ]);
    if (ids != null) query.where((m) => m.portfolioId.isIn(ids));
    final rows = await query.get();
    final assetIds = {for (final r in rows) ?r.assetId};
    final assets = {
      for (final a in await (_db.select(
        _db.assets,
      )..where((a) => a.id.isIn(assetIds))).get())
        a.id: assetFromRow(a),
    };
    return _Ledger.from(rows, assets);
  }

  Future<AssetRow?> _assetRow(Asset asset) =>
      (_db.select(_db.assets)..where(
            (a) =>
                a.market.equalsValue(asset.market) &
                a.symbol.equals(asset.symbol),
          ))
          .getSingleOrNull();

  Future<PriceQuoteRow?> _quote(int assetId) => (_db.select(
    _db.priceQuotes,
  )..where((q) => q.assetId.equals(assetId))).getSingleOrNull();

  /// Stored prices from the last one before [start] onwards, sorted.
  Future<List<PricePoint>> _points(int assetId, DateTime start) async {
    final before =
        await (_db.select(_db.pricePoints)
              ..where(
                (p) =>
                    p.assetId.equals(assetId) & p.at.isSmallerThanValue(start),
              )
              ..orderBy([(p) => OrderingTerm.desc(p.at)])
              ..limit(1))
            .getSingleOrNull();
    final after =
        await (_db.select(_db.pricePoints)
              ..where(
                (p) =>
                    p.assetId.equals(assetId) &
                    p.at.isBiggerOrEqualValue(start),
              )
              ..orderBy([(p) => OrderingTerm.asc(p.at)]))
            .get();
    return [
      if (before != null) PricePoint(before.at, before.price),
      for (final p in after) PricePoint(p.at, p.price),
    ];
  }

  Future<DateTime?> _firstPointTime(int assetId) async {
    final first =
        await (_db.select(_db.pricePoints)
              ..where((p) => p.assetId.equals(assetId))
              ..orderBy([(p) => OrderingTerm.asc(p.at)])
              ..limit(1))
            .getSingleOrNull();
    return first?.at;
  }

  /// Price of the latest buy or sell: the best guess before the first quote.
  static Decimal _lastTradePrice(List<AssetMovement> movements) {
    for (final m in movements.reversed) {
      // A gift at 0 is not a price.
      if (m.type != MovementType.dividend && m.unitPrice > Decimal.zero) {
        return m.unitPrice;
      }
    }
    return Decimal.zero;
  }
}

/// The movements of some portfolios, split by asset and cash.
class _Ledger {
  _Ledger(this.byAsset, this.cash);

  factory _Ledger.from(List<MovementRow> rows, Map<int, Asset> assets) {
    final byAsset = <int, ({Asset asset, List<AssetMovement> movements})>{};
    final cash = <CashMovement>[];
    for (final r in rows) {
      final id = '${r.id}';
      final pid = '${r.portfolioId}';
      switch (r.type) {
        case MovementKind.buy || MovementKind.sell || MovementKind.dividend:
          final asset = assets[r.assetId]!;
          final m = switch (r.type) {
            MovementKind.buy => AssetMovement.buy(
              id: id,
              portfolioId: pid,
              occurredAt: r.occurredAt,
              quantity: r.quantity!,
              unitPrice: r.unitPrice!,
              fee: r.fee,
              note: r.note,
            ),
            MovementKind.sell => AssetMovement.sell(
              id: id,
              portfolioId: pid,
              occurredAt: r.occurredAt,
              quantity: r.quantity!,
              unitPrice: r.unitPrice!,
              fee: r.fee,
              note: r.note,
            ),
            _ => AssetMovement.dividend(
              id: id,
              portfolioId: pid,
              occurredAt: r.occurredAt,
              netAmount: r.amount!,
              taxWithheld: r.taxWithheld ?? Decimal.zero,
              note: r.note,
            ),
          };
          byAsset
              .putIfAbsent(r.assetId!, () => (asset: asset, movements: []))
              .movements
              .add(m);
        case MovementKind.deposit ||
            MovementKind.withdrawal ||
            MovementKind.exchange:
          cash.add(
            CashMovement(
              id: id,
              portfolioId: pid,
              type: switch (r.type) {
                MovementKind.deposit => CashMovementType.deposit,
                MovementKind.withdrawal => CashMovementType.withdrawal,
                _ => CashMovementType.exchange,
              },
              occurredAt: r.occurredAt,
              currency: r.currency,
              amount: r.amount!,
              counterCurrency: r.counterCurrency,
              counterAmount: r.counterAmount,
              note: r.note,
            ),
          );
      }
    }
    return _Ledger(byAsset, cash);
  }

  final Map<int, ({Asset asset, List<AssetMovement> movements})> byAsset;
  final List<CashMovement> cash;

  DateTime? get firstEvent {
    DateTime? first;
    for (final t in [
      for (final a in byAsset.values)
        for (final m in a.movements) m.occurredAt,
      for (final c in cash) c.occurredAt,
    ]) {
      if (first == null || t.isBefore(first)) first = t;
    }
    return first;
  }

  /// Cash by currency at [at] (everything when null), derived from every
  /// movement (R-22).
  List<CashBalance> cashAt(DateTime? at) {
    bool upTo(DateTime t) => at == null || !t.isAfter(at);
    return sumCash([
      for (final a in byAsset.values)
        for (final m in a.movements)
          if (upTo(m.occurredAt))
            CashBalance(currency: a.asset.currency, amount: cashEffect(m)),
      for (final c in cash)
        if (upTo(c.occurredAt)) ...c.effects,
    ]);
  }
}

// ── Shared with the market store ──────────────────────────────────────────

Asset assetFromRow(AssetRow r) => Asset(
  symbol: r.symbol,
  name: r.name,
  market: r.market,
  kind: r.kind,
  currency: r.currency,
  providerRef: r.providerRef,
);

/// Inserts [asset], or updates its name and provider id if it exists.
/// Returns its row id.
Future<int> upsertAsset(AppDatabase db, Asset asset) async {
  final existing =
      await (db.select(db.assets)..where(
            (a) =>
                a.market.equalsValue(asset.market) &
                a.symbol.equals(asset.symbol),
          ))
          .getSingleOrNull();
  if (existing != null) {
    await (db.update(db.assets)..where((a) => a.id.equals(existing.id))).write(
      AssetsCompanion(
        name: Value(asset.name),
        providerRef: Value(asset.providerRef ?? existing.providerRef),
      ),
    );
    return existing.id;
  }
  return db
      .into(db.assets)
      .insert(
        AssetsCompanion.insert(
          market: asset.market,
          symbol: asset.symbol,
          name: asset.name,
          kind: asset.kind,
          currency: asset.currency,
          providerRef: Value(asset.providerRef),
        ),
      );
}

/// The latest USD/PEN rate, by date.
Future<FxRate?> queryLatestFx(AppDatabase db) async {
  final row =
      await (db.select(db.fxRates)
            ..where((f) => f.base.equals('USD') & f.quote.equals('PEN'))
            ..orderBy([
              (f) => OrderingTerm.desc(f.rateDate),
              (f) => OrderingTerm.desc(f.fetchedAt),
            ])
            ..limit(1))
          .getSingleOrNull();
  return row == null
      ? null
      : FxRate(
          usdPen: row.rate,
          date: row.rateDate,
          source: row.source,
          fetchedAt: row.fetchedAt,
        );
}
