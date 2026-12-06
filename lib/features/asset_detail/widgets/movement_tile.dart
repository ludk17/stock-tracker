import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';

import '../../../core/format/formatters.dart';
import '../../../core/format/labels.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/change_badge.dart';
import '../../../domain/models/movements.dart';

/// One row of an asset's movement timeline: a buy, a sell or a dividend.
class MovementTile extends StatelessWidget {
  const MovementTile({
    super.key,
    required this.line,
    required this.currency,
    this.portfolioName,
    this.crypto = false,
  });

  final MovementLine line;
  final String currency;

  /// Crypto prices keep up to 8 decimals.
  final bool crypto;

  /// Shown only in the consolidated view.
  final String? portfolioName;

  @override
  Widget build(BuildContext context) {
    final m = line.movement;
    String money(Decimal v) => formatMoney(v, currency);
    final trade =
        '${formatQuantity(m.quantity)} × ${formatPrice(m.unitPrice, currency, crypto: crypto)}';

    final (icon, color, title, detail, amount, Widget? badge) = switch (line) {
      BuyLine(:final total, :final pnl, :final pnlPct) => (
        Icons.south_west_rounded,
        AppColors.accent,
        'Compra',
        '$trade · com. ${money(m.fee)}',
        money(total),
        ChangeBadge(
          pct: pnlPct,
          amount: pnl,
          currency: currency,
          style: ChangeStyle.pill,
          fontSize: 12,
        ),
      ),
      SellLine(:final proceeds, :final realized, :final realizedPct) => (
        Icons.north_east_rounded,
        AppColors.marketCrypto,
        'Venta',
        '$trade · com. ${money(m.fee)}',
        money(proceeds),
        ChangeBadge(
          pct: realizedPct,
          amount: realized,
          currency: currency,
          style: ChangeStyle.pill,
          fontSize: 12,
        ),
      ),
      DividendLine() => (
        Icons.payments_outlined,
        AppColors.positive,
        'Dividendo',
        'Bruto ${money(m.grossDividend)} · imp. ${money(m.taxWithheld)}',
        money(m.netAmount),
        null,
      ),
    };

    final dateLine = portfolioName == null
        ? formatDateTime(m.occurredAt)
        : '${formatDateTime(m.occurredAt)} · $portfolioName';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(title, style: AppTextStyles.bodyStrong),
                    const Spacer(),
                    Text(amount, style: AppTextStyles.bodyStrong),
                  ],
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        detail,
                        style: AppTextStyles.caption,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (line is DividendLine)
                      const Text('neto', style: AppTextStyles.caption),
                  ],
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        dateLine,
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.textTertiary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    ?badge,
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
