import 'package:intl/intl.dart';

import '../../domain/models/models.dart';
import '../../domain/models/movements.dart';

String marketLabel(Market m) => switch (m) {
  Market.us => 'EE. UU.',
  Market.bvl => 'BVL',
  Market.crypto => 'Cripto',
};

String kindLabel(AssetKind k) => switch (k) {
  AssetKind.stock => 'Acción',
  AssetKind.etf => 'ETF',
  AssetKind.crypto => 'Cripto',
};

String cashMovementLabel(CashMovementType t) => switch (t) {
  CashMovementType.deposit => 'Depósito',
  CashMovementType.withdrawal => 'Retiro',
  CashMovementType.exchange => 'Cambio',
};

/// "diciembre 2026", for month headers.
String formatMonth(DateTime t) => DateFormat('MMMM yyyy', 'es').format(t);

/// Date of a chart point, with the precision that suits the range.
String formatPointTime(DateTime t, ChartRange range) {
  final pattern = switch (range) {
    ChartRange.h1 || ChartRange.d1 => 'HH:mm',
    ChartRange.w1 || ChartRange.m1 => 'd MMM, HH:mm',
    _ => 'd MMM yyyy',
  };
  return DateFormat(pattern, 'es').format(t);
}

String formatDate(DateTime t) => DateFormat('d MMM yyyy', 'es').format(t);

String formatTime(DateTime t) => DateFormat('HH:mm', 'es').format(t);

String formatDateTime(DateTime t) => '${formatDate(t)}, ${formatTime(t)}';

/// "1 – 8 dic 2026", "28 nov – 8 dic 2026" or "1 dic 2025 – 8 dic 2026".
String formatDateRange(DateTime from, DateTime to) {
  final end = formatDate(to);
  if (from.year != to.year) return '${formatDate(from)} – $end';
  final start = from.month == to.month
      ? DateFormat('d', 'es').format(from)
      : DateFormat('d MMM', 'es').format(from);
  return '$start – $end';
}
