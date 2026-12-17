import 'dart:convert';

import 'package:decimal/decimal.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:stocks_tracker/data/db/database.dart';
import 'package:stocks_tracker/data/db/db_portfolio_repository.dart';
import 'package:stocks_tracker/data/db/market_store.dart';
import 'package:stocks_tracker/data/market/history_service.dart';
import 'package:stocks_tracker/data/market/massive_provider.dart';
import 'package:stocks_tracker/domain/models/models.dart';
import 'package:stocks_tracker/domain/models/movements.dart';

import '../support/test_app.dart';

Decimal d(String s) => Decimal.parse(s);

const voo = Asset(
  symbol: 'VOO',
  name: 'Vanguard S&P 500 ETF',
  market: Market.us,
  kind: AssetKind.etf,
  currency: 'USD',
);

int ms(DateTime t) => t.millisecondsSinceEpoch;

void main() {
  late AppDatabase db;
  late MarketStore store;
  late List<http.Request> calls;
  late List<Duration> waits;
  late DateTime now;
  String? key;
  var responses = <int>[];

  // Thursday 3 and Friday 4 December 2026 (EST: the session is
  // 14:30–21:00 UTC). Daily bars start at midnight New York (05:00 UTC).
  final thu = DateTime.utc(2026, 12, 3, 5);
  final fri = DateTime.utc(2026, 12, 4, 5);

  HistoryService service() {
    final client = MockClient((req) async {
      calls.add(req);
      if (responses.isNotEmpty) {
        final code = responses.removeAt(0);
        if (code != 200) return http.Response('{"status":"ERROR"}', code);
      }
      final daily = req.url.path.contains('/day/');
      final results = daily
          ? [
              {'t': ms(thu), 'c': 600},
              {'t': ms(fri), 'c': 610},
            ]
          : [
              // 8:00–9:00 ET: before the session, left out.
              {'t': ms(DateTime.utc(2026, 12, 4, 13)), 'c': 1},
              // 10:00–11:00 ET: kept at its end.
              {'t': ms(DateTime.utc(2026, 12, 4, 15)), 'c': 605},
              // 16:00–17:00 ET: after hours, left out.
              {'t': ms(DateTime.utc(2026, 12, 4, 21)), 'c': 2},
            ];
      return http.Response(jsonEncode({'results': results}), 200);
    });
    return HistoryService(
      store: store,
      massive: MassiveProvider(client, () async => key),
      now: () => now,
      wait: (w) async => waits.add(w),
    );
  }

  Future<List<(DateTime, Decimal)>> points() async => [
    for (final r in await (db.select(
      db.pricePoints,
    )..orderBy([(p) => OrderingTerm.asc(p.at)])).get())
      (r.at.toUtc(), r.price),
  ];

  setUp(() async {
    db = memoryDb();
    store = MarketStore(db);
    calls = [];
    waits = [];
    responses = [];
    key = 'test-key';
    now = DateTime.utc(2026, 12, 5, 17); // Saturday.
    final repo = DbPortfolioRepository(db, now: () => now);
    final main = (await repo.portfolios()).single.id;
    await repo.addMovement(
      voo,
      AssetMovement.buy(
        id: 'x',
        portfolioId: main,
        occurredAt: DateTime.utc(2025, 1, 2),
        quantity: d('1'),
        unitPrice: d('500'),
      ),
    );
  });
  tearDown(() => db.close());

  test('without a key it does nothing', () async {
    key = null;
    final r = await service().sync();
    expect(r.updated, 0);
    expect(calls, isEmpty);
  });

  test(
    'daily closes at the session close, hourly within the session',
    () async {
      final r = await service().sync();
      expect(r.updated, 1);
      expect(await points(), [
        (DateTime.utc(2026, 12, 3, 21), d('600')),
        (DateTime.utc(2026, 12, 4, 16), d('605')),
        (DateTime.utc(2026, 12, 4, 21), d('610')),
      ]);
      // Two years back on the first sync; the key goes in a header.
      expect(
        calls.first.url.path,
        contains('/range/1/day/2024-12-05/2026-12-05'),
      );
      expect(calls.first.url.query, isNot(contains('test-key')));
      expect(calls.first.headers['Authorization'], 'Bearer test-key');
      // Requests spaced for the free plan's 5 a minute.
      expect(waits, [const Duration(seconds: 13)]);
    },
  );

  test(
    'during the session, today\'s daily bar is not saved as a close',
    () async {
      now = DateTime.utc(2026, 12, 4, 18); // Friday, market open.
      await service().sync();
      expect(await points(), [
        (DateTime.utc(2026, 12, 3, 21), d('600')),
        (DateTime.utc(2026, 12, 4, 16), d('605')),
      ]);
    },
  );

  test('once per trading day; after a new close only what is new', () async {
    await service().sync();
    calls.clear();
    await service().sync();
    expect(calls, isEmpty, reason: 'nothing closed since');

    now = DateTime.utc(2026, 12, 7, 22); // Monday, after the close.
    await service().sync();
    // From 3 days before Friday's close.
    expect(calls.first.url.path, contains('/day/2026-12-01/2026-12-07'));
  });

  test('one asset can be synced even if it is not held', () async {
    const spy = Asset(
      symbol: 'SPY',
      name: 'SPDR S&P 500',
      market: Market.us,
      kind: AssetKind.etf,
      currency: 'USD',
    );
    final r = await service().sync(only: spy);
    expect(r.updated, 1);
    expect(calls.every((c) => c.url.path.contains('/SPY/')), isTrue);
    calls.clear();
    await service().sync(only: spy);
    expect(calls, isEmpty, reason: 'already synced today');
  });

  test('a rate limit waits a minute and retries once', () async {
    responses = [429];
    final r = await service().sync();
    expect(r.updated, 1);
    expect(waits.first, const Duration(minutes: 1));
  });

  test('a bad key stops it and leaves the asset pending', () async {
    responses = [401];
    final r = await service().sync();
    expect(r.updated, 0);
    expect(r.pending, 1);
    expect(r.error, contains('no es válida'));
    expect(await points(), isEmpty);
  });

  test('if the plan refuses hourly prices, the daily ones are kept', () async {
    responses = [200, 403];
    final r = await service().sync();
    expect(r.updated, 1);
    expect((await points()).map((p) => p.$2), [d('600'), d('610')]);
  });
}
