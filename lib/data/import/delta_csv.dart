import 'package:decimal/decimal.dart';

import '../../domain/models/models.dart';
import '../../domain/models/movements.dart';
import '../../domain/services/trade_preview.dart';

/// A movement read from the file, before it has a portfolio id.
sealed class Planned {
  const Planned();
  DateTime get at;
}

class PlannedTrade extends Planned {
  const PlannedTrade(this.asset, this.movement);
  final Asset asset;

  /// [AssetMovement.portfolioId] is empty until the import assigns it.
  final AssetMovement movement;
  @override
  DateTime get at => movement.occurredAt;
}

class PlannedCash extends Planned {
  const PlannedCash(this.movement);
  final CashMovement movement;
  @override
  DateTime get at => movement.occurredAt;
}

/// What a Delta export becomes, plus what the user should know first.
class DeltaPlan {
  const DeltaPlan({
    required this.movements,
    required this.skippedSync,
    required this.deltaCashUsd,
    required this.derivedCashUsd,
  });

  /// In file order.
  final List<Planned> movements;

  /// Rows Delta adds to mirror each trade in its cash; the app derives cash
  /// itself, so they are left out.
  final int skippedSync;

  /// Cash as Delta has it (every USD row summed) and as the app will derive
  /// it from the imported movements. They should match.
  final Decimal deltaCashUsd;
  final Decimal derivedCashUsd;

  bool get cashMatches =>
      (deltaCashUsd - derivedCashUsd).abs() < Decimal.parse('0.01');

  int count<T extends Planned>(bool Function(T) test) =>
      movements.whereType<T>().where(test).length;
}

class DeltaFormatException implements Exception {
  const DeltaFormatException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Reads a "Delta by eToro" CSV export (one portfolio, USD).
///
/// Delta records each trade twice: the trade itself, and a cash row tagged
/// `SYNC-BASE-HOLDINGS` that pays for it. Only the trade is imported. In a
/// trade, `Quote amount` is the total before the fee; in a dividend,
/// `Base amount` is the gross and `Fee amount` the tax withheld.
///
/// Everything goes to one portfolio, chosen when importing: stocks, ETFs,
/// crypto and the cash that paid for them.
abstract final class DeltaCsv {
  static const _columns = [
    'Date',
    'Way',
    'Base amount',
    'Base currency (name)',
    'Base type',
    'Quote amount',
    'Quote currency',
    'Fee amount',
    'Fee currency (name)',
    'Notes',
  ];

  /// CoinGecko ids of the coins Delta names by ticker.
  static const coinGeckoIds = {
    'BTC': 'bitcoin',
    'ETH': 'ethereum',
    'SHIB': 'shiba-inu',
    'SOL': 'solana',
    'USDT': 'tether',
    'USDC': 'usd-coin',
    'ADA': 'cardano',
    'XRP': 'ripple',
    'DOGE': 'dogecoin',
  };

  static DeltaPlan parse(String text) {
    final rows = parseCsv(text);
    if (rows.isEmpty) throw const DeltaFormatException('El archivo está vacío');
    final header = rows.first;
    final col = {for (var i = 0; i < header.length; i++) header[i].trim(): i};
    final missing = _columns.where((c) => !col.containsKey(c)).toList();
    if (missing.isNotEmpty) {
      throw DeltaFormatException(
        'No parece un CSV de Delta: faltan las columnas ${missing.join(', ')}',
      );
    }

    final unpaidLines = _unpaidTrades(rows, col);
    final paidInCrypto = _paidInCrypto(rows, col);

    final out = <Planned>[];
    var skipped = 0;
    var deltaCash = Decimal.zero;
    for (var n = 1; n < rows.length; n++) {
      final r = rows[n];
      if (r.every((c) => c.trim().isEmpty)) continue;
      String v(String name) {
        final i = col[name]!;
        return i < r.length ? r[i].trim() : '';
      }

      final line = n + 1;
      final way = v('Way');
      final type = v('Base type');
      final at = DateTime.tryParse(v('Date'))?.toLocal();
      if (at == null) {
        throw DeltaFormatException('Fila $line: fecha inválida "${v('Date')}"');
      }
      final base = _num(v('Base amount'), line, 'Base amount');
      final (symbol, name) = _symbolAndName(v('Base currency (name)'));
      final note = v('Notes');

      if (type == 'FIAT') {
        if (symbol != 'USD') {
          throw DeltaFormatException('Fila $line: moneda $symbol no soportada');
        }
        final signed = switch (way) {
          'DEPOSIT' => base,
          'WITHDRAW' => -base,
          _ => throw DeltaFormatException('Fila $line: "$way" en cash'),
        };
        deltaCash += signed;
        if (note.startsWith('SYNC-BASE-HOLDINGS')) {
          skipped++;
          continue;
        }
        if (base == Decimal.zero) continue;
        out.add(
          PlannedCash(
            CashMovement(
              id: 'import-$line',
              portfolioId: '',
              type: way == 'DEPOSIT'
                  ? CashMovementType.deposit
                  : CashMovementType.withdrawal,
              occurredAt: at,
              currency: 'USD',
              amount: base,
              note: note.isEmpty ? null : note,
            ),
          ),
        );
        continue;
      }

      final quoteCurrency = v('Quote currency');
      final isCrypto = type == 'CRYPTO';
      final asset = Asset(
        symbol: symbol,
        name: name,
        market: isCrypto ? Market.crypto : Market.us,
        kind: switch (type) {
          'CRYPTO' => AssetKind.crypto,
          'FUND' => AssetKind.etf,
          _ => AssetKind.stock,
        },
        currency: 'USD',
        providerRef: isCrypto ? coinGeckoIds[symbol] : null,
      );
      var fee = _numOrZero(v('Fee amount'), line);
      final unpaid = unpaidLines.contains(n);

      switch (way) {
        case 'BUY' || 'SELL':
          if (base <= Decimal.zero) {
            throw DeltaFormatException('Fila $line: cantidad inválida');
          }
          var total = _numOrZero(v('Quote amount'), line);
          if (quoteCurrency.isNotEmpty && quoteCurrency != 'USD') {
            // Paid with another coin (BTC bought with USDT): Delta sells
            // that coin in a SYNC row, valued in USD. Its USD value is the
            // cost, split between price and fee in the coin's proportions.
            final usd = paidInCrypto['$symbol|${v('Date')}'];
            if (way != 'BUY' || usd == null) {
              throw DeltaFormatException(
                'Fila $line: operación en $quoteCurrency no soportada',
              );
            }
            final inCoin = total + fee;
            total = inCoin == Decimal.zero
                ? Decimal.zero
                : (usd * total / inCoin).toDecimal(
                    scaleOnInfinitePrecision: 18,
                  );
            fee = usd - total;
          }
          // Delta gives the total; the app stores the unit price. A repeating
          // quotient (20 / 0.0003) is cut at 18 decimals, far below a cent.
          final unit = (total / base).toDecimal(scaleOnInfinitePrecision: 18);
          final m = way == 'BUY'
              ? AssetMovement.buy(
                  id: 'import-$line',
                  portfolioId: '',
                  occurredAt: at,
                  quantity: base,
                  unitPrice: unit,
                  fee: fee,
                  note: note.isEmpty ? null : note,
                )
              : AssetMovement.sell(
                  id: 'import-$line',
                  portfolioId: '',
                  occurredAt: at,
                  quantity: base,
                  unitPrice: unit,
                  fee: fee,
                  note: note.isEmpty ? null : note,
                );
          // Exact cash as Delta has it, not recomputed from the unit price.
          final cost = way == 'BUY' ? total + fee : -(total - fee);
          if (unpaid && cost != Decimal.zero) {
            out.add(_unpaid(line, at, cost));
          }
          out.add(PlannedTrade(asset, m));
        case 'DIVIDEND':
          if (unpaid && base - fee != Decimal.zero) {
            out.add(_unpaid(line, at, -(base - fee)));
          }
          out.add(
            PlannedTrade(
              asset,
              AssetMovement.dividend(
                id: 'import-$line',
                portfolioId: '',
                occurredAt: at,
                netAmount: base - fee,
                taxWithheld: fee,
                note: note.isEmpty ? null : note,
              ),
            ),
          );
        default:
          throw DeltaFormatException('Fila $line: tipo "$way" no soportado');
      }
    }

    var derived = Decimal.zero;
    for (final p in out) {
      derived += switch (p) {
        PlannedTrade(:final movement) => cashEffect(movement),
        PlannedCash(:final movement) => movement.externalFlow,
      };
    }
    return DeltaPlan(
      movements: out,
      skippedSync: skipped,
      deltaCashUsd: deltaCash,
      derivedCashUsd: derived,
    );
  }

  /// Rows (by index) of the trades Delta did not pay with cash: rewards and
  /// free shares, which have no SYNC row. A SYNC row matches a trade with
  /// the same time, type and ticker; the leftovers then match by time and
  /// ticker alone, because Delta sometimes tags a dividend's row as BUY.
  static Set<int> _unpaidTrades(List<List<String>> rows, Map<String, int> col) {
    String cell(List<String> r, String name) {
      final i = col[name]!;
      return i < r.length ? r[i].trim() : '';
    }

    final exact = <String, int>{};
    final syncPattern = RegExp(r'^SYNC-BASE-HOLDINGS_([A-Z]+)_(.+)/');
    final trades = <int>[];
    for (var n = 1; n < rows.length; n++) {
      final r = rows[n];
      final m = syncPattern.firstMatch(cell(r, 'Notes'));
      if (m != null) {
        final key = '${m[1]}|${m[2]}|${cell(r, 'Date')}';
        exact[key] = (exact[key] ?? 0) + 1;
      } else if (const {'BUY', 'SELL', 'DIVIDEND'}.contains(cell(r, 'Way'))) {
        trades.add(n);
      }
    }
    String symbol(List<String> r) =>
        cell(r, 'Base currency (name)').split(' ').first;

    final unmatched = <int>[];
    for (final n in trades) {
      final r = rows[n];
      final key = '${cell(r, 'Way')}|${symbol(r)}|${cell(r, 'Date')}';
      final left = exact[key] ?? 0;
      if (left > 0) {
        exact[key] = left - 1;
      } else {
        unmatched.add(n);
      }
    }
    final loose = <String, int>{};
    for (final e in exact.entries) {
      final k = e.key.substring(e.key.indexOf('|') + 1);
      loose[k] = (loose[k] ?? 0) + e.value;
    }
    final unpaid = <int>{};
    for (final n in unmatched) {
      final r = rows[n];
      final key = '${symbol(r)}|${cell(r, 'Date')}';
      final left = loose[key] ?? 0;
      if (left > 0) {
        loose[key] = left - 1;
      } else {
        unpaid.add(n);
      }
    }
    return unpaid;
  }

  /// USD value of the coin Delta sold to pay for a trade quoted in that
  /// coin, by "ticker|date" of the trade. The SYNC row is a SELL of the coin
  /// (e.g. USDT) whose note names the asset bought.
  static Map<String, Decimal> _paidInCrypto(
    List<List<String>> rows,
    Map<String, int> col,
  ) {
    String cell(List<String> r, String name) {
      final i = col[name]!;
      return i < r.length ? r[i].trim() : '';
    }

    final out = <String, Decimal>{};
    final pattern = RegExp(r'^SYNC-BASE-HOLDINGS_[A-Z]+_([^/]+)/');
    for (final r in rows.skip(1)) {
      final m = pattern.firstMatch(cell(r, 'Notes'));
      if (m == null || cell(r, 'Base type') == 'FIAT') continue;
      if (cell(r, 'Quote currency') != 'USD') continue;
      final usd = Decimal.tryParse(cell(r, 'Quote amount'));
      if (usd != null) {
        out['${m[1]!.replaceAll('*', '')}|${cell(r, 'Date')}'] = usd;
      }
    }
    return out;
  }

  /// Offsets a trade Delta did not pay with cash: a deposit of its cost (or
  /// a withdrawal of what it paid out).
  static Planned _unpaid(int line, DateTime at, Decimal cost) => PlannedCash(
    CashMovement(
      id: 'import-$line-unpaid',
      portfolioId: '',
      type: cost > Decimal.zero
          ? CashMovementType.deposit
          : CashMovementType.withdrawal,
      occurredAt: at,
      currency: 'USD',
      amount: cost.abs(),
      note: 'Sin cash en Delta (pagado por fuera o recompensa)',
    ),
  );

  /// "VOO (Vanguard S&P 500 ETF)" → ("VOO", "Vanguard S&P 500 ETF").
  /// Delta marks some tickers with a "*" (SOL*): it is not part of them.
  static (String, String) _symbolAndName(String s) {
    final i = s.indexOf(' (');
    if (i < 0 || !s.endsWith(')')) return (s, s);
    final symbol = s.substring(0, i).trim().replaceAll('*', '');
    return (symbol, s.substring(i + 2, s.length - 1).trim());
  }

  static Decimal _num(String s, int line, String column) {
    final d = Decimal.tryParse(s);
    if (d == null) {
      throw DeltaFormatException('Fila $line: "$column" no es un número');
    }
    return d;
  }

  static Decimal _numOrZero(String s, int line) =>
      s.isEmpty ? Decimal.zero : _num(s, line, 'monto');

  /// RFC 4180: quoted fields may contain commas, quotes ("") and newlines.
  static List<List<String>> parseCsv(String text) {
    final rows = <List<String>>[];
    var row = <String>[];
    final field = StringBuffer();
    var quoted = false;
    var i = 0;
    if (text.startsWith('﻿')) i = 1;
    for (; i < text.length; i++) {
      final ch = text[i];
      if (quoted) {
        if (ch == '"') {
          if (i + 1 < text.length && text[i + 1] == '"') {
            field.write('"');
            i++;
          } else {
            quoted = false;
          }
        } else {
          field.write(ch);
        }
      } else if (ch == '"') {
        quoted = true;
      } else if (ch == ',') {
        row.add(field.toString());
        field.clear();
      } else if (ch == '\n' || ch == '\r') {
        if (ch == '\r' && i + 1 < text.length && text[i + 1] == '\n') i++;
        row.add(field.toString());
        field.clear();
        rows.add(row);
        row = <String>[];
      } else {
        field.write(ch);
      }
    }
    if (field.isNotEmpty || row.isNotEmpty) {
      row.add(field.toString());
      rows.add(row);
    }
    return rows;
  }
}
