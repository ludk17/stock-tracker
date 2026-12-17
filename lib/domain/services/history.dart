import 'package:decimal/decimal.dart';

import '../models/models.dart';
import '../models/movements.dart';
import 'market_hours.dart';
import 'portfolio_math.dart';
import 'trade_preview.dart';

/// Where a range starts. "ALL" starts at [firstEvent] (or a year back when
/// there is nothing yet); the others never start before it either, so a new
/// portfolio does not show a long flat line of zeros.
///
/// "1D" starts at the previous close of [markets] (the earliest one when
/// they differ; see [MarketHours.dayReference]), or 24 h back for crypto
/// only.
DateTime rangeStart(
  ChartRange range,
  DateTime now, {
  DateTime? firstEvent,
  Iterable<Market> markets = const [],
}) {
  final start = switch (range) {
    ChartRange.h1 => now.subtract(const Duration(hours: 1)),
    ChartRange.d1 => dayStart(markets, now),
    ChartRange.w1 => now.subtract(const Duration(days: 7)),
    ChartRange.m1 => now.subtract(const Duration(days: 30)),
    ChartRange.ytd => DateTime(now.year),
    ChartRange.y1 => now.subtract(const Duration(days: 365)),
    ChartRange.all => firstEvent ?? now.subtract(const Duration(days: 365)),
  };
  return firstEvent != null && firstEvent.isAfter(start) ? firstEvent : start;
}

/// The earliest [MarketHours.dayReference] of [markets]; 24 h back when
/// there is none.
DateTime dayStart(Iterable<Market> markets, DateTime now) {
  DateTime? start;
  for (final m in markets.toSet()) {
    final ref = MarketHours.dayReference(m, now);
    if (start == null || ref.isBefore(start)) start = ref;
  }
  return start ?? now.subtract(const Duration(days: 1));
}

/// Evenly spaced times from [start] to [now], [now] included, with at most
/// [maxPoints] points.
List<DateTime> timeGrid(DateTime start, DateTime now, {int maxPoints = 120}) {
  final span = now.difference(start);
  if (span <= Duration.zero) return [now];
  final steps = maxPoints - 1;
  final step = span ~/ steps;
  if (step == Duration.zero) return [start, now];
  return [for (var i = 0; i < steps; i++) start.add(step * i), now];
}

/// The value of [series] (sorted by time) in effect at [t]: the last point
/// at or before it. Null when [t] is before the first point.
Decimal? valueAt(List<PricePoint> series, DateTime t) {
  var lo = 0;
  var hi = series.length - 1;
  Decimal? found;
  while (lo <= hi) {
    final mid = (lo + hi) >> 1;
    if (series[mid].time.isAfter(t)) {
      hi = mid - 1;
    } else {
      found = series[mid].value;
      lo = mid + 1;
    }
  }
  return found;
}

/// Points of [series] within [start]..[now] for an asset chart: the price in
/// effect at [start] (if known), the stored points after it, and [current]
/// at [now].
List<PricePoint> rangeSeries(
  List<PricePoint> series,
  DateTime start,
  DateTime now,
  Decimal current,
) {
  final atStart = valueAt(series, start);
  return [
    if (atStart != null) PricePoint(start, atStart),
    for (final p in series)
      if (p.time.isAfter(start) && p.time.isBefore(now)) p,
    PricePoint(now, current),
  ];
}

/// One asset's movements and what is known of its price.
class AssetTrack {
  AssetTrack({
    required this.asset,
    required this.movements,
    required List<PricePoint> prices,
    required this.current,
  }) : prices = _withTrades(prices, movements);

  final Asset asset;
  final List<AssetMovement> movements;

  /// Stored price points plus the price of every buy and sell, sorted. The
  /// trade prices fill the gap before the app started saving prices. A
  /// trade at 0 (a gift or reward) says nothing about the market price, so
  /// it is left out.
  final List<PricePoint> prices;
  final Decimal current;

  static List<PricePoint> _withTrades(
    List<PricePoint> stored,
    List<AssetMovement> movements,
  ) => [
    ...stored,
    for (final m in movements)
      if (m.type != MovementType.dividend && m.unitPrice > Decimal.zero)
        PricePoint(m.occurredAt, m.unitPrice),
  ]..sort((a, b) => a.time.compareTo(b.time));

  /// Price at [t]; [current] at or after [now].
  Decimal priceAt(DateTime t, DateTime now) =>
      !t.isBefore(now) ? current : (valueAt(prices, t) ?? current);
}

/// What one position made from [from] to [now], in the asset's currency:
/// its value now, minus its value at [from], minus what was bought since,
/// plus what was sold since (fees count as cost), plus the net dividends
/// received since. A buy within the range counts from its own price, not
/// from the price at [from]: bought at the year's low, the year shows a
/// gain even if the stock is down since January. The dividends matter for
/// funds like SGOV, whose price barely moves and pays out its return.
Decimal positionChange(AssetTrack track, DateTime from, DateTime now) {
  final startQty = heldAt(track.movements, from);
  final startValue = startQty == Decimal.zero
      ? Decimal.zero
      : startQty * track.priceAt(from, now);
  var bought = Decimal.zero;
  var sold = Decimal.zero;
  var dividends = Decimal.zero;
  for (final m in track.movements) {
    if (!m.occurredAt.isAfter(from) || m.occurredAt.isAfter(now)) continue;
    switch (m.type) {
      case MovementType.buy:
        bought += m.quantity * m.unitPrice + m.fee;
      case MovementType.sell:
        sold += m.quantity * m.unitPrice - m.fee;
      case MovementType.dividend:
        dividends += m.netAmount;
    }
  }
  final endValue = heldAt(track.movements, now) * track.current;
  return endValue - startValue - bought + sold + dividends;
}

/// The value of a portfolio (or of several) at each time of [grid], in USD:
/// every asset's quantity held at that time × its price then, plus the cash
/// then. Also returns the deposits minus withdrawals up to each time.
///
/// Every amount is converted with the latest rate [usdPen] (see DESIGN,
/// "Conversión de moneda").
({List<PricePoint> values, List<Decimal> netFlows}) portfolioHistory({
  required List<DateTime> grid,
  required DateTime now,
  required List<AssetTrack> tracks,
  required List<CashMovement> cashMovements,
  required Decimal? usdPen,
}) {
  Decimal usd(Decimal amount, String currency) =>
      toUsd(amount, currency, usdPen: usdPen);

  // Every change to cash, in time order, already in USD.
  final cashChanges = <({DateTime at, Decimal usd, Decimal flow})>[
    for (final t in tracks)
      for (final m in t.movements)
        (
          at: m.occurredAt,
          usd: usd(cashEffect(m), t.asset.currency),
          flow: Decimal.zero,
        ),
    for (final c in cashMovements)
      (
        at: c.occurredAt,
        usd: c.effects.fold(
          Decimal.zero,
          (sum, e) => sum + usd(e.amount, e.currency),
        ),
        flow: usd(c.externalFlow, c.currency),
      ),
  ]..sort((a, b) => a.at.compareTo(b.at));

  final values = <PricePoint>[];
  final flows = <Decimal>[];
  var cash = Decimal.zero;
  var flow = Decimal.zero;
  var next = 0;
  for (final t in grid) {
    while (next < cashChanges.length && !cashChanges[next].at.isAfter(t)) {
      cash += cashChanges[next].usd;
      flow += cashChanges[next].flow;
      next++;
    }
    var total = cash;
    for (final track in tracks) {
      final qty = heldAt(track.movements, t);
      if (qty == Decimal.zero) continue;
      total += usd(qty * track.priceAt(t, now), track.asset.currency);
    }
    values.add(PricePoint(t, total));
    flows.add(flow);
  }
  return (values: values, netFlows: flows);
}
