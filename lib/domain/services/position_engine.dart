import 'package:decimal/decimal.dart';

import '../models/movements.dart';

/// Thrown when a sell exceeds the quantity held at its date.
class OversellException implements Exception {
  OversellException(this.movement, this.held);
  final AssetMovement movement;
  final Decimal held;

  @override
  String toString() =>
      'Venta de ${movement.quantity} el ${movement.occurredAt}, '
      'pero solo había $held';
}

Decimal _div(Decimal a, Decimal b) => b == Decimal.zero
    ? Decimal.zero
    : (a / b).toDecimal(scaleOnInfinitePrecision: 10);

/// Computes a position from the movements of one asset, valued at
/// [currentPrice]. Movements may span several portfolios: each portfolio
/// keeps its own weighted average cost, and the results are summed.
PositionResult computePosition(
  Iterable<AssetMovement> movements,
  Decimal currentPrice,
) {
  final byPortfolio = <String, List<AssetMovement>>{};
  for (final m in movements) {
    byPortfolio.putIfAbsent(m.portfolioId, () => []).add(m);
  }

  var qty = Decimal.zero;
  var cost = Decimal.zero;
  var realized = Decimal.zero;
  var dividends = Decimal.zero;
  var invested = Decimal.zero;
  var fees = Decimal.zero;
  var tax = Decimal.zero;
  final lines = <MovementLine>[];

  for (final list in byPortfolio.values) {
    final r = _replay(list, currentPrice);
    qty += r.qty;
    cost += r.cost;
    realized += r.realized;
    dividends += r.dividends;
    invested += r.invested;
    fees += r.fees;
    tax += r.tax;
    lines.addAll(r.lines);
  }

  lines.sort(_newestFirst);
  final marketValue = qty * currentPrice;
  final unrealized = marketValue - cost;
  return PositionResult(
    summary: PositionSummary(
      quantity: qty,
      costBasis: cost,
      avgCost: _div(cost, qty),
      marketValue: marketValue,
      unrealized: unrealized,
      unrealizedPct: _div(unrealized, cost),
      realized: realized,
      dividendsNet: dividends,
      totalInvested: invested,
      totalFees: fees,
      dividendTax: tax,
    ),
    lines: lines,
  );
}

/// Replays one portfolio's movements in order (weighted average cost).
({
  Decimal qty,
  Decimal cost,
  Decimal realized,
  Decimal dividends,
  Decimal invested,
  Decimal fees,
  Decimal tax,
  List<MovementLine> lines,
})
_replay(List<AssetMovement> movements, Decimal currentPrice) {
  final ordered = [...movements]..sort(_oldestFirst);
  var qty = Decimal.zero;
  var cost = Decimal.zero;
  var realized = Decimal.zero;
  var dividends = Decimal.zero;
  var invested = Decimal.zero;
  var fees = Decimal.zero;
  var tax = Decimal.zero;
  final lines = <MovementLine>[];

  for (final m in ordered) {
    switch (m.type) {
      case MovementType.buy:
        final total = m.quantity * m.unitPrice + m.fee;
        qty += m.quantity;
        cost += total;
        invested += total;
        fees += m.fee;
        final pnl = m.quantity * currentPrice - total;
        lines.add(BuyLine(m, total: total, pnl: pnl, pnlPct: _div(pnl, total)));
      case MovementType.sell:
        if (m.quantity > qty) throw OversellException(m, qty);
        final avg = _div(cost, qty);
        final proceeds = m.quantity * m.unitPrice - m.fee;
        fees += m.fee;
        // When the position closes, take the exact remaining cost so no
        // rounding residue is left behind.
        final soldCost = m.quantity == qty ? cost : m.quantity * avg;
        final gain = proceeds - soldCost;
        realized += gain;
        cost -= soldCost;
        qty -= m.quantity;
        lines.add(
          SellLine(
            m,
            proceeds: proceeds,
            avgCostAtSale: avg,
            realized: gain,
            realizedPct: _div(gain, soldCost),
          ),
        );
      case MovementType.dividend:
        dividends += m.netAmount;
        tax += m.taxWithheld;
        lines.add(DividendLine(m));
    }
  }
  return (
    qty: qty,
    cost: cost,
    realized: realized,
    dividends: dividends,
    invested: invested,
    fees: fees,
    tax: tax,
    lines: lines,
  );
}

int _oldestFirst(AssetMovement a, AssetMovement b) {
  final byDate = a.occurredAt.compareTo(b.occurredAt);
  return byDate != 0 ? byDate : compareMovementIds(a.id, b.id);
}

/// Order of two movements at the same time: the one recorded first. Stored
/// ids are numbers ("10" after "2"); an id that is not a number belongs to a
/// movement not saved yet, which goes after every saved one.
int compareMovementIds(String a, String b) {
  final x = int.tryParse(a);
  final y = int.tryParse(b);
  if (x != null && y != null) return x.compareTo(y);
  if (x != null) return -1;
  if (y != null) return 1;
  return a.compareTo(b);
}

int _newestFirst(MovementLine a, MovementLine b) =>
    _oldestFirst(b.movement, a.movement);
