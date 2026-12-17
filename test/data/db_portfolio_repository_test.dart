import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stocks_tracker/data/db/database.dart';
import 'package:stocks_tracker/data/db/db_portfolio_repository.dart';
import 'package:stocks_tracker/data/db/market_store.dart';
import 'package:stocks_tracker/data/portfolio_repository.dart';
import 'package:stocks_tracker/domain/models/ledger.dart';
import 'package:stocks_tracker/domain/models/models.dart';
import 'package:stocks_tracker/domain/models/movements.dart';
import 'package:stocks_tracker/domain/services/portfolio_math.dart';
import 'package:stocks_tracker/domain/services/position_engine.dart';

import '../support/test_app.dart';

Decimal d(String s) => Decimal.parse(s);

const aapl = Asset(
  symbol: 'AAPL',
  name: 'Apple Inc',
  market: Market.us,
  kind: AssetKind.stock,
  currency: 'USD',
);
const ferrey = Asset(
  symbol: 'FERREYC1',
  name: 'Ferreycorp',
  market: Market.bvl,
  kind: AssetKind.stock,
  currency: 'PEN',
);

void main() {
  late AppDatabase db;
  late DbPortfolioRepository repo;
  late MarketStore store;
  var now = DateTime(2026, 12, 4, 15);
  late String main;

  setUp(() async {
    now = DateTime(2026, 12, 4, 15);
    db = memoryDb();
    repo = DbPortfolioRepository(db, now: () => now);
    store = MarketStore(db);
    main = (await repo.portfolios()).single.id;
  });
  tearDown(() => db.close());

  Future<void> deposit(
    String pid,
    String amount,
    DateTime at, {
    String c = 'USD',
  }) => repo.addCashMovement(
    CashMovement(
      id: 'x',
      portfolioId: pid,
      type: CashMovementType.deposit,
      occurredAt: at,
      currency: c,
      amount: d(amount),
    ),
  );

  Future<void> buy(
    Asset a,
    String pid,
    String qty,
    String price,
    DateTime at, {
    String fee = '0',
  }) => repo.addMovement(
    a,
    AssetMovement.buy(
      id: 'x',
      portfolioId: pid,
      occurredAt: at,
      quantity: d(qty),
      unitPrice: d(price),
      fee: d(fee),
    ),
  );

  test('a new database has only the "Principal" portfolio', () async {
    expect((await repo.portfolios()).map((p) => p.name), ['Principal']);
    final o = await repo.overview(const AllPortfolios(), ChartRange.d1);
    expect(o.totalValueUsd, Decimal.zero);
    expect(o.holdings, isEmpty);
    expect(o.history, isEmpty);
  });

  test('portfolio names are unique, ignoring case', () async {
    await repo.createPortfolio('Largo plazo');
    expect(
      repo.createPortfolio('  largo   PLAZO '),
      throwsA(isA<DuplicatePortfolioException>()),
    );
  });

  test('cash is derived from deposits, buys and fees', () async {
    await deposit(main, '1000', DateTime(2026, 12, 1));
    await buy(aapl, main, '2', '200', DateTime(2026, 12, 2), fee: '1.5');
    expect((await repo.cash(main)).single.amount, d('598.5'));
  });

  test('overview values holdings at the cached price, plus cash', () async {
    await deposit(main, '1000', DateTime(2026, 12, 1));
    await buy(aapl, main, '2', '200', DateTime(2026, 12, 2));
    await store.saveQuote(aapl, Quote(price: d('250'), quotedAt: now), now);

    final o = await repo.overview(const AllPortfolios(), ChartRange.w1);
    expect(o.holdings.single.marketValueUsd, d('500'));
    expect(o.cashUsd, d('600'));
    expect(o.totalValueUsd, d('1100'));
    expect(o.history.last.value, o.totalValueUsd);
    expect(o.pricesUpdatedAt, now);
  });

  test('without a quote, the last trade price is used', () async {
    await deposit(main, '1000', DateTime(2026, 12, 1));
    await buy(aapl, main, '2', '200', DateTime(2026, 12, 2));
    final o = await repo.overview(const AllPortfolios(), ChartRange.d1);
    expect(o.holdings.single.marketValueUsd, d('400'));
    expect(o.totalValueUsd, d('1000'));
  });

  test('a deposit is a flow, not a gain', () async {
    await deposit(main, '1000', DateTime(2026, 12, 1));
    await deposit(main, '500', DateTime(2026, 12, 3));
    final o = await repo.overview(const AllPortfolios(), ChartRange.w1);
    expect(o.history.first.value, d('1000'));
    expect(o.history.last.value, d('1500'));
    expect(o.netFlowsUsd.last - o.netFlowsUsd.first, d('500'));
  });

  test('history follows the stored prices', () async {
    await deposit(main, '0.01', DateTime(2026, 11, 1));
    await buy(aapl, main, '10', '100', DateTime(2026, 11, 1));
    await store.saveQuote(
      aapl,
      Quote(price: d('110'), quotedAt: DateTime(2026, 11, 20)),
      DateTime(2026, 11, 20),
    );
    await store.saveQuote(aapl, Quote(price: d('120'), quotedAt: now), now);

    final o = await repo.overview(const AllPortfolios(), ChartRange.m1);
    Decimal at(DateTime t) =>
        o.history.lastWhere((p) => !p.time.isAfter(t)).value;
    // Before the first quote, the buy price.
    expect(at(DateTime(2026, 11, 10)), d('0.01') - d('1000') + d('1000'));
    expect(at(DateTime(2026, 11, 25)), d('0.01') - d('1000') + d('1100'));
    expect(o.history.last.value, d('0.01') - d('1000') + d('1200'));
  });

  test(
    'the day\'s change uses the previous close, not the buy price',
    () async {
      // Bought at 100 long ago; the app starts saving prices now.
      await buy(aapl, main, '10', '100', DateTime(2026, 6, 1));
      now = DateTime.utc(2026, 12, 4, 21); // Friday's close.
      await store.saveQuote(
        aapl,
        Quote(price: d('110'), previousClose: d('108'), quotedAt: now),
        now,
      );
      final o = await repo.overview(const AllPortfolios(), ChartRange.d1);
      final h = o.holdings.single;
      // 110 / 108 − 1, not 110 / 100 − 1.
      expect(h.changePct.toStringAsFixed(6), '0.018519');
      expect(o.history.last.value - o.history.first.value, d('20'));
    },
  );

  test('ALL is the position against its average cost', () async {
    await deposit(main, '5000', DateTime(2023, 2, 28));
    await buy(aapl, main, '10', '100', DateTime(2023, 3, 10), fee: '10');
    await buy(aapl, main, '10', '200', DateTime(2024, 3, 10), fee: '10');
    await store.saveQuote(
      aapl,
      Quote(price: d('201'), quotedAt: DateTime(2026, 12, 4, 14)),
      now,
    );
    final o = await repo.overview(const AllPortfolios(), ChartRange.all);
    // 20 × 201 − 3020 of cost: average cost (1000 + 10 + 2000 + 10) / 20.
    expect(o.holdings.single.changeUsd, d('1000'));
    expect(
      o.holdings.single.changePct.toStringAsFixed(6),
      (d('1000') / d('3020'))
          .toDecimal(scaleOnInfinitePrecision: 10)
          .toStringAsFixed(6),
    );

    // A net dividend adds to both: (1000 + 208) / 3020 = 40%.
    await repo.addMovement(
      aapl,
      AssetMovement.dividend(
        id: 'x',
        portfolioId: main,
        occurredAt: DateTime(2025, 5, 1),
        netAmount: d('208'),
        taxWithheld: d('89'),
      ),
    );
    final h = (await repo.overview(
      const AllPortfolios(),
      ChartRange.all,
    )).holdings.single;
    expect(h.changeUsd, d('1208'));
    expect(h.changePct, d('0.4'));
  });

  test('a range shows the stock\'s move and what the position made', () async {
    // Down from 160 on Jan 1; bought 10 at 57.575 in April; now 126.26.
    await deposit(main, '1000', DateTime(2026, 1, 2));
    await store.savePoints(aapl, [
      PricePoint(DateTime(2025, 12, 31, 21), d('160')),
    ]);
    await buy(aapl, main, '10', '57.575', DateTime(2026, 4, 10), fee: '0.1');
    await store.saveQuote(
      aapl,
      Quote(price: d('126.26'), quotedAt: DateTime(2026, 12, 4, 14)),
      now,
    );
    final h = (await repo.overview(
      const AllPortfolios(),
      ChartRange.ytd,
    )).holdings.single;
    expect(h.changePct.toStringAsFixed(4), '-0.2109');
    expect(h.changeUsd, d('686.75'));
  });

  test('other ranges show what the position made in that range', () async {
    await deposit(main, '5000', DateTime(2025, 1, 2));
    await buy(aapl, main, '10', '100', DateTime(2025, 1, 10));
    // A year ago it was at 150; now 135: down 10% in the year, still a gain.
    await store.savePoints(aapl, [
      PricePoint(now.subtract(const Duration(days: 366)), d('150')),
    ]);
    await store.saveQuote(
      aapl,
      Quote(price: d('135'), quotedAt: DateTime(2026, 12, 4, 14)),
      now,
    );
    final h = (await repo.overview(
      const AllPortfolios(),
      ChartRange.y1,
    )).holdings.single;
    expect(h.changePct, d('-0.1'));
    expect(h.changeUsd, d('-150'));
    // With "ALL", the same holding is a gain against its cost of 100.
    final all = (await repo.overview(
      const AllPortfolios(),
      ChartRange.all,
    )).holdings.single;
    expect(all.changeUsd, d('350'));
    expect(all.changePct, d('0.35'));
  });

  test('1D compares with the previous close, not with 24 h ago', () async {
    await buy(aapl, main, '10', '100', DateTime(2026, 6, 1));
    // Monday's close at 108, then Tuesday's prices through the session.
    final mondayClose = DateTime.utc(2026, 12, 7, 21);
    await store.savePoints(aapl, [
      PricePoint(DateTime.utc(2026, 12, 7, 15), d('104')),
      PricePoint(mondayClose, d('108')),
    ]);
    now = DateTime.utc(2026, 12, 8, 15);
    await store.saveQuote(aapl, Quote(price: d('110'), quotedAt: now), now);
    final o = await repo.overview(const AllPortfolios(), ChartRange.d1);
    // 110 / 108 − 1 (Monday's close), not 110 / 104 − 1 (24 h ago).
    expect(o.holdings.single.changePct.toStringAsFixed(6), '0.018519');
    expect(o.history.first.time, mondayClose);
    expect(o.history.last.value - o.history.first.value, d('20'));
  });

  test(
    'crypto: one previous-close point per hour, not one per quote',
    () async {
      const btc = Asset(
        symbol: 'BTC',
        name: 'Bitcoin',
        market: Market.crypto,
        kind: AssetKind.crypto,
        currency: 'USD',
        providerRef: 'bitcoin',
      );
      final start = DateTime.utc(2026, 12, 5, 12);
      for (var m = 0; m < 30; m++) {
        final t = start.add(Duration(minutes: m));
        await store.saveQuote(
          btc,
          Quote(price: d('90000'), previousClose: d('88000'), quotedAt: t),
          t,
        );
      }
      final points = await db.select(db.pricePoints).get();
      final dayAgo = points.where(
        (p) => p.at.isBefore(start.subtract(const Duration(hours: 12))),
      );
      expect(dayAgo.length, 1);
    },
  );

  test('"Todos" equals the sum of every portfolio', () async {
    final other = (await repo.createPortfolio('Trading')).id;
    await deposit(main, '1000', DateTime(2026, 12, 1));
    await deposit(other, '300', DateTime(2026, 12, 1));
    await buy(aapl, main, '1', '200', DateTime(2026, 12, 2));
    await buy(aapl, other, '1', '210', DateTime(2026, 12, 2));
    await store.saveQuote(aapl, Quote(price: d('220'), quotedAt: now), now);

    final all = await repo.overview(const AllPortfolios(), ChartRange.d1);
    var sum = Decimal.zero;
    for (final p in await repo.portfolios()) {
      sum += (await repo.overview(
        SinglePortfolio(p.id),
        ChartRange.d1,
      )).totalValueUsd;
    }
    expect(all.totalValueUsd, sum);
    expect(all.holdings.single.quantity, d('2'), reason: 'merged by asset');
  });

  test('selling more than held is rejected and nothing is saved', () async {
    await buy(aapl, main, '2', '200', DateTime(2026, 12, 2));
    expect(
      repo.addMovement(
        aapl,
        AssetMovement.sell(
          id: 'x',
          portfolioId: main,
          occurredAt: DateTime(2026, 12, 3),
          quantity: d('3'),
          unitPrice: d('210'),
        ),
      ),
      throwsA(isA<OversellException>()),
    );
    expect((await repo.movementsOf(main, aapl)).length, 1);
  });

  test('a sell realizes against the average cost', () async {
    await buy(aapl, main, '10', '100', DateTime(2026, 12, 1));
    await buy(aapl, main, '10', '120', DateTime(2026, 12, 2));
    await repo.addMovement(
      aapl,
      AssetMovement.sell(
        id: 'x',
        portfolioId: main,
        occurredAt: DateTime(2026, 12, 3),
        quantity: d('10'),
        unitPrice: d('130'),
      ),
    );
    final detail = await repo.assetDetail(
      SinglePortfolio(main),
      aapl,
      ChartRange.d1,
    );
    expect(detail.position.summary.realized, d('200'));
    expect(detail.position.summary.quantity, d('10'));
  });

  test('soles convert with the latest exchange rate', () async {
    await store.saveFx(
      FxRate(
        usdPen: d('3.5'),
        date: DateTime(2026, 12, 3),
        source: FxSource.bcrp,
      ),
      now,
    );
    await deposit(main, '700', DateTime(2026, 12, 1), c: 'PEN');
    final o = await repo.overview(const AllPortfolios(), ChartRange.d1);
    expect(o.totalValueUsd, d('200'));
  });

  test('soles without an exchange rate ask for one', () async {
    await deposit(main, '700', DateTime(2026, 12, 1), c: 'PEN');
    expect(
      repo.overview(const AllPortfolios(), ChartRange.d1),
      throwsA(isA<MissingFxException>()),
    );
  });

  test('an exchange moves cash between currencies without a flow', () async {
    await store.saveFx(
      FxRate(
        usdPen: d('3.5'),
        date: DateTime(2026, 12, 3),
        source: FxSource.bcrp,
      ),
      now,
    );
    await deposit(main, '100', DateTime(2026, 12, 1));
    await repo.addCashMovement(
      CashMovement(
        id: 'x',
        portfolioId: main,
        type: CashMovementType.exchange,
        occurredAt: DateTime(2026, 12, 2),
        currency: 'USD',
        amount: d('100'),
        counterCurrency: 'PEN',
        counterAmount: d('348'),
      ),
    );
    final cash = await repo.cash(main);
    expect(
      {for (final c in cash) c.currency: c.amount},
      {'USD': Decimal.zero, 'PEN': d('348')},
    );
    final o = await repo.overview(const AllPortfolios(), ChartRange.w1);
    expect(o.netFlowsUsd.last, d('100'));
  });

  test('a PEN asset is valued in soles and totalled in dollars', () async {
    await store.saveFx(
      FxRate(
        usdPen: d('4'),
        date: DateTime(2026, 12, 3),
        source: FxSource.bcrp,
      ),
      now,
    );
    await deposit(main, '100', DateTime(2026, 12, 1), c: 'PEN');
    await buy(ferrey, main, '20', '4.4', DateTime(2026, 12, 2));
    await store.saveQuote(ferrey, Quote(price: d('5'), quotedAt: now), now);
    final o = await repo.overview(const AllPortfolios(), ChartRange.d1);
    expect(o.holdings.single.marketValueUsd, d('25'));
    expect(o.totalValueUsd, d('25') + d('3'));
  });

  test('registering an asset from the search stores its price', () async {
    await repo.registerAsset(AssetQuote(aapl, d('231.5')));
    expect(await repo.price(aapl), d('231.5'));
    final detail = await repo.assetDetail(
      const AllPortfolios(),
      aapl,
      ChartRange.d1,
    );
    expect(detail.price, d('231.5'));
    expect(detail.position.lines, isEmpty);
  });

  test('the asset chart uses the stored points of the range', () async {
    for (var i = 0; i < 5; i++) {
      final t = now.subtract(Duration(hours: 5 - i));
      await store.saveQuote(
        aapl,
        Quote(price: d('${200 + i}'), quotedAt: t),
        t,
      );
    }
    final detail = await repo.assetDetail(
      const AllPortfolios(),
      aapl,
      ChartRange.d1,
    );
    expect(detail.priceHistory.map((p) => p.value), [
      d('200'),
      d('201'),
      d('202'),
      d('203'),
      d('204'),
      d('204'), // the current price, at now
    ]);
  });

  test('history lists trades and cash of the scope, newest first', () async {
    final other = (await repo.createPortfolio('Largo plazo')).id;
    await deposit(main, '1000', DateTime(2026, 12, 1));
    await buy(aapl, main, '2', '200', DateTime(2026, 12, 2), fee: '1');
    await deposit(other, '500', DateTime(2026, 12, 3), c: 'PEN');
    await repo.addMovement(
      aapl,
      AssetMovement.sell(
        id: 'x',
        portfolioId: main,
        occurredAt: DateTime(2026, 12, 3),
        quantity: d('1'),
        unitPrice: d('250'),
      ),
    );

    final all = await repo.history(const AllPortfolios());
    expect(all.entries.map((e) => e.kind), [
      EntryKind.sell, // same date as the PEN deposit, but recorded later
      EntryKind.deposit,
      EntryKind.buy,
      EntryKind.deposit,
    ]);
    final sell = (all.entries.first as TradeEntry).line as SellLine;
    expect(sell.realized, d('49.5')); // 250 − (401 / 2)
    expect(all.portfolioNames[other], 'Largo plazo');
    expect(all.currencies, ['PEN', 'USD']);
    expect(all.assets, [aapl]);

    final one = await repo.history(SinglePortfolio(other));
    expect(one.entries.single, isA<CashEntry>());
  });

  group('editing and deleting (R-43)', () {
    Future<AssetMovement> only(MovementType t, [String? pid]) async =>
        (await repo.movementsOf(
          pid ?? main,
          aapl,
        )).singleWhere((m) => m.type == t);

    Future<void> sell(String qty, DateTime at) => repo.addMovement(
      aapl,
      AssetMovement.sell(
        id: 'x',
        portfolioId: main,
        occurredAt: at,
        quantity: d(qty),
        unitPrice: d('250'),
      ),
    );

    test('editing a buy recomputes cash', () async {
      await deposit(main, '1000', DateTime(2026, 12, 1));
      await buy(aapl, main, '2', '200', DateTime(2026, 12, 2));
      final b = await only(MovementType.buy);
      await repo.updateMovement(
        aapl,
        AssetMovement.buy(
          id: b.id,
          portfolioId: main,
          occurredAt: b.occurredAt,
          quantity: d('3'),
          unitPrice: d('100'),
          fee: d('1'),
          note: 'corregido',
        ),
      );
      final edited = await only(MovementType.buy);
      expect(edited.quantity, d('3'));
      expect(edited.note, 'corregido');
      expect((await repo.cash(main)).single.amount, d('699'));
    });

    test('an edit that leaves a later sell short is rejected', () async {
      await buy(aapl, main, '2', '200', DateTime(2026, 12, 1));
      await sell('2', DateTime(2026, 12, 3));
      final b = await only(MovementType.buy);
      expect(
        repo.updateMovement(
          aapl,
          AssetMovement.buy(
            id: b.id,
            portfolioId: main,
            occurredAt: b.occurredAt,
            quantity: d('1'),
            unitPrice: d('200'),
          ),
        ),
        throwsA(isA<OversellException>()),
      );
      await pumpEventQueue();
      expect((await only(MovementType.buy)).quantity, d('2'));
    });

    test('moving a buy to another portfolio checks both', () async {
      final other = (await repo.createPortfolio('Largo plazo')).id;
      await buy(aapl, main, '2', '200', DateTime(2026, 12, 1));
      final b = await only(MovementType.buy);
      AssetMovement moved(String pid) => AssetMovement.buy(
        id: b.id,
        portfolioId: pid,
        occurredAt: b.occurredAt,
        quantity: b.quantity,
        unitPrice: b.unitPrice,
      );
      await repo.updateMovement(aapl, moved(other));
      expect(await repo.movementsOf(main, aapl), isEmpty);
      expect((await only(MovementType.buy, other)).quantity, d('2'));

      // Back to main with a sell there that the buy no longer covers.
      await repo.updateMovement(aapl, moved(main));
      await sell('2', DateTime(2026, 12, 2));
      await expectLater(
        repo.updateMovement(aapl, moved(other)),
        throwsA(isA<OversellException>()),
      );
      expect(await repo.movementsOf(other, aapl), isEmpty);
    });

    test('deleting a buy a later sell needs is rejected', () async {
      await buy(aapl, main, '2', '200', DateTime(2026, 12, 1));
      await sell('1', DateTime(2026, 12, 3));
      final b = await only(MovementType.buy);
      await expectLater(
        repo.deleteMovement(b.id),
        throwsA(isA<OversellException>()),
      );
      expect(await repo.movementsOf(main, aapl), hasLength(2));

      await repo.deleteMovement((await only(MovementType.sell)).id);
      await repo.deleteMovement(b.id);
      expect(await repo.movementsOf(main, aapl), isEmpty);
    });

    test('a cash movement can be edited and deleted', () async {
      await deposit(main, '1000', DateTime(2026, 12, 1));
      final dep =
          (await repo.history(const AllPortfolios())).entries.single
              as CashEntry;
      await repo.updateCashMovement(
        CashMovement(
          id: dep.id,
          portfolioId: main,
          type: CashMovementType.withdrawal,
          occurredAt: dep.occurredAt,
          currency: 'PEN',
          amount: d('50'),
        ),
      );
      final cash = await repo.cash(main);
      expect(cash.single.currency, 'PEN');
      expect(cash.single.amount, d('-50'));

      await repo.deleteMovement(dep.id);
      expect((await repo.history(const AllPortfolios())).entries, isEmpty);
    });
  });

  group('favorites', () {
    test('watching an asset lists it with its price and day change', () async {
      await repo.watch(AssetQuote(aapl, d('200')));
      expect(await repo.isWatched(aapl), isTrue);
      expect(await repo.isWatched(ferrey), isFalse);

      // Thursday 15:00 in Lima: the session is open, so the day's change
      // compares with Wednesday's close.
      await store.saveQuote(
        aapl,
        Quote(
          price: d('210'),
          previousClose: d('200'),
          quotedAt: DateTime(2026, 12, 4, 14, 59),
        ),
        now,
      );
      final list = await repo.watchlist();
      expect(list.single.asset, aapl);
      expect(list.single.price, d('210'));
      expect(list.single.dayChangePct, d('0.05'));
    });

    test('favorites keep the order they were added, once each', () async {
      await repo.watch(AssetQuote(ferrey, d('4.4')));
      now = now.add(const Duration(minutes: 1));
      await repo.watch(AssetQuote(aapl, d('200')));
      await repo.watch(AssetQuote(ferrey, d('4.5')));
      expect([for (final w in await repo.watchlist()) w.asset], [ferrey, aapl]);

      await repo.unwatch(ferrey);
      expect([for (final w in await repo.watchlist()) w.asset], [aapl]);
      expect(await repo.isWatched(ferrey), isFalse);
    });

    test('watching a held asset keeps its own price', () async {
      await deposit(main, '1000', DateTime(2026, 12, 1));
      await buy(aapl, main, '1', '190', DateTime(2026, 12, 2));
      await store.saveQuote(
        aapl,
        Quote(price: d('230'), quotedAt: DateTime(2026, 12, 4, 14)),
        now,
      );
      await repo.watch(AssetQuote(aapl, d('180')));
      expect(await repo.price(aapl), d('230'));
    });

    test('favorites get their prices refreshed like the holdings', () async {
      await repo.watch(AssetQuote(ferrey, d('4.4')));
      final tracked = await store.trackedAssets();
      expect([for (final t in tracked) t.asset], [ferrey]);
    });
  });
}
