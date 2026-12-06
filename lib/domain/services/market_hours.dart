import '../models/models.dart';

/// Trading hours, to poll each market only while it trades (R-62).
/// Holidays are not modelled: on a holiday the providers return the last
/// close, which costs one request per cycle and changes nothing.
abstract final class MarketHours {
  /// Extra time after the close to fetch the final closing price once.
  static const settle = Duration(minutes: 20);

  static bool isOpen(Market market, DateTime now) {
    final s = _session(market, now);
    if (s == null) return true;
    return s.weekday && !now.isBefore(s.open) && now.isBefore(s.close);
  }

  /// Whether a price fetched at [lastFetched] should be fetched again:
  /// always while the market trades, and once after each close.
  static bool needsFetch(Market market, DateTime? lastFetched, DateTime now) {
    if (lastFetched == null || isOpen(market, now)) return true;
    final close = lastClose(market, now);
    return close != null &&
        lastFetched.isBefore(close.add(settle)) &&
        !now.isBefore(close.add(settle));
  }

  /// The most recent close at or before [now] (null for crypto).
  static DateTime? lastClose(Market market, DateTime now) {
    for (var back = 0; back < 7; back++) {
      final s = _session(market, now.subtract(Duration(days: back)));
      if (s == null) return null;
      if (s.weekday && !s.close.isAfter(now)) return s.close;
    }
    return null;
  }

  /// The regular session of the trading day that contains [at], in UTC.
  /// Null on weekends and for crypto.
  static ({DateTime open, DateTime close})? sessionOn(
    Market market,
    DateTime at,
  ) {
    final s = _session(market, at);
    if (s == null || !s.weekday) return null;
    return (open: s.open, close: s.close);
  }

  /// When the "previous close" of a quote taken at [quotedAt] was set: the
  /// close of the trading day before [quotedAt]'s day, or 24 h earlier for
  /// crypto (CoinGecko's change is over 24 h).
  static DateTime previousCloseTime(Market market, DateTime quotedAt) {
    final s = _session(market, quotedAt);
    if (s == null) return quotedAt.subtract(const Duration(days: 1));
    return lastClose(market, s.open.subtract(const Duration(minutes: 1))) ??
        quotedAt.subtract(const Duration(days: 1));
  }

  /// What the day's change ("1D") compares against: the close before the
  /// latest session that has opened by [now]. During or after Tuesday's
  /// session, Monday's close; on the weekend, Thursday's, so Friday's change
  /// still shows. Crypto: 24 h earlier.
  static DateTime dayReference(Market market, DateTime now) {
    final dayAgo = now.subtract(const Duration(days: 1));
    if (_session(market, now) == null) return dayAgo;
    final today = sessionOn(market, now);
    final DateTime open;
    if (today != null && !now.isBefore(today.open)) {
      open = today.open;
    } else {
      final close = lastClose(market, now);
      final session = close == null ? null : sessionOn(market, close);
      if (session == null) return dayAgo;
      open = session.open;
    }
    return lastClose(market, open.subtract(const Duration(minutes: 1))) ??
        dayAgo;
  }

  /// The session of the local day that contains [at], in UTC. Null for
  /// crypto (24/7).
  static ({DateTime open, DateTime close, bool weekday})? _session(
    Market market,
    DateTime at,
  ) {
    final utc = at.toUtc();
    switch (market) {
      case Market.crypto:
        return null;
      case Market.us:
        final offset = _isUsDst(utc) ? 4 : 5;
        final local = utc.subtract(Duration(hours: offset));
        final day = DateTime.utc(local.year, local.month, local.day);
        return (
          open: day.add(Duration(hours: 9 + offset, minutes: 30)),
          close: day.add(Duration(hours: 16 + offset)),
          weekday: local.weekday <= DateTime.friday,
        );
      case Market.bvl:
        // Lima is UTC−5 all year. The session runs 9:00–16:00, with a
        // margin for the pre-opening and the closing auction.
        final local = utc.subtract(const Duration(hours: 5));
        final day = DateTime.utc(local.year, local.month, local.day);
        return (
          open: day.add(const Duration(hours: 9 + 5)),
          close: day.add(const Duration(hours: 16 + 5)),
          weekday: local.weekday <= DateTime.friday,
        );
    }
  }

  /// US daylight saving time: from the second Sunday of March at 2:00 to the
  /// first Sunday of November at 2:00 (local time).
  static bool _isUsDst(DateTime utc) {
    final year = utc.year;
    DateTime nthSunday(int month, int n) {
      var d = DateTime.utc(year, month);
      while (d.weekday != DateTime.sunday) {
        d = d.add(const Duration(days: 1));
      }
      return d.add(Duration(days: 7 * (n - 1)));
    }

    // 2:00 EST = 7:00 UTC; 2:00 EDT = 6:00 UTC.
    final start = nthSunday(3, 2).add(const Duration(hours: 7));
    final end = nthSunday(11, 1).add(const Duration(hours: 6));
    return !utc.isBefore(start) && utc.isBefore(end);
  }
}
