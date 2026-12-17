import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stocks_tracker/domain/models/ledger.dart';
import 'package:stocks_tracker/domain/models/models.dart';
import 'package:stocks_tracker/domain/models/movements.dart';

Decimal d(String s) => Decimal.parse(s);

const aapl = Asset(
  symbol: 'AAPL',
  name: 'Apple Inc',
  market: Market.us,
  kind: AssetKind.stock,
  currency: 'USD',
);

void main() {
  final buy = TradeEntry(
    aapl,
    BuyLine(
      AssetMovement.buy(
        id: '2',
        portfolioId: '1',
        occurredAt: DateTime(2026, 12, 5, 23, 59),
        quantity: d('1'),
        unitPrice: d('200'),
      ),
      total: d('200'),
      pnl: Decimal.zero,
      pnlPct: Decimal.zero,
    ),
  );
  final exchange = CashEntry(
    CashMovement(
      id: '1',
      portfolioId: '1',
      type: CashMovementType.exchange,
      occurredAt: DateTime(2026, 12, 1, 9),
      currency: 'PEN',
      amount: d('348'),
      counterCurrency: 'USD',
      counterAmount: d('100'),
    ),
  );
  final deposit = CashEntry(
    CashMovement(
      id: '0',
      portfolioId: '1',
      type: CashMovementType.deposit,
      occurredAt: DateTime(2026, 11, 30),
      currency: 'PEN',
      amount: d('500'),
    ),
  );
  final all = [buy, exchange, deposit];

  test('an empty filter lets everything through', () {
    const f = MovementFilter();
    expect(f.isEmpty, isTrue);
    expect(f.apply(all), all);
  });

  test('the cash group covers deposits, withdrawals and exchanges', () {
    expect(const MovementFilter(kind: KindFilter.cash).apply(all), [
      exchange,
      deposit,
    ]);
    expect(const MovementFilter(kind: KindFilter.buys).apply(all), [buy]);
  });

  test('an exchange matches both of its currencies', () {
    expect(const MovementFilter(currency: 'USD').apply(all), [buy, exchange]);
    expect(const MovementFilter(currency: 'PEN').apply(all), [
      exchange,
      deposit,
    ]);
  });

  test('an asset filter leaves cash movements out', () {
    expect(const MovementFilter(asset: aapl).apply(all), [buy]);
  });

  test('a date range includes both whole days', () {
    final f = MovementFilter(
      from: DateTime(2026, 12, 1),
      to: DateTime(2026, 12, 5),
    );
    expect(f.apply(all), [buy, exchange]);
  });

  test('copyWith clears a field only when asked', () {
    const f = MovementFilter(currency: 'USD', asset: aapl);
    expect(f.copyWith(kind: KindFilter.sells).currency, 'USD');
    expect(f.copyWith(currency: () => null).currency, isNull);
    expect(f.copyWith(currency: () => null).asset, aapl);
  });

  test('the rate of an exchange is soles per dollar either way', () {
    expect(penPerUsd(exchange.movement), d('3.48'));
    expect(penPerUsd(deposit.movement), isNull);
  });

  test('newest first, then the last recorded', () {
    final sorted = [deposit, buy, exchange]..sort(newestEntryFirst);
    expect(sorted, all);
  });
}
