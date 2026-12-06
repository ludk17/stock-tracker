import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:stocks_tracker/core/widgets/value_header.dart';
import 'package:stocks_tracker/domain/models/models.dart';
import 'package:stocks_tracker/domain/models/movements.dart';
import 'package:stocks_tracker/domain/services/history.dart';

Decimal d(String s) => Decimal.parse(s);

const btc = Asset(
  symbol: 'BTC',
  name: 'Bitcoin',
  market: Market.crypto,
  kind: AssetKind.crypto,
  currency: 'USD',
);

void main() {
  final now = DateTime(2026, 12, 4, 12);

  test('valueAt takes the last point at or before the time', () {
    final s = [
      PricePoint(DateTime(2026, 12, 1), d('1')),
      PricePoint(DateTime(2026, 12, 2), d('2')),
      PricePoint(DateTime(2026, 12, 3), d('3')),
    ];
    expect(valueAt(s, DateTime(2026, 11, 30)), isNull);
    expect(valueAt(s, DateTime(2026, 12, 2)), d('2'));
    expect(valueAt(s, DateTime(2026, 12, 2, 23)), d('2'));
    expect(valueAt(s, DateTime(2027)), d('3'));
  });

  test('timeGrid ends exactly at now and respects the point limit', () {
    final grid = timeGrid(
      now.subtract(const Duration(days: 1)),
      now,
      maxPoints: 97,
    );
    expect(grid.length, 97);
    expect(grid.last, now);
    expect(grid.first, now.subtract(const Duration(days: 1)));
  });

  test('a range never starts before the first event', () {
    final first = now.subtract(const Duration(days: 3));
    expect(rangeStart(ChartRange.m1, now, firstEvent: first), first);
    expect(rangeStart(ChartRange.all, now, firstEvent: first), first);
    expect(
      rangeStart(ChartRange.d1, now, firstEvent: first),
      now.subtract(const Duration(days: 1)),
    );
  });

  test('a trade at 0 (a gift) is not used as a price', () {
    final t1 = DateTime(2026, 12, 2);
    final track = AssetTrack(
      asset: btc,
      movements: [
        AssetMovement.buy(
          id: '1',
          portfolioId: 'p',
          occurredAt: t1,
          quantity: d('0.0001'),
          unitPrice: Decimal.zero,
        ),
      ],
      prices: [PricePoint(DateTime(2026, 12, 1), d('50000'))],
      current: d('60000'),
    );
    expect(track.priceAt(t1.add(const Duration(hours: 1)), now), d('50000'));
  });

  test('portfolio history: quantity held then × price then + cash then', () {
    final t0 = DateTime(2026, 12, 1);
    final t1 = DateTime(2026, 12, 2);
    final t2 = DateTime(2026, 12, 3);
    final track = AssetTrack(
      asset: btc,
      movements: [
        AssetMovement.buy(
          id: '1',
          portfolioId: 'p',
          occurredAt: t1,
          quantity: d('0.5'),
          unitPrice: d('40000'),
        ),
      ],
      prices: [PricePoint(t2, d('50000'))],
      current: d('60000'),
    );
    final h = portfolioHistory(
      grid: [t0, t1, t2, now],
      now: now,
      tracks: [track],
      cashMovements: [
        CashMovement(
          id: 'c',
          portfolioId: 'p',
          type: CashMovementType.deposit,
          occurredAt: t0,
          currency: 'USD',
          amount: d('25000'),
        ),
      ],
      usdPen: null,
    );
    expect(h.values.map((p) => p.value), [
      d('25000'), // only cash
      d('25000'), // 5000 cash + 0.5 × 40000 (buy price)
      d('30000'), // 5000 + 0.5 × 50000
      d('35000'), // 5000 + 0.5 × 60000 (current)
    ]);
    expect(h.netFlows, everyElement(d('25000')));
  });

  group('header change subtracts deposits', () {
    final series = [
      PricePoint(DateTime(2026, 12, 1), d('1000')),
      PricePoint(DateTime(2026, 12, 2), d('1600')),
    ];

    test('deposit 500 and gain 100: +100, not +600', () {
      final h = ValueHeaderData.fromSeries(
        series: series,
        current: d('1600'),
        range: ChartRange.w1,
        netFlows: [d('1000'), d('1500')],
      );
      expect(h.changeAmount, d('100'));
      // Over what was there plus what was added.
      expect(
        h.changePct,
        (d('100') / d('1500')).toDecimal(scaleOnInfinitePrecision: 10),
      );
    });

    test('without flows it is the plain difference', () {
      final h = ValueHeaderData.fromSeries(
        series: series,
        current: d('1600'),
        range: ChartRange.w1,
      );
      expect(h.changeAmount, d('600'));
    });

    test(
      'scrubbing a point of a series that was rebuilt still works',
      () async {
        await initializeDateFormatting('es');
        // An equal point, but not the same object (a refresh rebuilt it).
        final touched = PricePoint(DateTime(2026, 12, 2), d('1600'));
        final h = ValueHeaderData.fromSeries(
          series: series,
          current: d('1600'),
          range: ChartRange.w1,
          scrub: touched,
        );
        expect(h.changeAmount, d('600'));
      },
    );
  });
}
