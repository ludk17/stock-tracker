import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';

import '../../domain/models/models.dart';
import '../../domain/services/portfolio_math.dart';
import '../format/formatters.dart';
import '../format/labels.dart';
import '../theme/app_theme.dart';
import 'change_badge.dart';

class ValueHeaderData {
  const ValueHeaderData({
    required this.value,
    required this.changeAmount,
    required this.changePct,
    required this.caption,
  });

  /// Header for a chart series. Without [scrub], shows [current] and the
  /// change over the whole range; while scrubbing, the touched point's value
  /// and its change from the start of the range.
  ///
  /// [netFlows], aligned with [series], holds the money deposited minus
  /// withdrawn up to each point. It is subtracted from the change, so a
  /// deposit is not shown as a gain.
  factory ValueHeaderData.fromSeries({
    required List<PricePoint> series,
    required Decimal current,
    required ChartRange range,
    PricePoint? scrub,
    List<Decimal> netFlows = const [],
  }) {
    // By time, not identity: a refresh rebuilds the series while a finger
    // is still on the chart.
    final end = scrub == null || series.isEmpty
        ? series.length - 1
        : series.lastIndexWhere((p) => !p.time.isAfter(scrub.time));
    final change = _change(series, netFlows, end);
    return ValueHeaderData(
      value: scrub?.value ?? current,
      changeAmount: change.amount,
      changePct: change.pct,
      caption: scrub == null
          ? range.description
          : formatPointTime(scrub.time, range),
    );
  }

  static ({Decimal amount, Decimal pct}) _change(
    List<PricePoint> series,
    List<Decimal> flows,
    int end,
  ) {
    if (end < 1) return (amount: Decimal.zero, pct: Decimal.zero);
    final raw = seriesChange([series.first, series[end]]);
    if (flows.length != series.length) return raw;
    final added = flows[end] - flows.first;
    final amount = raw.amount - added;
    // The base is what was there at the start plus what was added since.
    final base =
        series.first.value + (added > Decimal.zero ? added : Decimal.zero);
    final pct = base <= Decimal.zero
        ? Decimal.zero
        : (amount / base).toDecimal(scaleOnInfinitePrecision: 10);
    return (amount: amount, pct: pct);
  }

  final Decimal value;
  final Decimal changeAmount;
  final Decimal changePct;

  /// Range description ("Hoy") or, while scrubbing, the touched point's date.
  final String caption;
}

/// A big value with its change: the portfolio total, or an asset's price.
class ValueHeader extends StatelessWidget {
  const ValueHeader({
    super.key,
    required this.data,
    this.label = 'Valor total',
    this.currency = 'USD',
    this.crypto = false,
  });

  final ValueHeaderData data;
  final String label;
  final String currency;

  /// The value is a crypto price: up to 8 decimals.
  final bool crypto;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.label),
        const SizedBox(height: AppSpacing.xs),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            formatPrice(data.value, currency, crypto: crypto),
            style: AppTextStyles.display,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Row(
          children: [
            Flexible(
              child: ChangeBadge(
                pct: data.changePct,
                amount: data.changeAmount,
                currency: currency,
                fontSize: 15,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(data.caption, style: AppTextStyles.caption),
          ],
        ),
      ],
    );
  }
}
