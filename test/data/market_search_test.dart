import 'dart:convert';

import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:stocks_tracker/data/market/bvl_provider.dart';
import 'package:stocks_tracker/data/market/coingecko_provider.dart';
import 'package:stocks_tracker/data/market/finnhub_provider.dart';
import 'package:stocks_tracker/data/market/market_search.dart';
import 'package:stocks_tracker/data/market/quote_provider.dart';
import 'package:stocks_tracker/domain/models/models.dart';

Decimal d(String s) => Decimal.parse(s);

/// The BVL answers JSON in UTF-8 (it has Ñ and accents).
http.Response bvlOk() => http.Response.bytes(utf8.encode(bvlBody), 200);

/// Trimmed copy of a real BVL response (2026-12-04).
final bvlBody = jsonEncode({
  'up': 60,
  'content': [
    {
      'nemonico': 'AAPL',
      'companyName': 'Apple Inc.',
      'last': 346.0,
      'previous': 344.5,
      'currency': 'US\$',
    },
    {
      'nemonico': 'SCOTIAC1',
      'companyName': 'SCOTIABANK PERU S.A.A.',
      'previous': 20.36,
      'currency': 'S/',
    },
    {
      'nemonico': 'BVN',
      'companyName': 'COMPAÑÍA DE MINAS BUENAVENTURA S.A.A.',
      'last': 22.8,
      'currency': 'US\$',
    },
    {
      'nemonico': '3DGL',
      'companyName': 'Robeco 3D GlobEq UCITS ETF USD',
      'previous': 6.72,
      'currency': 'US\$',
    },
    {'nemonico': 'NOPRICE', 'companyName': 'Sin precio', 'currency': 'S/'},
  ],
});

void main() {
  group('BVL', () {
    test('parses price, currency and kind; skips rows without price', () {
      final all = BvlProvider.parseMarket(bvlBody);
      expect(all.map((q) => q.asset.symbol), [
        'AAPL',
        'SCOTIAC1',
        'BVN',
        '3DGL',
      ]);
      expect(all[0].price, d('346.0'));
      expect(all[0].asset.currency, 'USD');
      expect(all[0].asset.market, Market.bvl);
      expect(all[1].price, d('20.36'), reason: 'falls back to previous');
      expect(all[1].asset.currency, 'PEN');
      expect(all[3].asset.kind, AssetKind.etf);
    });

    test('a price of 0 means "no price"', () {
      final all = BvlProvider.parseMarket(
        jsonEncode({
          'content': [
            {
              'nemonico': 'A',
              'companyName': 'A',
              'currency': 'S/',
              'last': 0,
              'previous': 5.1,
              'previousDate': '2026-12-03',
            },
            {
              'nemonico': 'B',
              'companyName': 'B',
              'currency': 'S/',
              'last': 7.2,
              'previous': 0,
              'lastDate': '2026-12-04T15:00:00',
            },
          ],
        }),
      );
      expect(all[0].price, d('5.1'), reason: 'falls back to previous');
      expect(all[1].quote.previousClose, isNull);
    });

    test('filters by ticker or name, ignoring case and accents', () async {
      final bvl = BvlProvider(MockClient((_) async => bvlOk()));
      expect((await bvl.search('compania')).single.asset.symbol, 'BVN');
      expect((await bvl.search('scotia')).single.asset.symbol, 'SCOTIAC1');
    });

    test('one request per minute: the listing is cached', () async {
      var calls = 0;
      var now = DateTime(2026, 12, 4, 12);
      final bvl = BvlProvider(
        MockClient((_) async {
          calls++;
          return bvlOk();
        }),
        now: () => now,
      );
      await bvl.search('aapl');
      await bvl.search('bvn');
      expect(calls, 1);
      now = now.add(const Duration(seconds: 61));
      await bvl.search('bvn');
      expect(calls, 2);
    });

    test('fails soft: an error after a good fetch uses the cache', () async {
      var fail = false;
      var now = DateTime(2026, 12, 4, 12);
      final bvl = BvlProvider(
        MockClient((_) async => fail ? http.Response('down', 503) : bvlOk()),
        now: () => now,
      );
      await bvl.search('aapl');
      fail = true;
      now = now.add(const Duration(minutes: 5));
      expect((await bvl.search('aapl')).single.price, d('346.0'));
    });

    test('without a cache an error is reported', () {
      final bvl = BvlProvider(
        MockClient((_) async => http.Response('down', 503)),
      );
      expect(bvl.search('aapl'), throwsA(isA<ProviderException>()));
    });
  });

  group('Finnhub', () {
    http.Response route(http.Request req) {
      expect(req.headers['X-Finnhub-Token'], 'k');
      return switch (req.url.path) {
        '/api/v1/search' => http.Response(
          jsonEncode({
            'result': [
              {
                'symbol': 'AAPL',
                'description': 'APPLE INC',
                'type': 'Common Stock',
              },
              {'symbol': 'AAPW', 'description': 'WARRANT', 'type': 'Warrant'},
              {
                'symbol': 'AAPU',
                'description': 'DIREXION DAILY AAPL BULL 2X',
                'type': 'ETP',
              },
              {
                'symbol': 'DEAD',
                'description': 'NO PRICE',
                'type': 'Common Stock',
              },
            ],
          }),
          200,
        ),
        _ => http.Response(
          jsonEncode({
            'c': switch (req.url.queryParameters['symbol']) {
              'AAPL' => 229.87,
              'AAPU' => 48.59,
              _ => 0,
            },
          }),
          200,
        ),
      };
    }

    test('keeps stocks and ETFs with a price', () async {
      final fh = FinnhubProvider(
        MockClient((r) async => route(r)),
        () async => 'k',
      );
      final hits = await fh.search('aapl');
      expect(hits.map((h) => h.asset.symbol), ['AAPL', 'AAPU']);
      expect(hits[0].price, d('229.87'));
      expect(hits[0].asset.name, 'Apple Inc');
      expect(hits[1].asset.kind, AssetKind.etf);
    });

    test('asks for the key when it is missing', () {
      final fh = FinnhubProvider(
        MockClient((_) async => fail('no request without a key')),
        () async => null,
      );
      expect(
        fh.search('aapl'),
        throwsA(
          isA<ProviderException>().having(
            (e) => e.message,
            'message',
            contains('API key'),
          ),
        ),
      );
    });

    test('quotes are cached', () async {
      var quotes = 0;
      final fh = FinnhubProvider(
        MockClient((r) async {
          if (r.url.path.endsWith('quote')) quotes++;
          return route(r);
        }),
        () async => 'k',
      );
      await fh.search('aapl');
      await fh.search('aapl');
      // AAPL and AAPU come from the cache; DEAD had no price, so it is
      // asked again.
      expect(quotes, 4);
    });
  });

  group('CoinGecko', () {
    test('one coin per ticker, priced in one request', () async {
      final requests = <Uri>[];
      final cg = CoinGeckoProvider(
        MockClient((r) async {
          requests.add(r.url);
          return r.url.path.endsWith('search')
              ? http.Response(
                  jsonEncode({
                    'coins': [
                      {'id': 'solana', 'symbol': 'SOL', 'name': 'Solana'},
                      {'id': 'fake-sol', 'symbol': 'sol', 'name': 'Fake'},
                      {'id': 'solv', 'symbol': 'SOLV', 'name': 'Solv'},
                    ],
                  }),
                  200,
                )
              : http.Response(
                  '{"solana":{"usd":54.84},"solv":{"usd":0.00001234}}',
                  200,
                );
        }),
        () async => null,
      );
      final hits = await cg.search('sol');
      expect(hits.map((h) => h.asset.symbol), ['SOL', 'SOLV']);
      expect(hits[0].asset.providerRef, 'solana');
      expect(hits[1].price, d('0.00001234'));
      expect(requests.last.queryParameters['ids'], 'solana,solv');
    });
  });

  group('MarketSearch', () {
    AssetQuote q(String symbol, String name, Market m) => AssetQuote(
      Asset(
        symbol: symbol,
        name: name,
        market: m,
        kind: AssetKind.stock,
        currency: 'USD',
      ),
      d('1'),
    );

    test('ranks exact ticker, then prefix, then name', () {
      final ranked = MarketSearch.rank('sol', [
        q('XSOL', 'Something', Market.crypto),
        q('ABC', 'Solaris', Market.us),
        q('SOLV', 'Solv', Market.crypto),
        q('SOL', 'Solana', Market.crypto),
      ]);
      expect(ranked.map((e) => e.asset.symbol), ['SOL', 'SOLV', 'ABC', 'XSOL']);
    });

    test('a failing market does not hide the others', () async {
      final search = MarketSearch([
        _Fake(Market.us, error: 'Falta la API key'),
        _Fake(Market.bvl, hits: [q('AAPL', 'Apple Inc.', Market.bvl)]),
      ]);
      final out = await search.search('aapl');
      expect(out.results.single.asset.market, Market.bvl);
      expect(out.errors, {Market.us: 'Falta la API key'});
    });

    test('the market filter asks only that provider', () async {
      final us = _Fake(Market.us);
      final bvl = _Fake(Market.bvl);
      await MarketSearch([us, bvl]).search('x', market: Market.bvl);
      expect(us.calls, 0);
      expect(bvl.calls, 1);
    });
  });
}

class _Fake implements QuoteProvider {
  _Fake(this.market, {this.hits = const [], this.error});
  @override
  final Market market;
  final List<AssetQuote> hits;
  final String? error;
  int calls = 0;

  @override
  Future<Map<String, Quote>> quotes(List<Asset> assets) async => const {};

  @override
  Future<List<AssetQuote>> search(String query) async {
    calls++;
    if (error != null) throw ProviderException(error!);
    return hits;
  }
}
