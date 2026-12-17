import 'package:decimal/decimal.dart';

import 'models.dart';

enum MovementType { buy, sell, dividend }

/// A buy, sell or dividend of one asset in one portfolio.
///
/// Buys and sells use [quantity], [unitPrice] and [fee]. Dividends use
/// [netAmount] and [taxWithheld]; gross is computed as net + tax.
class AssetMovement {
  const AssetMovement._({
    required this.id,
    required this.portfolioId,
    required this.type,
    required this.occurredAt,
    required this.quantity,
    required this.unitPrice,
    required this.fee,
    required this.netAmount,
    required this.taxWithheld,
    this.note,
  });

  factory AssetMovement.buy({
    required String id,
    required String portfolioId,
    required DateTime occurredAt,
    required Decimal quantity,
    required Decimal unitPrice,
    Decimal? fee,
    String? note,
  }) => AssetMovement._(
    id: id,
    portfolioId: portfolioId,
    type: MovementType.buy,
    occurredAt: occurredAt,
    quantity: quantity,
    unitPrice: unitPrice,
    fee: fee ?? Decimal.zero,
    netAmount: Decimal.zero,
    taxWithheld: Decimal.zero,
    note: note,
  );

  factory AssetMovement.sell({
    required String id,
    required String portfolioId,
    required DateTime occurredAt,
    required Decimal quantity,
    required Decimal unitPrice,
    Decimal? fee,
    String? note,
  }) => AssetMovement._(
    id: id,
    portfolioId: portfolioId,
    type: MovementType.sell,
    occurredAt: occurredAt,
    quantity: quantity,
    unitPrice: unitPrice,
    fee: fee ?? Decimal.zero,
    netAmount: Decimal.zero,
    taxWithheld: Decimal.zero,
    note: note,
  );

  factory AssetMovement.dividend({
    required String id,
    required String portfolioId,
    required DateTime occurredAt,
    required Decimal netAmount,
    required Decimal taxWithheld,
    String? note,
  }) => AssetMovement._(
    id: id,
    portfolioId: portfolioId,
    type: MovementType.dividend,
    occurredAt: occurredAt,
    quantity: Decimal.zero,
    unitPrice: Decimal.zero,
    fee: Decimal.zero,
    netAmount: netAmount,
    taxWithheld: taxWithheld,
    note: note,
  );

  final String id;
  final String portfolioId;
  final MovementType type;
  final DateTime occurredAt;
  final Decimal quantity;
  final Decimal unitPrice;
  final Decimal fee;
  final Decimal netAmount;
  final Decimal taxWithheld;
  final String? note;

  Decimal get grossDividend => netAmount + taxWithheld;
}

/// A movement plus the figures computed for it by the position engine.
sealed class MovementLine {
  const MovementLine(this.movement);
  final AssetMovement movement;
}

class BuyLine extends MovementLine {
  const BuyLine(
    super.movement, {
    required this.total,
    required this.pnl,
    required this.pnlPct,
  });

  /// quantity × price + fee.
  final Decimal total;

  /// Informative only: this buy's value today minus what it cost. Never used
  /// in totals, which always use average cost.
  final Decimal pnl;
  final Decimal pnlPct;
}

class SellLine extends MovementLine {
  const SellLine(
    super.movement, {
    required this.proceeds,
    required this.avgCostAtSale,
    required this.realized,
    required this.realizedPct,
  });

  /// quantity × price − fee.
  final Decimal proceeds;
  final Decimal avgCostAtSale;
  final Decimal realized;
  final Decimal realizedPct;
}

class DividendLine extends MovementLine {
  const DividendLine(super.movement);
}

/// A position valued at the current price, in the asset's currency.
class PositionSummary {
  const PositionSummary({
    required this.quantity,
    required this.costBasis,
    required this.avgCost,
    required this.marketValue,
    required this.unrealized,
    required this.unrealizedPct,
    required this.realized,
    required this.dividendsNet,
    required this.totalInvested,
    required this.totalFees,
    required this.dividendTax,
  });

  final Decimal quantity;
  final Decimal costBasis;
  final Decimal avgCost;
  final Decimal marketValue;
  final Decimal unrealized;
  final Decimal unrealizedPct;
  final Decimal realized;
  final Decimal dividendsNet;

  /// Sum of every buy's total (quantity × price + fee), sold or not.
  final Decimal totalInvested;

  /// Commissions paid on every buy and sell.
  final Decimal totalFees;

  /// Tax withheld on dividends.
  final Decimal dividendTax;

  /// Total return: unrealized + realized + net dividends (the tax withheld
  /// never reached the portfolio).
  Decimal get totalGain => unrealized + realized + dividendsNet;

  /// [totalGain] over [totalInvested].
  Decimal get totalGainPct => totalInvested == Decimal.zero
      ? Decimal.zero
      : (totalGain / totalInvested).toDecimal(scaleOnInfinitePrecision: 10);
}

/// Everything the Asset detail screen needs, in the asset's own currency.
class AssetDetail {
  const AssetDetail({
    required this.price,
    required this.priceHistory,
    required this.position,
    required this.portfolioNames,
  });

  final Decimal price;
  final List<PricePoint> priceHistory;
  final PositionResult position;

  /// portfolioId → name, used to label movements in the consolidated view.
  final Map<String, String> portfolioNames;
}

class PositionResult {
  const PositionResult({required this.summary, required this.lines});
  final PositionSummary summary;

  /// Newest first.
  final List<MovementLine> lines;
}

enum CashMovementType { deposit, withdrawal, exchange }

/// A cash movement with no asset: a deposit, a withdrawal, or a currency
/// exchange inside one portfolio.
///
/// Deposits and withdrawals move [amount] of [currency]. An exchange takes
/// [amount] of [currency] out and puts [counterAmount] of [counterCurrency]
/// in, at whatever rate the user got.
class CashMovement {
  const CashMovement({
    required this.id,
    required this.portfolioId,
    required this.type,
    required this.occurredAt,
    required this.currency,
    required this.amount,
    this.counterCurrency,
    this.counterAmount,
    this.note,
  }) : assert(
         type != CashMovementType.exchange ||
             (counterCurrency != null && counterAmount != null),
         'an exchange needs the currency and amount received',
       );

  final String id;
  final String portfolioId;
  final CashMovementType type;
  final DateTime occurredAt;
  final String currency;
  final Decimal amount;
  final String? counterCurrency;
  final Decimal? counterAmount;
  final String? note;

  /// How it changes the portfolio's cash, by currency.
  List<CashBalance> get effects => switch (type) {
    CashMovementType.deposit => [
      CashBalance(currency: currency, amount: amount),
    ],
    CashMovementType.withdrawal => [
      CashBalance(currency: currency, amount: -amount),
    ],
    CashMovementType.exchange => [
      CashBalance(currency: currency, amount: -amount),
      CashBalance(currency: counterCurrency!, amount: counterAmount!),
    ],
  };

  /// Money that entered (+) or left (−) the portfolio from outside, in
  /// [currency]. An exchange moves money inside the portfolio: zero.
  Decimal get externalFlow => switch (type) {
    CashMovementType.deposit => amount,
    CashMovementType.withdrawal => -amount,
    CashMovementType.exchange => Decimal.zero,
  };
}
