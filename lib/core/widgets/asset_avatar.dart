import 'package:flutter/material.dart';

import '../../domain/models/models.dart';
import '../theme/app_theme.dart';

Color marketColor(Market market) => switch (market) {
  Market.us => AppColors.marketUs,
  Market.bvl => AppColors.marketBvl,
  Market.crypto => AppColors.marketCrypto,
};

/// Round avatar: the asset's logo on a white disc when there is one (many
/// logos are dark on a transparent background; light ones get a dark disc),
/// otherwise its initials tinted by market.
class AssetAvatar extends StatelessWidget {
  const AssetAvatar({
    super.key,
    required this.asset,
    this.logo,
    this.size = 40,
  });

  final Asset asset;
  final AssetLogo? logo;
  final double size;

  @override
  Widget build(BuildContext context) {
    final logo = this.logo;
    if (logo == null) return _initials();
    return Container(
      width: size,
      height: size,
      // A square inscribed in the circle needs (1 − 1/√2) / 2 ≈ 0.146 of
      // margin: the whole image shows, with no clipping.
      padding: EdgeInsets.all(size * 0.15),
      decoration: BoxDecoration(
        color: logo.onDark ? AppColors.surfaceHigh : Colors.white,
        shape: BoxShape.circle,
        border: logo.onDark ? Border.all(color: AppColors.border) : null,
      ),
      child: Image.memory(
        logo.bytes,
        fit: BoxFit.contain,
        gaplessPlayback: true,
        filterQuality: FilterQuality.medium,
        errorBuilder: (_, _, _) => _initials(),
      ),
    );
  }

  Widget _initials() {
    final color = marketColor(asset.market);
    final initials = asset.symbol.length <= 4
        ? asset.symbol
        : asset.symbol.substring(0, 3);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        shape: BoxShape.circle,
      ),
      child: Text(
        initials,
        maxLines: 1,
        style: TextStyle(
          color: color,
          fontSize: size * (initials.length > 3 ? 0.24 : 0.3),
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
        ),
      ),
    );
  }
}
