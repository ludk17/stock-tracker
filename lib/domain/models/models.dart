import 'dart:typed_data';

import 'package:decimal/decimal.dart';

enum Market { us, bvl, crypto }

enum AssetKind { stock, etf, crypto }

class Portfolio {
  const Portfolio({required this.id, required this.name});
  final String id;
  final String name;
}

/// An asset is identified by symbol + market: the same ticker can trade on
/// both the US market and the BVL.
class Asset {
  const Asset({
    required this.symbol,
    required this.name,
    required this.market,
    required this.kind,
    required this.currency,
    this.providerRef,
  });

  final String symbol;
  final String name;
  final Market market;
  final AssetKind kind;
  final String currency;

  /// The asset's id at its price provider when it differs from the symbol,
  /// e.g. CoinGecko's `bitcoin`.
  final String? providerRef;

  String get id => '${market.name}:$symbol';

  @override
  bool operator ==(Object other) => other is Asset && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

/// Which portfolios a view covers. "Todos" is [AllPortfolios]: a consolidated
/// view, not a stored portfolio.
sealed class PortfolioScope {
  const PortfolioScope();
}

class AllPortfolios extends PortfolioScope {
  const AllPortfolios();
  @override
  bool operator ==(Object other) => other is AllPortfolios;
  @override
  int get hashCode => 0;
}

class SinglePortfolio extends PortfolioScope {
  const SinglePortfolio(this.portfolioId);
  final String portfolioId;
  @override
  bool operator ==(Object other) =>
      other is SinglePortfolio && other.portfolioId == portfolioId;
  @override
  int get hashCode => portfolioId.hashCode;
}

enum ChartRange {
  h1('1H', 'Última hora'),
  d1('1D', 'Hoy'),
  w1('1W', 'Última semana'),
  m1('1M', 'Último mes'),
  ytd('YTD', 'En el año'),
  y1('1Y', 'Último año'),
  all('ALL', 'Desde el inicio');

  const ChartRange(this.label, this.description);
  final String label;
  final String description;
}

/// An asset with its current price, in the asset's currency.
class AssetQuote {
  const AssetQuote(this.asset, this.price);
  final Asset asset;
  final Decimal price;
}

class PricePoint {
  const PricePoint(this.time, this.value);
  final DateTime time;
  final Decimal value;
}

class CashBalance {
  const CashBalance({required this.currency, required this.amount});
  final String currency;
  final Decimal amount;
}

/// A position as shown in a list, already valued in USD.
class Holding {
  Holding({
    required this.asset,
    required this.quantity,
    required this.price,
    required this.marketValueUsd,
    required this.changePct,
    Decimal? changeUsd,
  }) : changeUsd = changeUsd ?? Decimal.zero;

  final Asset asset;
  final Decimal quantity;

  /// Current price, in the asset's own currency.
  final Decimal price;
  final Decimal marketValueUsd;

  /// The price's change over the selected range, as a fraction (0.012 =
  /// +1.2%); with "ALL", the gain against the average cost.
  final Decimal changePct;

  /// What the position gained or lost over the range, buys counted from
  /// their own price; with "ALL", against the average cost. It can differ
  /// in sign from [changePct]: bought at the year's low, a stock down 20%
  /// YTD is still a gain.
  final Decimal changeUsd;
}

/// A favorite (R-34): an asset followed without being held, with its last
/// price and the day's change.
class WatchItem {
  const WatchItem({
    required this.asset,
    required this.price,
    required this.dayChangePct,
    this.quotedAt,
  });

  final Asset asset;

  /// Last known price, in the asset's own currency.
  final Decimal price;

  /// Change against the previous close, as a fraction (0.012 = +1.2%).
  final Decimal dayChangePct;

  /// When the price was set at the market; null if it has none yet.
  final DateTime? quotedAt;
}

/// Everything the Portfolio screen needs for one scope and one range.
class PortfolioOverview {
  const PortfolioOverview({
    required this.totalValueUsd,
    required this.cashUsd,
    required this.cashByCurrency,
    required this.holdings,
    required this.history,
    this.netFlowsUsd = const [],
    this.pricesUpdatedAt,
  });

  /// Holdings plus cash.
  final Decimal totalValueUsd;
  final Decimal cashUsd;
  final List<CashBalance> cashByCurrency;

  /// Sorted by market value, largest first.
  final List<Holding> holdings;

  /// Total value over the selected range, in USD. The last point equals
  /// [totalValueUsd].
  final List<PricePoint> history;

  /// Deposits minus withdrawals up to each point of [history], in USD. The
  /// change over a range subtracts them: depositing is not a gain. Empty
  /// when there were no flows to subtract.
  final List<Decimal> netFlowsUsd;

  /// When the oldest price among the holdings was fetched; null without
  /// holdings.
  final DateTime? pricesUpdatedAt;
}

/// A price as a provider reported it, in the asset's currency.
class Quote {
  const Quote({
    required this.price,
    required this.quotedAt,
    this.previousClose,
  });

  final Decimal price;

  /// When the price was set at the market (not when the app asked).
  final DateTime quotedAt;
  final Decimal? previousClose;
}

enum FxSource { bcrp, manual }

/// Soles per dollar on [date]. [fetchedAt] is when it was last downloaded
/// or typed; the BCRP publishes with a lag, so it is usually later than
/// [date].
class FxRate {
  const FxRate({
    required this.usdPen,
    required this.date,
    required this.source,
    this.fetchedAt,
  });
  final Decimal usdPen;
  final DateTime date;
  final FxSource source;
  final DateTime? fetchedAt;
}

/// A downloaded logo. [onDark] marks a light logo on a transparent
/// background (white Invesco on QQQ), which needs a dark disc to show.
class AssetLogo {
  const AssetLogo(this.bytes, {this.onDark = false});
  final Uint8List bytes;
  final bool onDark;
}
