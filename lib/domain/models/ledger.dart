import 'package:decimal/decimal.dart';

import '../services/position_engine.dart';
import 'models.dart';
import 'movements.dart';

/// What kind of event a ledger entry is.
enum EntryKind { buy, sell, dividend, deposit, withdrawal, exchange }

/// One row of the movement history (R-24): a trade of an asset or a cash
/// movement, in any portfolio.
sealed class LedgerEntry {
  const LedgerEntry();

  String get id;
  String get portfolioId;
  DateTime get occurredAt;
  EntryKind get kind;

  /// Currencies the entry moves: one, or two for an exchange.
  List<String> get currencies;
}

class TradeEntry extends LedgerEntry {
  const TradeEntry(this.asset, this.line);

  final Asset asset;

  /// The movement with its figures (total, realized P&L…) computed by the
  /// position engine.
  final MovementLine line;

  @override
  String get id => line.movement.id;
  @override
  String get portfolioId => line.movement.portfolioId;
  @override
  DateTime get occurredAt => line.movement.occurredAt;
  @override
  EntryKind get kind => switch (line.movement.type) {
    MovementType.buy => EntryKind.buy,
    MovementType.sell => EntryKind.sell,
    MovementType.dividend => EntryKind.dividend,
  };
  @override
  List<String> get currencies => [asset.currency];
}

class CashEntry extends LedgerEntry {
  const CashEntry(this.movement);

  final CashMovement movement;

  @override
  String get id => movement.id;
  @override
  String get portfolioId => movement.portfolioId;
  @override
  DateTime get occurredAt => movement.occurredAt;
  @override
  EntryKind get kind => switch (movement.type) {
    CashMovementType.deposit => EntryKind.deposit,
    CashMovementType.withdrawal => EntryKind.withdrawal,
    CashMovementType.exchange => EntryKind.exchange,
  };
  @override
  List<String> get currencies => [movement.currency, ?movement.counterCurrency];
}

/// Newest first; movements at the same time, the last recorded first.
int newestEntryFirst(LedgerEntry a, LedgerEntry b) {
  final byDate = b.occurredAt.compareTo(a.occurredAt);
  return byDate != 0 ? byDate : compareMovementIds(b.id, a.id);
}

/// Every movement of a scope, newest first.
class MovementHistory {
  const MovementHistory({required this.entries, required this.portfolioNames});

  final List<LedgerEntry> entries;

  /// portfolioId → name, to label entries in the consolidated view.
  final Map<String, String> portfolioNames;

  /// Assets that appear in the history, sorted by symbol.
  List<Asset> get assets {
    final seen = <Asset>{
      for (final e in entries)
        if (e is TradeEntry) e.asset,
    };
    return seen.toList()..sort((a, b) => a.symbol.compareTo(b.symbol));
  }

  /// Currencies that appear in the history, sorted.
  List<String> get currencies =>
      {for (final e in entries) ...e.currencies}.toList()..sort();
}

/// The type groups offered as filter chips.
enum KindFilter {
  all,
  buys,
  sells,
  dividends,
  cash;

  bool matches(EntryKind kind) => switch (this) {
    KindFilter.all => true,
    KindFilter.buys => kind == EntryKind.buy,
    KindFilter.sells => kind == EntryKind.sell,
    KindFilter.dividends => kind == EntryKind.dividend,
    KindFilter.cash =>
      kind == EntryKind.deposit ||
          kind == EntryKind.withdrawal ||
          kind == EntryKind.exchange,
  };
}

/// Filters of the movement history (R-24). Each field left empty lets
/// everything through.
class MovementFilter {
  const MovementFilter({
    this.kind = KindFilter.all,
    this.currency,
    this.asset,
    this.from,
    this.to,
  });

  final KindFilter kind;
  final String? currency;
  final Asset? asset;

  /// First and last day, both included. Only the date part counts.
  final DateTime? from;
  final DateTime? to;

  bool get isEmpty =>
      kind == KindFilter.all &&
      currency == null &&
      asset == null &&
      from == null &&
      to == null;

  bool matches(LedgerEntry e) {
    if (!kind.matches(e.kind)) return false;
    if (currency != null && !e.currencies.contains(currency)) return false;
    if (asset != null && (e is! TradeEntry || e.asset != asset)) return false;
    final day = DateTime(
      e.occurredAt.year,
      e.occurredAt.month,
      e.occurredAt.day,
    );
    if (from case final f? when day.isBefore(_dayOf(f))) return false;
    if (to case final t? when day.isAfter(_dayOf(t))) return false;
    return true;
  }

  List<LedgerEntry> apply(List<LedgerEntry> entries) =>
      entries.where(matches).toList();

  MovementFilter copyWith({
    KindFilter? kind,
    String? Function()? currency,
    Asset? Function()? asset,
    ({DateTime from, DateTime to})? Function()? dates,
  }) {
    final range = dates == null ? null : dates();
    return MovementFilter(
      kind: kind ?? this.kind,
      currency: currency == null ? this.currency : currency(),
      asset: asset == null ? this.asset : asset(),
      from: dates == null ? from : range?.from,
      to: dates == null ? to : range?.to,
    );
  }

  static DateTime _dayOf(DateTime t) => DateTime(t.year, t.month, t.day);
}

/// Exchange rate of a currency exchange, as soles per dollar, or null when
/// it is not a USD/PEN exchange.
Decimal? penPerUsd(CashMovement m) {
  if (m.type != CashMovementType.exchange) return null;
  final pair = {m.currency, m.counterCurrency};
  if (!pair.containsAll(['USD', 'PEN'])) return null;
  final usd = m.currency == 'USD' ? m.amount : m.counterAmount!;
  final pen = m.currency == 'PEN' ? m.amount : m.counterAmount!;
  if (usd == Decimal.zero) return null;
  return (pen / usd).toDecimal(scaleOnInfinitePrecision: 6);
}
