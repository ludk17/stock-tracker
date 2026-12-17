import 'package:decimal/decimal.dart';
import 'package:intl/intl.dart';

const _symbols = {'USD': r'$', 'PEN': 'S/ '};

String currencySymbol(String currency) => _symbols[currency] ?? '$currency ';

/// Formats a money amount. Rounds in Decimal first, so the conversion to a
/// number for display never introduces float drift in the shown digits.
String formatMoney(Decimal amount, String currency, {bool signed = false}) {
  final rounded = amount.round(scale: 2);
  final abs = rounded.abs();
  final digits = NumberFormat('#,##0.00', 'en_US').format(abs.toDouble());
  final sign = rounded < Decimal.zero
      ? '−'
      : (signed && rounded > Decimal.zero ? '+' : '');
  return '$sign${currencySymbol(currency)}$digits';
}

/// Formats a unit price. Crypto keeps up to 8 decimals (SHIB costs a
/// fraction of a cent), with at least 2 and no trailing zeros beyond them;
/// everything else is money with 2.
String formatPrice(Decimal price, String currency, {bool crypto = false}) {
  if (!crypto) return formatMoney(price, currency);
  final rounded = price.round(scale: 8);
  final parts = rounded.abs().toString().split('.');
  final whole = NumberFormat('#,##0', 'en_US').format(int.parse(parts[0]));
  final frac = (parts.length > 1 ? parts[1] : '')
      .replaceAll(RegExp(r'0+$'), '')
      .padRight(2, '0');
  final sign = rounded < Decimal.zero ? '−' : '';
  return '$sign${currencySymbol(currency)}$whole.$frac';
}

/// Formats an amount with 2 decimals and no currency symbol, signed:
/// "+1,632.01", "−12.50".
String formatSignedAmount(Decimal amount) {
  final rounded = amount.round(scale: 2);
  final digits = NumberFormat(
    '#,##0.00',
    'en_US',
  ).format(rounded.abs().toDouble());
  final sign = rounded < Decimal.zero
      ? '−'
      : (rounded > Decimal.zero ? '+' : '');
  return '$sign$digits';
}

/// Formats a fraction (0.0123 = 1.23%) as a percentage.
String formatPercent(Decimal fraction, {bool signed = true}) {
  final pct = (fraction * Decimal.fromInt(100)).round(scale: 2);
  final digits = NumberFormat('#,##0.00', 'en_US').format(pct.abs().toDouble());
  final sign = pct < Decimal.zero
      ? '−'
      : (signed && pct > Decimal.zero ? '+' : '');
  return '$sign$digits%';
}

/// Formats a quantity with up to 8 decimals and no trailing zeros.
String formatQuantity(Decimal quantity) {
  final rounded = quantity.round(scale: 8);
  final parts = rounded.toString().split('.');
  final whole = NumberFormat('#,##0', 'en_US').format(int.parse(parts[0]));
  if (parts.length == 1) return whole;
  final frac = parts[1].replaceAll(RegExp(r'0+$'), '');
  return frac.isEmpty ? whole : '$whole.$frac';
}
