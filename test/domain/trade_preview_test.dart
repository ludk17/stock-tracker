import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stocks_tracker/domain/models/movements.dart';
import 'package:stocks_tracker/domain/services/trade_preview.dart';

Decimal d(String v) => Decimal.parse(v);

void main() {
  final existing = [
    AssetMovement.buy(
      id: 'b1',
      portfolioId: 'a',
      occurredAt: DateTime(2026, 1, 1),
      quantity: d('10'),
      unitPrice: d('100'),
      fee: d('10'),
    ),
  ];

  test('a buy takes quantity × price + fee from cash', () {
    final p = previewTrade(
      existing,
      AssetMovement.buy(
        id: 'new',
        portfolioId: 'a',
        occurredAt: DateTime(2026, 2, 1),
        quantity: d('2'),
        unitPrice: d('50'),
        fee: d('1'),
      ),
      d('100'),
    );
    expect(p.cashDelta, d('-101'));
    expect(p.isValid, isTrue);
  });

  test('a sell previews realized gain at average cost', () {
    final p = previewTrade(
      existing,
      AssetMovement.sell(
        id: 'new',
        portfolioId: 'a',
        occurredAt: DateTime(2026, 2, 1),
        quantity: d('5'),
        unitPrice: d('120'),
        fee: d('1'),
      ),
      d('120'),
    );
    // avg 101 → proceeds 599, cost 505
    expect(p.cashDelta, d('599'));
    expect(p.avgCostAtSale, d('101'));
    expect(p.realized, d('94'));
  });

  test('selling more than held, or before buying, is an error', () {
    AssetMovement sell(DateTime at, String q) => AssetMovement.sell(
      id: 'new',
      portfolioId: 'a',
      occurredAt: at,
      quantity: d(q),
      unitPrice: d('1'),
    );
    expect(
      previewTrade(existing, sell(DateTime(2026, 2, 1), '11'), d('1')).isValid,
      isFalse,
    );
    expect(
      previewTrade(existing, sell(DateTime(2025, 12, 1), '1'), d('1')).isValid,
      isFalse,
    );
  });

  test('heldAt counts only movements up to the date', () {
    expect(heldAt(existing, DateTime(2025, 12, 31)), Decimal.zero);
    expect(heldAt(existing, DateTime(2026, 1, 2)), d('10'));
  });
}
