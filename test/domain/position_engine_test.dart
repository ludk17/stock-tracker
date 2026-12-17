import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stocks_tracker/domain/models/movements.dart';
import 'package:stocks_tracker/domain/services/position_engine.dart';

Decimal d(String v) => Decimal.parse(v);
DateTime day(int n) => DateTime(2026, 1, n);

AssetMovement buy(
  int n,
  String q,
  String p, {
  String fee = '0',
  String pf = 'a',
}) => AssetMovement.buy(
  id: 'b$n$pf',
  portfolioId: pf,
  occurredAt: day(n),
  quantity: d(q),
  unitPrice: d(p),
  fee: d(fee),
);

AssetMovement sell(
  int n,
  String q,
  String p, {
  String fee = '0',
  String pf = 'a',
}) => AssetMovement.sell(
  id: 's$n$pf',
  portfolioId: pf,
  occurredAt: day(n),
  quantity: d(q),
  unitPrice: d(p),
  fee: d(fee),
);

void main() {
  test('weighted average: 10@100 + 10@120, sell 10@130 realizes 200', () {
    final r = computePosition([
      buy(1, '10', '100'),
      buy(2, '10', '120'),
      sell(3, '10', '130'),
    ], d('130'));

    expect(r.summary.quantity, d('10'));
    expect(r.summary.avgCost, d('110'));
    expect(r.summary.costBasis, d('1100'));
    expect(r.summary.realized, d('200'));
    expect(r.summary.unrealized, d('200'));
    expect(r.summary.totalInvested, d('2200'));
    expect(r.summary.totalGain, d('400'));
    expect(r.summary.totalGainPct, d('0.1818181818'));

    final sellLine = r.lines.first as SellLine;
    expect(sellLine.avgCostAtSale, d('110'));
    expect(sellLine.realizedPct, d('0.1818181818'));
  });

  test('total gain includes net dividends, not the tax withheld', () {
    final r = computePosition([
      buy(1, '10', '100'),
      AssetMovement.dividend(
        id: 'd2',
        portfolioId: 'p1',
        occurredAt: day(2),
        netAmount: d('35'),
        taxWithheld: d('15'),
      ),
    ], d('100'));

    expect(r.summary.unrealized, Decimal.zero);
    expect(r.summary.dividendsNet, d('35'));
    expect(r.summary.totalGain, d('35'));
    expect(r.summary.totalGainPct, d('0.035'));
  });

  test('fees are part of cost basis and reduce sale proceeds', () {
    final r = computePosition([
      buy(1, '10', '100', fee: '5'),
      sell(2, '5', '110', fee: '5'),
    ], d('110'));

    // cost 1005, avg 100.5; sold 5 → proceeds 545, cost 502.5
    expect(r.summary.realized, d('42.5'));
    expect(r.summary.totalFees, d('10'));
    expect(r.summary.costBasis, d('502.5'));
  });

  test('each buy shows its own informative P&L against the current price', () {
    final r = computePosition([buy(1, '10', '100', fee: '1')], d('110'));
    final line = r.lines.single as BuyLine;
    expect(line.total, d('1001'));
    expect(line.pnl, d('99'));
  });

  test('selling more than held at that date throws', () {
    expect(
      () => computePosition([buy(2, '5', '100'), sell(1, '5', '100')], d('1')),
      throwsA(isA<OversellException>()),
    );
  });

  test('same time: saved ids order as numbers, an unsaved one goes last', () {
    AssetMovement at(String id, MovementType type) => type == MovementType.buy
        ? AssetMovement.buy(
            id: id,
            portfolioId: 'a',
            occurredAt: day(1),
            quantity: d('5'),
            unitPrice: d('100'),
            fee: Decimal.zero,
          )
        : AssetMovement.sell(
            id: id,
            portfolioId: 'a',
            occurredAt: day(1),
            quantity: d('5'),
            unitPrice: d('100'),
            fee: Decimal.zero,
          );
    // "10" sorts before "2" as text: the sell would come first.
    final saved = computePosition([
      at('10', MovementType.sell),
      at('2', MovementType.buy),
    ], d('1'));
    expect(saved.summary.quantity, Decimal.zero);
    final draft = computePosition([
      at('user-1', MovementType.sell),
      at('2', MovementType.buy),
    ], d('1'));
    expect(draft.summary.quantity, Decimal.zero);
    expect(compareMovementIds('9', '10'), lessThan(0));
  });

  test('closing a position leaves zero cost', () {
    final r = computePosition([
      buy(1, '3', '10'),
      buy(2, '3', '11'),
      sell(3, '6', '12'),
    ], d('12'));
    expect(r.summary.quantity, Decimal.zero);
    expect(r.summary.costBasis, Decimal.zero);
    expect(r.summary.realized, d('9'));
  });

  test('consolidated: each portfolio keeps its own average', () {
    final r = computePosition([
      buy(1, '10', '100', pf: 'a'),
      buy(1, '10', '200', pf: 'b'),
      sell(2, '5', '150', pf: 'a'),
    ], d('150'));

    // Portfolio a avg is 100 → realized 250 (not 0 with a blended 150 avg).
    expect(r.summary.realized, d('250'));
    expect(r.summary.quantity, d('15'));
    expect(r.summary.costBasis, d('2500'));
  });

  test('dividends add net amount and lines are newest first', () {
    final r = computePosition([
      buy(1, '10', '100'),
      AssetMovement.dividend(
        id: 'd',
        portfolioId: 'a',
        occurredAt: day(5),
        netAmount: d('7'),
        taxWithheld: d('3'),
      ),
    ], d('100'));
    expect(r.summary.dividendsNet, d('7'));
    expect(r.summary.dividendTax, d('3'));
    expect(r.lines.first, isA<DividendLine>());
    expect(r.lines.first.movement.grossDividend, d('10'));
  });
}
