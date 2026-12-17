import 'package:decimal/decimal.dart';

import '../models/models.dart';

/// There are amounts in soles and no exchange rate has been fetched or
/// entered yet.
class MissingFxException implements Exception {
  const MissingFxException();
  @override
  String toString() =>
      'Falta el tipo de cambio USD/PEN. Actualízalo o ingrésalo en Ajustes.';
}

/// Converts an amount to USD. [usdPen] is soles per dollar; it can be null
/// only while every amount is in USD.
Decimal toUsd(Decimal amount, String currency, {required Decimal? usdPen}) {
  switch (currency) {
    case 'USD':
      return amount;
    case 'PEN':
      if (amount == Decimal.zero) return Decimal.zero;
      if (usdPen == null) throw const MissingFxException();
      return (amount / usdPen).toDecimal(scaleOnInfinitePrecision: 10);
    default:
      throw ArgumentError('Unsupported currency: $currency');
  }
}

/// Change between the first and the last point of a series.
({Decimal amount, Decimal pct}) seriesChange(List<PricePoint> series) {
  if (series.length < 2) return (amount: Decimal.zero, pct: Decimal.zero);
  final first = series.first.value;
  final amount = series.last.value - first;
  final pct = first == Decimal.zero
      ? Decimal.zero
      : (amount / first).toDecimal(scaleOnInfinitePrecision: 10);
  return (amount: amount, pct: pct);
}

/// Merges holdings of the same asset (from different portfolios) into one row
/// and sorts by market value, largest first.
List<Holding> mergeAndSortHoldings(Iterable<Holding> holdings) {
  final byAsset = <String, Holding>{};
  for (final h in holdings) {
    final existing = byAsset[h.asset.id];
    byAsset[h.asset.id] = existing == null
        ? h
        : Holding(
            asset: h.asset,
            quantity: existing.quantity + h.quantity,
            price: h.price,
            marketValueUsd: existing.marketValueUsd + h.marketValueUsd,
            changePct: h.changePct,
            changeUsd: existing.changeUsd + h.changeUsd,
          );
  }
  return byAsset.values.toList()
    ..sort((a, b) => b.marketValueUsd.compareTo(a.marketValueUsd));
}

/// Sums cash balances by currency.
List<CashBalance> sumCash(Iterable<CashBalance> balances) {
  final totals = <String, Decimal>{};
  for (final b in balances) {
    totals[b.currency] = (totals[b.currency] ?? Decimal.zero) + b.amount;
  }
  return [
    for (final e in totals.entries)
      CashBalance(currency: e.key, amount: e.value),
  ]..sort(_usdFirst);
}

int _usdFirst(CashBalance a, CashBalance b) {
  if (a.currency == b.currency) return 0;
  if (a.currency == 'USD') return -1;
  if (b.currency == 'USD') return 1;
  return a.currency.compareTo(b.currency);
}
