import 'dart:convert';

import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stocks_tracker/data/backup/backup_service.dart';
import 'package:stocks_tracker/data/db/database.dart';
import 'package:stocks_tracker/data/db/db_portfolio_repository.dart';
import 'package:stocks_tracker/data/db/market_store.dart';
import 'package:stocks_tracker/domain/models/ledger.dart';
import 'package:stocks_tracker/domain/models/models.dart';
import 'package:stocks_tracker/domain/models/movements.dart';
import 'package:stocks_tracker/domain/services/position_engine.dart';

import '../support/test_app.dart';

Decimal d(String s) => Decimal.parse(s);

const btc = Asset(
  symbol: 'BTC',
  name: 'Bitcoin',
  market: Market.crypto,
  kind: AssetKind.crypto,
  currency: 'USD',
  providerRef: 'bitcoin',
);

void main() {
  late AppDatabase source;
  late AppDatabase target;
  final now = DateTime(2026, 12, 8, 10, 30);

  setUp(() async {
    source = memoryDb();
    target = memoryDb();
    final repo = DbPortfolioRepository(source, now: () => now);
    final main = (await repo.portfolios()).single.id;
    final other = (await repo.createPortfolio('Largo plazo')).id;
    await repo.addCashMovement(
      CashMovement(
        id: 'x',
        portfolioId: other,
        type: CashMovementType.exchange,
        occurredAt: DateTime(2026, 12, 1, 9, 15),
        currency: 'PEN',
        amount: d('348'),
        counterCurrency: 'USD',
        counterAmount: d('100'),
        note: 'casa de cambio',
      ),
    );
    await repo.addMovement(
      btc,
      AssetMovement.buy(
        id: 'x',
        portfolioId: main,
        occurredAt: DateTime(2026, 12, 2),
        quantity: d('0.00012345'),
        unitPrice: d('90000.5'),
        fee: d('0.25'),
      ),
    );
    await MarketStore(source).setSetting('auto_refresh', 'false');
    await MarketStore(source).setSetting('backfill:crypto:BTC', 'x');
  });
  tearDown(() async {
    await source.close();
    await target.close();
  });

  test('a backup restores the same portfolios, movements and cash', () async {
    final service = BackupService(source, now: () => now);
    expect(service.fileName(), 'stockstracker_2026-12-08.json');
    final json = await service.export();
    expect(json, isNot(contains('backfill')), reason: 'no cache bookkeeping');

    final restorer = BackupService(target, now: () => now);
    final backup = restorer.read(json);
    expect(backup.createdAt, now);
    expect((backup.portfolios, backup.assets, backup.movements), (2, 1, 2));
    await restorer.restore(backup);

    final before = DbPortfolioRepository(source);
    final after = DbPortfolioRepository(target);
    expect(
      [for (final p in await after.portfolios()) p.name],
      ['Principal', 'Largo plazo'],
    );
    for (final p in await before.portfolios()) {
      final a = await before.cash(p.id);
      final b = await after.cash(p.id);
      expect(
        [for (final c in b) '${c.currency} ${c.amount}'],
        [for (final c in a) '${c.currency} ${c.amount}'],
      );
    }
    final history = await after.history(const AllPortfolios());
    final buy = history.entries.whereType<TradeEntry>().single.line.movement;
    expect(buy.quantity, d('0.00012345'), reason: 'exact decimals');
    expect(buy.unitPrice, d('90000.5'));
    final exchange = history.entries.whereType<CashEntry>().single.movement;
    expect(exchange.note, 'casa de cambio');
    expect(exchange.occurredAt, DateTime(2026, 12, 1, 9, 15));
    expect(await MarketStore(target).setting('auto_refresh'), 'false');
  });

  test('restoring replaces what was there', () async {
    final repo = DbPortfolioRepository(target);
    await repo.createPortfolio('Se va');
    await BackupService(
      target,
    ).restore(BackupService(target).read(await BackupService(source).export()));
    expect(
      [for (final p in await repo.portfolios()) p.name],
      ['Principal', 'Largo plazo'],
    );
  });

  test('a file that is not a backup is rejected before touching anything', () {
    final s = BackupService(target);
    expect(() => s.read('hola'), throwsA(isA<BackupFormatException>()));
    expect(
      () => s.read(jsonEncode({'app': 'otra', 'format': 1})),
      throwsA(isA<BackupFormatException>()),
    );
    expect(
      () => s.read(
        jsonEncode({
          'app': 'stocks_tracker',
          'format': 99,
          'createdAt': now.toIso8601String(),
        }),
      ),
      throwsA(isA<BackupFormatException>()),
    );
    expect(
      () => s.read(
        jsonEncode({
          'app': 'stocks_tracker',
          'format': 1,
          'createdAt': now.toIso8601String(),
          'portfolios': [
            {'id': 1, 'name': 'X'}, // no createdAt
          ],
          'assets': [],
          'movements': [],
        }),
      ),
      throwsA(isA<BackupFormatException>()),
    );
  });

  test('a backup with an impossible sell changes nothing', () async {
    final json =
        jsonDecode(await BackupService(source).export())
            as Map<String, Object?>;
    final buy = (json['movements']! as List)
        .cast<Map<String, Object?>>()
        .firstWhere((m) => m['type'] == 'buy');
    buy['type'] = 'sell';
    final s = BackupService(target);
    await expectLater(
      s.restore(s.read(jsonEncode(json))),
      throwsA(isA<OversellException>()),
    );
    final repo = DbPortfolioRepository(target);
    expect([for (final p in await repo.portfolios()) p.name], ['Principal']);
  });

  test(
    'the history this phone has is kept for the assets in the backup',
    () async {
      const aapl = Asset(
        symbol: 'AAPL',
        name: 'Apple Inc',
        market: Market.us,
        kind: AssetKind.stock,
        currency: 'USD',
      );
      // This phone created its assets in another order: ids differ.
      final store = MarketStore(target);
      await store.savePoints(aapl, [PricePoint(DateTime(2026, 11, 1), d('1'))]);
      await store.savePoints(btc, [
        PricePoint(DateTime(2026, 11, 1), d('70000')),
        PricePoint(DateTime(2026, 11, 2), d('71000')),
      ]);
      await store.setSetting('backfill:crypto:BTC', 'x');
      await store.setSetting('history:us:AAPL', 'x');

      final s = BackupService(target);
      await s.restore(s.read(await BackupService(source).export()));

      final repo = DbPortfolioRepository(target, now: () => now);
      final detail = await repo.assetDetail(
        const AllPortfolios(),
        btc,
        ChartRange.all,
      );
      expect(
        detail.priceHistory.map((p) => p.value).take(2),
        [d('70000'), d('71000')],
        reason: 'BTC is in the backup: its history moved to its new id',
      );
      expect(await store.setting('backfill:crypto:BTC'), 'x');
      expect(
        await store.setting('history:us:AAPL'),
        isNull,
        reason: 'AAPL is not in the backup',
      );
      expect(await target.select(target.pricePoints).get(), hasLength(2));
    },
  );

  test('favorites survive a backup', () async {
    const voo = Asset(
      symbol: 'VOO',
      name: 'Vanguard S&P 500 ETF',
      market: Market.us,
      kind: AssetKind.etf,
      currency: 'USD',
    );
    var clock = now;
    final repo = DbPortfolioRepository(source, now: () => clock);
    await repo.watch(AssetQuote(voo, d('600')));
    clock = clock.add(const Duration(minutes: 1));
    await repo.watch(AssetQuote(btc, d('90000')));

    final json = await BackupService(source, now: () => now).export();
    final restorer = BackupService(target, now: () => now);
    // Something already watched here is replaced too.
    final targetRepo = DbPortfolioRepository(target, now: () => now);
    await targetRepo.watch(
      AssetQuote(
        const Asset(
          symbol: 'NVDA',
          name: 'Nvidia',
          market: Market.us,
          kind: AssetKind.stock,
          currency: 'USD',
        ),
        d('180'),
      ),
    );
    await restorer.restore(restorer.read(json));

    expect([for (final w in await targetRepo.watchlist()) w.asset], [voo, btc]);
  });

  test('a backup made before favorites existed still restores', () async {
    final json =
        jsonDecode(await BackupService(source, now: () => now).export())
            as Map<String, Object?>;
    json.remove('watchlist');
    final restorer = BackupService(target, now: () => now);
    await restorer.restore(restorer.read(jsonEncode(json)));
    expect(
      await DbPortfolioRepository(target, now: () => now).watchlist(),
      isEmpty,
    );
  });
}
