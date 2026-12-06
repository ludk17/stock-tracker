import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';

import '../format/formatters.dart';
import '../theme/app_theme.dart';

Color changeColor(Decimal value) {
  if (value > Decimal.zero) return AppColors.positive;
  if (value < Decimal.zero) return AppColors.negative;
  return AppColors.neutral;
}

/// ▲/▼ indicator for a change. Shows the amount, the percentage, or both.
///
/// [ChangeStyle.inline] is plain colored text (headers);
/// [ChangeStyle.pill] has a tinted background (list rows).
enum ChangeStyle { inline, pill }

class ChangeBadge extends StatelessWidget {
  const ChangeBadge({
    super.key,
    required this.pct,
    this.amount,
    this.currency = 'USD',
    this.style = ChangeStyle.inline,
    this.fontSize = 14,
  });

  final Decimal pct;
  final Decimal? amount;
  final String currency;
  final ChangeStyle style;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final color = changeColor(amount ?? pct);
    final arrow = pct > Decimal.zero
        ? '▲'
        : pct < Decimal.zero
        ? '▼'
        : '•';
    final text = amount == null
        ? '$arrow ${formatPercent(pct, signed: false)}'
        : '$arrow ${formatMoney(amount!, currency, signed: true)} (${formatPercent(pct)})';

    final label = Text(
      text,
      maxLines: 1,
      style: TextStyle(
        color: color,
        fontSize: fontSize,
        fontWeight: FontWeight.w600,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );

    if (style == ChangeStyle.inline) return label;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: label,
    );
  }
}
