import 'package:decimal/decimal.dart';

import '../models/movements.dart';
import 'position_engine.dart';

/// How a movement changes the cash of its portfolio, in the asset's currency.
Decimal cashEffect(AssetMovement m) => switch (m.type) {
  MovementType.buy => -(m.quantity * m.unitPrice + m.fee),
  MovementType.sell => m.quantity * m.unitPrice - m.fee,
  MovementType.dividend => m.netAmount,
};

class TradePreview {
  const TradePreview({
    required this.cashDelta,
    this.realized,
    this.realizedPct,
    this.avgCostAtSale,
    this.error,
  });

  final Decimal cashDelta;

  /// Only for sells.
  final Decimal? realized;
  final Decimal? realizedPct;
  final Decimal? avgCostAtSale;

  /// Set when the movement is not valid (e.g. it sells more than was held).
  final String? error;

  bool get isValid => error == null;
}

/// Previews [candidate] against the [existing] movements of the same asset in
/// the same portfolio: its cash effect and, for a sell, the realized gain at
/// the average cost in effect on its date.
TradePreview previewTrade(
  List<AssetMovement> existing,
  AssetMovement candidate,
  Decimal currentPrice,
) {
  final delta = cashEffect(candidate);
  try {
    final result = computePosition([...existing, candidate], currentPrice);
    final line = result.lines.firstWhere((l) => l.movement.id == candidate.id);
    if (line is SellLine) {
      return TradePreview(
        cashDelta: delta,
        realized: line.realized,
        realizedPct: line.realizedPct,
        avgCostAtSale: line.avgCostAtSale,
      );
    }
    return TradePreview(cashDelta: delta);
  } on OversellException catch (e) {
    final when = e.movement.id == candidate.id
        ? 'a esa fecha'
        : 'para una venta posterior';
    return TradePreview(
      cashDelta: delta,
      error: 'No alcanza: tenías ${e.held} $when.',
    );
  }
}

/// Quantity held at [at], counting only movements up to that moment.
Decimal heldAt(List<AssetMovement> movements, DateTime at) {
  var held = Decimal.zero;
  for (final m in movements.where((m) => !m.occurredAt.isAfter(at))) {
    if (m.type == MovementType.buy) held += m.quantity;
    if (m.type == MovementType.sell) held -= m.quantity;
  }
  return held;
}
