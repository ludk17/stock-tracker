import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';

import '../../../core/format/formatters.dart';
import '../../../core/widgets/change_badge.dart';
import '../../../core/widgets/stat_grid.dart';
import '../../../domain/models/movements.dart';

/// Position figures, the first block of the asset detail. Amounts in the
/// asset's currency.
class PositionStats extends StatelessWidget {
  const PositionStats({
    super.key,
    required this.summary,
    required this.currency,
    this.crypto = false,
  });

  final PositionSummary summary;
  final String currency;

  /// Crypto prices keep up to 8 decimals.
  final bool crypto;

  @override
  Widget build(BuildContext context) {
    final s = summary;
    String money(Decimal v) => formatMoney(v, currency);
    StatItem gain(String label, Decimal v) => StatItem(
      label,
      formatMoney(v, currency, signed: true),
      color: changeColor(v),
    );

    return StatGrid(
      items: [
        StatItem('Activos', formatQuantity(s.quantity)),
        StatItem('Valor de mercado', money(s.marketValue)),
        gain('Ganancias totales', s.totalGain),
        StatItem(
          'Costo promedio',
          formatPrice(s.avgCost, currency, crypto: crypto),
        ),
        StatItem('Costo total', money(s.costBasis)),
        StatItem('Dividendos', money(s.dividendsNet)),
        gain('Ganancias\nno realizadas', s.unrealized),
        gain('Ganancias\nrealizadas', s.realized),
        StatItem(
          'Rentabilidad\ntotal',
          formatPercent(s.totalGainPct),
          color: changeColor(s.totalGainPct),
        ),
        StatItem('Total\ninvertido', money(s.totalInvested)),
        StatItem('Comisiones\ntotales', money(s.totalFees)),
        StatItem('Impuestos\nretenidos', money(s.dividendTax)),
      ],
    );
  }
}
