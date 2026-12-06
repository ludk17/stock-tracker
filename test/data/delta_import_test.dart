import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stocks_tracker/data/db/database.dart';
import 'package:stocks_tracker/data/db/db_portfolio_repository.dart';
import 'package:stocks_tracker/data/db/market_store.dart';
import 'package:stocks_tracker/data/import/delta_csv.dart';
import 'package:stocks_tracker/data/import/delta_importer.dart';
import 'package:stocks_tracker/domain/models/models.dart';
import 'package:stocks_tracker/domain/models/movements.dart';
import 'package:stocks_tracker/domain/services/position_engine.dart';

import '../support/test_app.dart';

Decimal d(String s) => Decimal.parse(s);

const header =
    '"Date","Way","Base amount","Base currency (name)","Base type",'
    '"Quote amount","Quote currency","Exchange","Sent/Received from",'
    '"Sent to","Fee amount","Fee currency (name)","Broker","Notes",'
    '"Sync Base Holding","Leverage Metadata"';

String row(
  String date,
  String way,
  String base,
  String asset,
  String type, {
  String quote = '',
  String fee = '',
  String notes = '',
}) =>
    '"$date","$way",$base,"$asset","$type",$quote,'
    '"${quote.isEmpty ? '' : 'USD'}",,,,$fee,"${fee.isEmpty ? '' : 'USD'}",'
    '"","$notes",false,';

const usd = 'USD (United States dollar)';
const voo = 'VOO (Vanguard S&P 500 ETF)';
const nvda = 'NVDA (NVIDIA Corp)';
const btc = 'BTC (Bitcoin)';

/// Every kind of row found in a real export, with invented amounts.
final sample = [
  header,
  row(
    '2024-01-02T15:00:00.000Z',
    'DEPOSIT',
    '1000',
    usd,
    'FIAT',
    notes: 'Depósito',
  ),
  // A buy: 2 VOO for $800 total plus a $1 fee, and Delta's cash mirror.
  row(
    '2024-01-03T15:00:00.000Z',
    'BUY',
    '2',
    voo,
    'FUND',
    quote: '800',
    fee: '1',
  ),
  row(
    '2024-01-03T15:00:00.000Z',
    'WITHDRAW',
    '801',
    usd,
    'FIAT',
    notes: 'SYNC-BASE-HOLDINGS_BUY_VOO/USD',
  ),
  // A dividend: gross 10, tax 3, net 7.
  row(
    '2024-03-01T15:00:00.000Z',
    'DIVIDEND',
    '10',
    voo,
    'FUND',
    quote: '10',
    fee: '3',
  ),
  row(
    '2024-03-01T15:00:00.000Z',
    'DEPOSIT',
    '7',
    usd,
    'FIAT',
    notes: 'SYNC-BASE-HOLDINGS_DIVIDEND_VOO/USD',
  ),
  // A dividend whose mirror Delta tagged as BUY.
  row(
    '2024-04-01T15:00:00.000Z',
    'DIVIDEND',
    '1',
    voo,
    'FUND',
    quote: '1',
    fee: '0.3',
  ),
  row(
    '2024-04-01T15:00:00.000Z',
    'DEPOSIT',
    '0.7',
    usd,
    'FIAT',
    notes: 'SYNC-BASE-HOLDINGS_BUY_VOO/USD',
  ),
  // A reward share (no cash) and a dividend at the same time (with cash).
  row('2024-05-01T15:00:00.000Z', 'BUY', '0.01', nvda, 'STOCK', quote: '1.5'),
  row(
    '2024-05-01T15:00:00.000Z',
    'DIVIDEND',
    '0.01',
    nvda,
    'STOCK',
    quote: '0.01',
  ),
  row(
    '2024-05-01T15:00:00.000Z',
    'DEPOSIT',
    '0.01',
    usd,
    'FIAT',
    notes: 'SYNC-BASE-HOLDINGS_DIVIDEND_NVDA/USD',
  ),
  // A sell of 1 VOO for $450 minus a $1 fee.
  row(
    '2024-06-01T15:00:00.000Z',
    'SELL',
    '1',
    voo,
    'FUND',
    quote: '450',
    fee: '1',
  ),
  row(
    '2024-06-01T15:00:00.000Z',
    'DEPOSIT',
    '449',
    usd,
    'FIAT',
    notes: 'SYNC-BASE-HOLDINGS_SELL_VOO/USD',
  ),
  // Crypto paid from the main cash.
  row(
    '2024-07-01T15:00:00.000Z',
    'BUY',
    '0.0003',
    btc,
    'CRYPTO',
    quote: '20',
    fee: '0.2',
  ),
  row(
    '2024-07-01T15:00:00.000Z',
    'WITHDRAW',
    '20.2',
    usd,
    'FIAT',
    notes: 'SYNC-BASE-HOLDINGS_BUY_BTC/USD',
  ),
  // A fee charged by the broker.
  row(
    '2024-08-01T15:00:00.000Z',
    'WITHDRAW',
    '9.9',
    usd,
    'FIAT',
    notes: 'Comisión depósito',
  ),
].join('\n');

void main() {
  group('DeltaCsv', () {
    late DeltaPlan plan;
    setUp(() => plan = DeltaCsv.parse(sample));

    test('skips the cash mirrors and still matches Delta\'s cash', () {
      expect(plan.skippedSync, 6);
      expect(plan.cashMatches, isTrue, reason: '${plan.derivedCashUsd}');
      // 1000 − 801 + 7 + 0.7 + 0.01 + 449 − 20.2 − 9.9
      expect(plan.deltaCashUsd, d('625.61'));
    });

    test('unit price is the total over the quantity; fee apart', () {
      final buy = plan.movements.whereType<PlannedTrade>().first;
      expect(buy.asset.symbol, 'VOO');
      expect(buy.asset.kind, AssetKind.etf);
      expect(buy.movement.unitPrice, d('400'));
      expect(buy.movement.fee, d('1'));
    });

    test('a dividend is gross minus tax', () {
      final div = plan.movements.whereType<PlannedTrade>().firstWhere(
        (p) => p.movement.type == MovementType.dividend,
      );
      expect(div.movement.netAmount, d('7'));
      expect(div.movement.taxWithheld, d('3'));
    });

    test('a reward without cash gets an offsetting deposit', () {
      final offsets = plan.movements.whereType<PlannedCash>().where(
        (p) => p.movement.note?.startsWith('Sin cash') ?? false,
      );
      expect(offsets.single.movement.amount, d('1.5'));
    });

    test('crypto stays in the same import, with no transfer', () {
      final btcBuy = plan.movements.whereType<PlannedTrade>().singleWhere(
        (p) => p.asset.symbol == 'BTC',
      );
      expect(btcBuy.asset.market, Market.crypto);
      expect(btcBuy.asset.providerRef, 'bitcoin');
      expect(
        plan.movements.whereType<PlannedCash>().where(
          (p) => p.movement.amount == d('20.2'),
        ),
        isEmpty,
      );
    });

    test('a buy paid with USDT is valued at what the USDT sold for', () {
      const usdt = 'USDT (Tether)';
      final csv = [
        header,
        // 99 USDT bought with dollars paid outside Delta (no SYNC row).
        row(
          '2025-12-31T11:00:00.000Z',
          'BUY',
          '99',
          usdt,
          'CRYPTO',
          quote: '99.9',
          fee: '0.1',
        ),
        // BTC for 98 USDT + 1 USDT fee; Delta sells the 99 USDT for $98.01.
        '"2025-12-31T14:00:00.000Z","BUY",0.001,"$btc","CRYPTO",98,'
            '"USDT",,,,1,"USDT","","",true,',
        '"2025-12-31T14:00:00.000Z","SELL",99,"$usdt","CRYPTO",98.01,'
            '"USD",,,,,,"","SYNC-BASE-HOLDINGS_BUY_BTC/USDT",false,',
        row(
          '2026-01-01T11:00:00.000Z',
          'BUY',
          '0.01',
          'SOL* (Solana)',
          'CRYPTO',
          quote: '2',
        ),
      ].join('\n');
      final plan = DeltaCsv.parse(csv);
      final trades = plan.movements.whereType<PlannedTrade>().toList();
      final btcBuy = trades.singleWhere((p) => p.asset.symbol == 'BTC');
      // 98.01 USD split 98 : 1 between price and fee.
      expect(
        (btcBuy.movement.quantity * btcBuy.movement.unitPrice).round(scale: 8),
        d('97.02'),
      );
      expect(btcBuy.movement.fee.round(scale: 8), d('0.99'));
      final usdtSell = trades.singleWhere(
        (p) => p.movement.type == MovementType.sell,
      );
      expect(usdtSell.asset.symbol, 'USDT');
      expect(trades.last.asset.symbol, 'SOL');
      expect(trades.last.asset.providerRef, 'solana');
      expect(plan.cashMatches, isTrue);
    });

    test('a file that is not from Delta is rejected', () {
      expect(
        () => DeltaCsv.parse('a,b,c\n1,2,3'),
        throwsA(isA<DeltaFormatException>()),
      );
    });

    test('CSV parser handles quotes, commas and newlines in fields', () {
      expect(DeltaCsv.parseCsv('"a,b","c ""d""",e\r\n"x\ny",,z'), [
        ['a,b', 'c "d"', 'e'],
        ['x\ny', '', 'z'],
      ]);
    });
  });

  group('DeltaImporter', () {
    late AppDatabase db;
    late DbPortfolioRepository repo;
    late DeltaImporter importer;

    setUp(() {
      db = memoryDb();
      repo = DbPortfolioRepository(db);
      importer = DeltaImporter(repo, MarketStore(db));
    });
    tearDown(() => db.close());

    test('everything goes to Principal by default', () async {
      final preview = await importer.preview(sample);
      await importer.run(preview, preview.defaultPortfolioId);
      final portfolios = await repo.portfolios();
      expect(portfolios.map((p) => p.name), ['Principal']);
      final main = portfolios.single.id;

      expect(
        (await repo.cash(main)).single.amount.round(scale: 8),
        d('625.61'),
      );
      const vooAsset = Asset(
        symbol: 'VOO',
        name: '',
        market: Market.us,
        kind: AssetKind.etf,
        currency: 'USD',
      );
      final detail = await repo.assetDetail(
        SinglePortfolio(main),
        vooAsset,
        ChartRange.all,
      );
      expect(detail.position.summary.quantity, d('1'));
      expect(detail.position.summary.realized, d('449') - d('400.5'));
      expect(detail.position.summary.dividendsNet, d('7.7'));
      final o = await repo.overview(SinglePortfolio(main), ChartRange.d1);
      expect(o.holdings.map((h) => h.asset.symbol), contains('BTC'));
    });

    test('it can go to another portfolio', () async {
      final other = await repo.createPortfolio('Hapi');
      final preview = await importer.preview(sample);
      expect(preview.portfolios.map((p) => p.name), ['Principal', 'Hapi']);
      await importer.run(preview, other.id);
      final main = (await repo.portfolios()).first.id;
      expect(await repo.cash(main), isEmpty);
      expect(
        (await repo.cash(other.id)).single.amount.round(scale: 8),
        d('625.61'),
      );
    });

    test('the same file cannot be imported twice', () async {
      final first = await importer.preview(sample);
      await importer.run(first, first.defaultPortfolioId);
      final again = await importer.preview(sample);
      expect(again.alreadyImported, isTrue);
      expect(again.withData, {first.defaultPortfolioId});
    });

    test('an oversell rolls the whole import back', () async {
      final bad = [
        header,
        row('2024-01-02T15:00:00.000Z', 'DEPOSIT', '100', usd, 'FIAT'),
        row(
          '2024-01-03T15:00:00.000Z',
          'SELL',
          '5',
          voo,
          'FUND',
          quote: '2000',
        ),
      ].join('\n');
      final preview = await importer.preview(bad);
      await expectLater(
        importer.run(preview, preview.defaultPortfolioId),
        throwsA(isA<OversellException>()),
      );
      final main = (await repo.portfolios()).single.id;
      expect(await repo.cash(main), isEmpty);
    });
  });
}
