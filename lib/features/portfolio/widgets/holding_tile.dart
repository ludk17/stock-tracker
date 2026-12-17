import 'package:flutter/material.dart';

import '../../../core/format/formatters.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/asset_avatar.dart';
import '../../../core/widgets/change_badge.dart';
import '../../../core/widgets/money_text.dart';
import '../../../domain/models/models.dart';

/// One row of a holdings list: ticker, quantity | price, market value, what
/// the position made over the selected range and the stock's move over it
/// (both against the average cost with "ALL").
class HoldingTile extends StatelessWidget {
  const HoldingTile({super.key, required this.holding, this.logo, this.onTap});

  final Holding holding;
  final AssetLogo? logo;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final h = holding;
    final price = formatPrice(
      h.price,
      h.asset.currency,
      crypto: h.asset.market == Market.crypto,
    );
    final color = changeColor(h.changeUsd);
    // The stock's move and the position's result can differ in sign.
    final pctColor = changeColor(h.changePct);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        child: Row(
          children: [
            AssetAvatar(asset: h.asset, logo: logo),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(h.asset.symbol, style: AppTextStyles.bodyStrong),
                  const SizedBox(height: 2),
                  Text(
                    '${formatQuantity(h.quantity)} | $price',
                    style: AppTextStyles.caption,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                MoneyText(h.marketValueUsd),
                const SizedBox(height: 4),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      formatSignedAmount(h.changeUsd),
                      style: AppTextStyles.caption.copyWith(
                        color: color,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: pctColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        formatPercent(h.changePct),
                        style: TextStyle(
                          color: pctColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
