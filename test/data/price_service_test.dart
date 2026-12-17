import 'dart:convert';

import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:stocks_tracker/data/db/database.dart';
import 'package:stocks_tracker/data/db/db_portfolio_repository.dart';
import 'package:stocks_tracker/data/db/market_store.dart';
import 'package:stocks_tracker/data/market/bcrp_fx_provider.dart';
import 'package:stocks_tracker/data/market/bvl_provider.dart';
import 'package:stocks_tracker/data/market/coingecko_provider.dart';
import 'package:stocks_tracker/data/market/finnhub_provider.dart';
import 'package:stocks_tracker/data/market/price_service.dart';
import 'package:stocks_tracker/data/market/quote_provider.dart';
import 'package:stocks_tracker/domain/models/models.dart';
import 'package:stocks_tracker/domain/models/movements.dart';

import '../support/test_app.dart';

Decimal d(String s) => Decimal.parse(s);

const aapl = Asset(
  symbol: 'AAPL',
  name: 'Apple Inc',
  market: Market.us,
  kind: AssetKind.stock,
  currency: 'USD',
);
const btc = Asset(
  symbol: 'BTC',
  name: 'Bitcoin',
  market: Market.crypto,
  kind: AssetKind.crypto,
  currency: 'USD',
  providerRef: 'bitcoin',
);

void main() {
  group('parsers', () {
    test('Finnhub quote: price, previous close and time', () {
      final q = FinnhubProvider.parseFullQuote(
        '{"c":229.87,"pc":227.1,"t":1796486400}',
      )!;
      expect(q.price, d('229.87'));
      expect(q.previousClose, d('227.1'));
      expect(q.quotedAt, DateTime.fromMillisecondsSinceEpoch(1796486400000));
      expect(FinnhubProvider.parseFullQuote('{"c":0,"pc":0,"t":0}'), isNull);
    });

    test('CoinGecko price: previous close from the 24 h change', () {
      final q = CoinGeckoProvider.parseFullPrices(
        '{"bitcoin":{"usd":110,"usd_24h_change":10,"last_updated_at":1796486044}}',
      )['bitcoin']!;
      expect(q.price, d('110'));
      expect(q.previousClose, d('100'));
    });

    test('CoinGecko history and tiny prices stay exact', () {
      final points = CoinGeckoProvider.parseHistory(
        '{"prices":[[1796399700000,51237.82],[1796400000000,1e-7]]}',
      );
      expect(points.first.value, d('51237.82'));
      expect(points.last.value, d('0.0000001'));
    });

    test('BCRP: skips "n.d." and takes the latest rate with its date', () {
      final rate = BcrpFxProvider.parseLatest(
        jsonEncode({
          'periods': [
            {
              'name': '02.Dic.26',
              'values': ['3.477'],
            },
            {
              'name': '03.Dic.26',
              'values': ['3.481'],
            },
            {
              'name': '04.Dic.26',
              'values': ['n.d.'],
            },
          ],
        }),
      )!;
      expect(rate.usdPen, d('3.481'));
      expect(rate.date, DateTime(2026, 12, 3));
      expect(rate.source, FxSource.bcrp);
    });

    test('BCRP: a rate of 0 is skipped', () {
      final rate = BcrpFxProvider.parseLatest(
        jsonEncode({
          'periods': [
            {
              'name': '03.Dic.26',
              'values': ['3.481'],
            },
            {
              'name': '04.Dic.26',
              'values': ['0'],
            },
          ],
        }),
      )!;
      expect(rate.usdPen, d('3.481'));
    });

    test('BVL quotes: by symbol, with the trade time (UTC)', () async {
      final body = jsonEncode({
        'content': [
          {
            'nemonico': 'FERREYC1',
            'companyName': 'FERREYCORP S.A.A.',
            'last': 4.45,
            'previous': 4.41,
            'lastDate': '2026-12-04T20:30:00',
            'currency': 'S/',
          },
        ],
      });
      final bvl = BvlProvider(
        MockClient((_) async => http.Response.bytes(utf8.encode(body), 200)),
      );
      const ferrey = Asset(
        symbol: 'FERREYC1',
        name: 'Ferreycorp',
        market: Market.bvl,
        kind: AssetKind.stock,
        currency: 'PEN',
      );
      final q = (await bvl.quotes([ferrey]))[ferrey.id]!;
      expect(q.price, d('4.45'));
      expect(q.previousClose, d('4.41'));
      expect(q.quotedAt.toUtc(), DateTime.utc(2026, 12, 4, 20, 30));
    });
  });

  group('FxService', () {
    String bcrp(String period, String value) => jsonEncode({
      'periods': [
        {
          'name': period,
          'values': [value],
        },
        {
          'name': '17.Dic.26',
          'values': ['n.d.'],
        },
      ],
    });

    test('refresh says whether the BCRP has a newer rate', () async {
      final store = MarketStore(memoryDb());
      var body = bcrp('15.Dic.26', '3.478');
      final now = DateTime(2026, 12, 17, 8, 49);
      final fx = FxService(
        store: store,
        provider: BcrpFxProvider(
          MockClient((_) async => http.Response.bytes(utf8.encode(body), 200)),
        ),
        now: () => now,
      );

      final first = await fx.fetchNow();
      expect(first.newer, isTrue);
      expect(first.rate.usdPen, d('3.478'));

      // Same date again: the BCRP has not published the 16th or 17th yet.
      final again = await fx.fetchNow();
      expect(again.newer, isFalse);
      final stored = (await store.latestFx())!;
      expect(stored.date, DateTime(2026, 12, 15));
      expect(stored.fetchedAt, now);

      body = bcrp('16.Dic.26', '3.481');
      final later = await fx.fetchNow();
      expect(later.newer, isTrue);
      expect((await store.latestFx())!.usdPen, d('3.481'));
    });
  });

  group('PriceService', () {
    late AppDatabase db;
    late MarketStore store;
    late DbPortfolioRepository repo;
    // Saturday: the US market is closed, crypto is not.
    var now = DateTime.utc(2026, 12, 5, 12);

    setUp(() async {
      now = DateTime.utc(2026, 12, 5, 12);
      _Fake.clock = () => now;
      db = memoryDb();
      store = MarketStore(db);
      repo = DbPortfolioRepository(db, now: () => now);
      final pid = (await repo.portfolios()).single.id;
      for (final a in [aapl, btc]) {
        await repo.addMovement(
          a,
          AssetMovement.buy(
            id: 'x',
            portfolioId: pid,
            occurredAt: DateTime.utc(2026, 12, 1),
            quantity: d('1'),
            unitPrice: d('100'),
          ),
        );
      }
    });
    tearDown(() => db.close());

    PriceService service(List<_Fake> providers) =>
        PriceService(store: store, providers: providers, now: () => now);

    test('saves quotes; a closed market is fetched only once', () async {
      final us = _Fake(Market.us, d('230'));
      final crypto = _Fake(Market.crypto, d('42000'));
      final s = service([us, crypto]);

      await s.refresh();
      expect(await repo.price(aapl), d('230'));
      expect(await repo.price(btc), d('42000'));

      now = now.add(const Duration(minutes: 1));
      await s.refresh();
      expect(us.calls, 1, reason: 'closed: already has the last close');
      expect(crypto.calls, 2, reason: '24/7');
    });

    test('one asset can be refreshed even if it is not held', () async {
      const msft = Asset(
        symbol: 'MSFT',
        name: 'Microsoft',
        market: Market.us,
        kind: AssetKind.stock,
        currency: 'USD',
      );
      final us = _Fake(Market.us, d('410'));
      final result = await service([us]).refreshAsset(msft);
      expect(result.errors, isEmpty);
      expect(us.calls, 1);
      expect(await repo.price(msft), d('410'));
      expect(await repo.price(aapl), d('100'), reason: 'only that asset');

      final failed = await service([
        _Fake(Market.us, null, error: 'Falta la API key'),
      ]).refreshAsset(msft);
      expect(failed.errors, {Market.us: 'Falta la API key'});
      expect(await repo.price(msft), d('410'), reason: 'the cached price');
    });

    test('force fetches every market', () async {
      final us = _Fake(Market.us, d('230'));
      final s = service([us]);
      await s.refresh();
      await s.refresh(force: true);
      expect(us.calls, 2);
    });

    test('a failing provider keeps the cached price and reports why', () async {
      final s = service([_Fake(Market.us, null, error: 'Falta la API key')]);
      final result = await s.refresh();
      expect(result.errors, {Market.us: 'Falta la API key'});
      expect(await repo.price(aapl), d('100'), reason: 'last trade price');
    });

    test('history points are spaced, not one per refresh', () async {
      final crypto = _Fake(Market.crypto, d('42000'));
      final s = service([crypto]);
      for (var i = 0; i < 5; i++) {
        await s.refresh();
        now = now.add(const Duration(seconds: 30));
      }
      final points = await db.select(db.pricePoints).get();
      expect(points.length, 2, reason: '2.5 min with 2 min spacing');
    });

    test('old history is thinned to hourly, then daily', () async {
      final start = DateTime.utc(2026, 9, 1);
      await store.savePoints(btc, [
        for (var m = 0; m < 60 * 24 * 3; m += 5)
          PricePoint(start.add(Duration(minutes: m)), d('1')),
      ]);
      await store.compactPoints(now);
      final points = await db.select(db.pricePoints).get();
      expect(points.length, 3, reason: 'more than 60 days old: one per day');
    });
  });
}

/// A provider that prices every asset at [price], or fails with [error].
class _Fake implements QuoteProvider {
  _Fake(this.market, this.price, {this.error});

  /// The test's clock, for the time of each quote.
  static DateTime Function() clock = DateTime.now;
  @override
  final Market market;
  final Decimal? price;
  final String? error;
  int calls = 0;

  @override
  Future<Map<String, Quote>> quotes(List<Asset> assets) async {
    calls++;
    if (error != null) throw ProviderException(error!);
    return {
      for (final a in assets) a.id: Quote(price: price!, quotedAt: clock()),
    };
  }

  @override
  Future<List<AssetQuote>> search(String query) async => const [];
}
