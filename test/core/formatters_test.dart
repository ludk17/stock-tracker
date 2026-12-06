import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stocks_tracker/core/format/formatters.dart';

Decimal d(String s) => Decimal.parse(s);

void main() {
  group('formatPrice', () {
    test('stocks keep 2 decimals', () {
      expect(formatPrice(d('612.345'), 'USD'), r'$612.35');
    });
    test('crypto keeps up to 8 decimals, at least 2', () {
      expect(formatPrice(d('0.00000812'), 'USD', crypto: true), r'$0.00000812');
      expect(formatPrice(d('0.456700'), 'USD', crypto: true), r'$0.4567');
      expect(formatPrice(d('89000'), 'USD', crypto: true), r'$89,000.00');
      expect(
        formatPrice(d('0.000000014'), 'USD', crypto: true),
        r'$0.00000001',
      );
    });
  });
}
