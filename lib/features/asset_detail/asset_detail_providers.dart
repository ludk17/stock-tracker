import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/models.dart';
import '../../domain/models/movements.dart';
import '../portfolio/portfolio_providers.dart';

typedef AssetDetailKey = ({
  PortfolioScope scope,
  Asset asset,
  ChartRange range,
});

final assetDetailProvider = FutureProvider.autoDispose
    .family<AssetDetail, AssetDetailKey>(
      (ref, key) => ref
          .watch(portfolioRepositoryProvider)
          .assetDetail(key.scope, key.asset, key.range),
    );
