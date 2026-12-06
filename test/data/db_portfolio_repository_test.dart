import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stocks_tracker/data/db/database.dart';
import 'package:stocks_tracker/data/db/db_portfolio_repository.dart';
import 'package:stocks_tracker/data/db/market_store.dart';
import 'package:stocks_tracker/data/portfolio_repository.dart';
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
}
