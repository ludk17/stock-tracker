import 'package:flutter_test/flutter_test.dart';
import 'package:stocks_tracker/domain/models/models.dart';
import 'package:stocks_tracker/domain/services/market_hours.dart';

void main() {
  // Times are given in UTC to avoid depending on the machine's time zone.
  DateTime utc(int y, int m, int d, int h, [int min = 0]) =>
      DateTime.utc(y, m, d, h, min);

  group('US', () {
    test('winter (EST): 9:30–16:00 ET is 14:30–21:00 UTC', () {
      // Friday 4 Dec 2026.
      expect(MarketHours.isOpen(Market.us, utc(2026, 12, 4, 14, 29)), isFalse);
      expect(MarketHours.isOpen(Market.us, utc(2026, 12, 4, 14, 30)), isTrue);
      expect(MarketHours.isOpen(Market.us, utc(2026, 12, 4, 20, 59)), isTrue);
      expect(MarketHours.isOpen(Market.us, utc(2026, 12, 4, 21)), isFalse);
    });

    test('summer (EDT): 9:30 ET is 13:30 UTC', () {
      // Wednesday 1 Jul 2026.
      expect(MarketHours.isOpen(Market.us, utc(2026, 7, 1, 13, 30)), isTrue);
      expect(MarketHours.isOpen(Market.us, utc(2026, 7, 1, 20)), isFalse);
    });

    test('closed on weekends', () {
      // Saturday 5 Dec 2026, mid-session time.
      expect(MarketHours.isOpen(Market.us, utc(2026, 12, 5, 16)), isFalse);
    });
  });

  test('BVL: 9:00–16:00 Lima is 14:00–21:00 UTC on weekdays', () {
    expect(MarketHours.isOpen(Market.bvl, utc(2026, 12, 4, 13, 59)), isFalse);
    expect(MarketHours.isOpen(Market.bvl, utc(2026, 12, 4, 14)), isTrue);
    expect(MarketHours.isOpen(Market.bvl, utc(2026, 12, 5, 15)), isFalse);
  });

  test('crypto never closes', () {
    expect(MarketHours.isOpen(Market.crypto, utc(2026, 12, 5, 3)), isTrue);
    expect(
      MarketHours.needsFetch(
        Market.crypto,
        utc(2026, 12, 5, 2, 59),
        utc(2026, 12, 5, 3),
      ),
      isTrue,
    );
  });

  group('needsFetch when closed', () {
    // Friday close: 21:00 UTC; settled at 21:20.
    final saturday = utc(2026, 12, 5, 12);

    test('fetches once after the close', () {
      expect(
        MarketHours.needsFetch(Market.us, utc(2026, 12, 4, 20, 59), saturday),
        isTrue,
      );
    });

    test('then stays quiet until the next session', () {
      expect(
        MarketHours.needsFetch(Market.us, utc(2026, 12, 4, 21, 25), saturday),
        isFalse,
      );
    });

    test('waits for the closing price to settle', () {
      expect(
        MarketHours.needsFetch(
          Market.us,
          utc(2026, 12, 4, 20, 59),
          utc(2026, 12, 4, 21, 10),
        ),
        isFalse,
      );
    });

    test('an asset never fetched is fetched right away', () {
      expect(MarketHours.needsFetch(Market.bvl, null, saturday), isTrue);
    });
  });

  group('previous close', () {
    test('a Friday close points back to Thursday\'s', () {
      expect(
        MarketHours.previousCloseTime(Market.us, DateTime.utc(2026, 12, 4, 21)),
        DateTime.utc(2026, 12, 3, 21),
      );
    });
    test('Monday during the session points back to Friday', () {
      expect(
        MarketHours.previousCloseTime(Market.us, DateTime.utc(2026, 12, 7, 16)),
        DateTime.utc(2026, 12, 4, 21),
      );
    });
    test('crypto: 24 h earlier', () {
      final t = DateTime.utc(2026, 12, 5, 12);
      expect(
        MarketHours.previousCloseTime(Market.crypto, t),
        t.subtract(const Duration(days: 1)),
      );
    });
  });

  group('dayReference', () {
    test('during Tuesday\'s session: Monday\'s close', () {
      expect(
        MarketHours.dayReference(Market.us, DateTime.utc(2026, 12, 8, 15)),
        DateTime.utc(2026, 12, 7, 21),
      );
    });
    test('after Tuesday\'s close: still Monday\'s close', () {
      expect(
        MarketHours.dayReference(Market.us, DateTime.utc(2026, 12, 8, 23)),
        DateTime.utc(2026, 12, 7, 21),
      );
    });
    test('Tuesday before the open: Friday\'s close (Monday\'s change)', () {
      expect(
        MarketHours.dayReference(Market.us, DateTime.utc(2026, 12, 8, 12)),
        DateTime.utc(2026, 12, 4, 21),
      );
    });
    test('on Sunday: Thursday\'s close (Friday\'s change)', () {
      expect(
        MarketHours.dayReference(Market.us, DateTime.utc(2026, 12, 6, 12)),
        DateTime.utc(2026, 12, 3, 21),
      );
    });
    test('crypto: 24 h earlier', () {
      final t = DateTime.utc(2026, 12, 6, 12);
      expect(
        MarketHours.dayReference(Market.crypto, t),
        t.subtract(const Duration(days: 1)),
      );
    });
  });
}
