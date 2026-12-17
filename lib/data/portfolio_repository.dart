import 'package:decimal/decimal.dart';

import '../domain/models/ledger.dart';
import '../domain/models/models.dart';
import '../domain/models/movements.dart';

class DuplicatePortfolioException implements Exception {
  const DuplicatePortfolioException(this.name);
  final String name;
}

/// The only data contract the UI knows. Backed by the local database; prices
/// come from the cache that the price service keeps up to date.
abstract interface class PortfolioRepository {
  Future<List<Portfolio>> portfolios();

  /// Creates an empty portfolio. Throws [DuplicatePortfolioException] if
  /// another one already has that name (case and spaces ignored).
  Future<Portfolio> createPortfolio(String name);

  /// Totals, cash, holdings (with change over [range]) and the value history
  /// for [range], all in USD.
  Future<PortfolioOverview> overview(PortfolioScope scope, ChartRange range);

  /// Price history, position and movements of one asset within [scope], in
  /// the asset's currency.
  Future<AssetDetail> assetDetail(
    PortfolioScope scope,
    Asset asset,
    ChartRange range,
  );

  /// Every movement in [scope] (trades and cash), newest first (R-24).
  Future<MovementHistory> history(PortfolioScope scope);

  /// Saves an asset picked in the search (R-32) with the price the search
  /// returned, so its detail and trades can open.
  Future<void> registerAsset(AssetQuote quote);

  /// Last known price of [asset].
  Future<Decimal> price(Asset asset);

  /// The favorites (R-34), in the order they were added.
  Future<List<WatchItem>> watchlist();

  Future<bool> isWatched(Asset asset);

  /// Adds an asset to the favorites, saving it first with the price the
  /// search returned. Adding one already there changes nothing.
  Future<void> watch(AssetQuote quote);

  Future<void> unwatch(Asset asset);

  /// Buys, sells and dividends of [asset] in one portfolio.
  Future<List<AssetMovement>> movementsOf(String portfolioId, Asset asset);

  /// Cash of one portfolio, by currency.
  Future<List<CashBalance>> cash(String portfolioId);

  /// Records a buy, sell or dividend. Throws [OversellException] if it would
  /// sell more than was held.
  Future<void> addMovement(Asset asset, AssetMovement movement);

  /// Records a deposit, withdrawal or currency exchange.
  Future<void> addCashMovement(CashMovement movement);

  /// Replaces a saved buy, sell or dividend of [asset] (same id) with
  /// [movement], which may move it to another portfolio. Throws
  /// [OversellException], and changes nothing, if any position would go
  /// below zero (R-43).
  Future<void> updateMovement(Asset asset, AssetMovement movement);

  /// Replaces a saved deposit, withdrawal or exchange (same id).
  Future<void> updateCashMovement(CashMovement movement);

  /// Deletes a saved movement of any kind. Throws [OversellException], and
  /// deletes nothing, if a later sell would be left without enough held.
  Future<void> deleteMovement(String id);

  /// Records many movements at once (an import), all or nothing. Throws
  /// [OversellException] if any position would go below zero.
  Future<void> importMovements({
    required List<({Asset asset, AssetMovement movement})> trades,
    required List<CashMovement> cash,
  });
}
