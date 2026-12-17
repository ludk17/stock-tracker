import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';

import '../../domain/models/ledger.dart';
import '../../domain/models/movements.dart';
import '../format/formatters.dart';
import '../format/labels.dart';
import '../theme/app_theme.dart';
import 'change_badge.dart';

/// One buy, sell or dividend: in an asset's timeline, or in the movement
/// history when [symbol] is given.
class MovementTile extends StatelessWidget {
  const MovementTile({
    super.key,
    required this.line,
    required this.currency,
    this.portfolioName,
    this.crypto = false,
    this.symbol,
    this.onTap,
  });

  final MovementLine line;
  final String currency;

  /// Crypto prices keep up to 8 decimals.
  final bool crypto;

  /// Shown only in the consolidated view.
  final String? portfolioName;

  /// The asset's ticker, next to the type. Null inside the asset's own
  /// screen, where it is obvious.
  final String? symbol;

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final m = line.movement;
    String money(Decimal v) => formatMoney(v, currency);
    final trade =
        '${formatQuantity(m.quantity)} × ${formatPrice(m.unitPrice, currency, crypto: crypto)}';

    final (icon, color, type, detail, amount, Widget? badge) = switch (line) {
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

    return _MovementRow(
      icon: icon,
      color: color,
      title: symbol == null ? type : '$type · $symbol',
      amount: amount,
      detail: detail,
      detailTrailing: line is DividendLine ? 'neto' : null,
      dateLine: _dateLine(m.occurredAt, portfolioName),
      badge: badge,
      onTap: onTap,
    );
  }
}

/// One deposit, withdrawal or currency exchange in the movement history.
class CashMovementTile extends StatelessWidget {
  const CashMovementTile({
    super.key,
    required this.movement,
    this.portfolioName,
    this.onTap,
  });

  final CashMovement movement;
  final VoidCallback? onTap;

  /// Shown only in the consolidated view.
  final String? portfolioName;

  @override
  Widget build(BuildContext context) {
    final m = movement;
    final (icon, color, amount, detail) = switch (m.type) {
      CashMovementType.deposit => (
        Icons.add_rounded,
        AppColors.positive,
        formatMoney(m.amount, m.currency, signed: true),
        m.note,
      ),
      CashMovementType.withdrawal => (
        Icons.remove_rounded,
        AppColors.negative,
        formatMoney(-m.amount, m.currency),
        m.note,
      ),
      CashMovementType.exchange => (
        Icons.currency_exchange_rounded,
        AppColors.textSecondary,
        formatMoney(m.counterAmount!, m.counterCurrency!),
        [
          'Entregaste ${formatMoney(m.amount, m.currency)}',
          if (penPerUsd(m) case final rate?)
            'TC ${rate.round(scale: 4).toStringAsFixed(4)}',
        ].join(' · '),
      ),
    };

    return _MovementRow(
      icon: icon,
      color: color,
      title: cashMovementLabel(m.type),
      amount: amount,
      detail: detail,
      dateLine: _dateLine(m.occurredAt, portfolioName),
      onTap: onTap,
    );
  }
}

String _dateLine(DateTime at, String? portfolioName) => portfolioName == null
    ? formatDateTime(at)
    : '${formatDateTime(at)} · $portfolioName';

/// The layout shared by every movement row: a tinted icon, then the title
/// and amount, an optional detail line, and the date.
class _MovementRow extends StatelessWidget {
  const _MovementRow({
    required this.icon,
    required this.color,
    required this.title,
    required this.amount,
    required this.dateLine,
    this.detail,
    this.detailTrailing,
    this.badge,
    this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String amount;
  final String dateLine;
  final String? detail;
  final String? detailTrailing;
  final Widget? badge;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final detail = this.detail;
    final detailTrailing = this.detailTrailing;
    final row = Padding(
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
                    Expanded(
                      child: Text(
                        title,
                        style: AppTextStyles.bodyStrong,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Text(amount, style: AppTextStyles.bodyStrong),
                  ],
                ),
                if (detail != null && detail.isNotEmpty) ...[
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
                      if (detailTrailing != null)
                        Text(detailTrailing, style: AppTextStyles.caption),
                    ],
                  ),
                ],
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
    if (onTap == null) return row;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: row,
    );
  }
}
