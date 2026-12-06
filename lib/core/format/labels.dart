import 'package:intl/intl.dart';

import '../../domain/models/models.dart';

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
