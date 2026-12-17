import 'package:flutter/material.dart';

import '../../../core/format/formatters.dart';
import '../../../core/format/labels.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/asset_avatar.dart';
import '../../../core/widgets/change_badge.dart';
import '../../../domain/models/models.dart';

/// One favorite: the asset, its price in its own currency and the day's
/// change.
class WatchTile extends StatelessWidget {
  const WatchTile({super.key, required this.item, this.logo, this.onTap});

  final WatchItem item;
  final AssetLogo? logo;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final asset = item.asset;
    final hasPrice = item.quotedAt != null;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        child: Row(
          children: [
            AssetAvatar(asset: asset, logo: logo),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(asset.symbol, style: AppTextStyles.bodyStrong),
                  const SizedBox(height: 2),
                  Text(
                    '${asset.name} · ${marketLabel(asset.market)}',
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
                Text(
                  hasPrice
                      ? formatPrice(
                          item.price,
                          asset.currency,
                          crypto: asset.market == Market.crypto,
                        )
                      : '—',
                  style: AppTextStyles.bodyStrong,
                ),
                const SizedBox(height: 4),
                ChangeBadge(
                  pct: item.dayChangePct,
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
