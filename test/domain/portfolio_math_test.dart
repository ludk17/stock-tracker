import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stocks_tracker/domain/models/models.dart';
import 'package:stocks_tracker/domain/services/portfolio_math.dart';

Decimal d(String v) => Decimal.parse(v);

const _asset = Asset(
  symbol: 'VOO',
  name: 'Vanguard',
  market: Market.us,
  kind: AssetKind.etf,
  currency: 'USD',
);

void main() {
  test('toUsd converts PEN with soles per dollar', () {
    expect(toUsd(d('347.7'), 'PEN', usdPen: d('3.477')), d('100'));
    expect(toUsd(d('50'), 'USD', usdPen: d('3.477')), d('50'));
  });

  test('seriesChange compares first and last points', () {
    final t = DateTime(2026);
    final change = seriesChange([
      PricePoint(t, d('200')),
      PricePoint(t, d('210')),
    ]);
    expect(change.amount, d('10'));
    expect(change.pct, d('0.05'));
  });

  test('mergeAndSortHoldings merges same asset and sorts by value desc', () {
    Holding h(String qty, String value, {Asset asset = _asset}) => Holding(
      asset: asset,
      quantity: d(qty),
      price: d('1'),
      marketValueUsd: d(value),
      changePct: Decimal.zero,
      changeUsd: d('10'),
    );
    const other = Asset(
      symbol: 'BTC',
      name: 'Bitcoin',
      market: Market.crypto,
      kind: AssetKind.crypto,
      currency: 'USD',
    );

    final result = mergeAndSortHoldings([
      h('1', '100'),
      h('5', '500', asset: other),
      h('2', '200'),
    ]);

    expect(result.map((e) => e.asset.symbol), ['BTC', 'VOO']);
    expect(result[1].quantity, d('3'));
    expect(result[1].marketValueUsd, d('300'));
    expect(result[1].changeUsd, d('20'));
  });

  test('sumCash groups by currency with USD first', () {
    final result = sumCash([
      CashBalance(currency: 'PEN', amount: d('10')),
      CashBalance(currency: 'USD', amount: d('5')),
      CashBalance(currency: 'PEN', amount: d('2.5')),
    ]);
    expect(result.map((c) => c.currency), ['USD', 'PEN']);
    expect(result[1].amount, d('12.5'));
  });
}
