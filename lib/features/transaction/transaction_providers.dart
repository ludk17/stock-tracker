import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/models.dart';
import '../../domain/models/movements.dart';
import '../asset_detail/asset_detail_providers.dart';
import '../movements/movements_providers.dart';
import '../portfolio/portfolio_providers.dart';

/// What the transaction form needs to preview a movement.
class TradeContext {
  const TradeContext({
    required this.movements,
    required this.cash,
    required this.price,
  });

  /// Existing movements of the asset in the selected portfolio.
  final List<AssetMovement> movements;
  final List<CashBalance> cash;
  final Decimal price;

  Decimal cashIn(String currency) => cash
      .where((c) => c.currency == currency)
      .fold(Decimal.zero, (sum, c) => sum + c.amount);
}

typedef TradeKey = ({String portfolioId, Asset asset});

final tradeContextProvider = FutureProvider.autoDispose
    .family<TradeContext, TradeKey>((ref, key) async {
      final repo = ref.watch(portfolioRepositoryProvider);
      return TradeContext(
        movements: await repo.movementsOf(key.portfolioId, key.asset),
        cash: await repo.cash(key.portfolioId),
        price: await repo.price(key.asset),
      );
    });

/// Cash of one portfolio, by currency.
final portfolioCashProvider = FutureProvider.autoDispose
    .family<List<CashBalance>, String>(
      (ref, portfolioId) =>
          ref.watch(portfolioRepositoryProvider).cash(portfolioId),
    );

/// Refreshes every view that depends on movements or cash.
void invalidatePortfolioData(WidgetRef ref) {
  ref.invalidate(overviewProvider);
  ref.invalidate(assetDetailProvider);
  ref.invalidate(tradeContextProvider);
  ref.invalidate(portfolioCashProvider);
  ref.invalidate(movementHistoryProvider);
}
