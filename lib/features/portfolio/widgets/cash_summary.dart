import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';

import '../../../core/format/formatters.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/money_text.dart';
import '../../../domain/models/models.dart';

/// Available cash: the total in USD, plus a per-currency breakdown when there
/// is more than one currency.
class CashSummary extends StatelessWidget {
  const CashSummary({
    super.key,
    required this.totalUsd,
    required this.balances,
    this.onTap,
  });

  final Decimal totalUsd;
  final List<CashBalance> balances;

  /// Opens deposits, withdrawals and exchanges.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final showBreakdown =
        balances.length > 1 ||
        (balances.length == 1 && balances.first.currency != 'USD');
    final card = AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.account_balance_wallet_outlined,
                size: 18,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: AppSpacing.sm),
              const Expanded(
                child: Text(
                  'Cash disponible',
                  style: AppTextStyles.body,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              MoneyText(totalUsd),
              if (onTap != null)
                const Icon(Icons.chevron_right, color: AppColors.textTertiary),
            ],
          ),
          if (showBreakdown) ...[
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final b in balances)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceHigh,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                    ),
                    child: Text(
                      '${b.currency}  ${formatMoney(b.amount, b.currency)}',
                      style: AppTextStyles.caption,
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
    if (onTap == null) return card;
    return Semantics(
      button: true,
      label: 'Mover cash',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: card,
      ),
    );
  }
}
