import 'package:flutter/material.dart';

import '../../../core/format/formatters.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/asset_avatar.dart';
import '../../../core/widgets/change_badge.dart';
import '../../../core/widgets/money_text.dart';
import '../../../domain/models/models.dart';

/// One row of a holdings list. Meant to be reused in Search and Asset detail.
class HoldingTile extends StatelessWidget {
  const HoldingTile({super.key, required this.holding, this.logo, this.onTap});

  final Holding holding;
  final AssetLogo? logo;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final h = holding;
    final unit = h.asset.kind == AssetKind.crypto ? ' ${h.asset.symbol}' : '';
    final subtitle =
        '${formatQuantity(h.quantity)}$unit × ${formatPrice(h.price, h.asset.currency, crypto: h.asset.market == Market.crypto)}';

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
                  Row(
                    children: [
                      Text(h.asset.symbol, style: AppTextStyles.bodyStrong),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          h.asset.name,
                          style: AppTextStyles.caption,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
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
                ChangeBadge(
                  pct: h.changePct,
                  style: ChangeStyle.pill,
                  fontSize: 12,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
