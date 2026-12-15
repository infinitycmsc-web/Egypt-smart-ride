import 'package:flutter_test/flutter_test.dart';
import 'package:smart_ride/core/money.dart';

void main() {
  group('Money.formatEgp', () {
    test('formats whole pounds with currency', () {
      expect(Money.formatEgp(25), '25.00 ج.م');
    });

    test('keeps piastres', () {
      expect(Money.formatEgp(52.5), '52.50 ج.م');
    });

    test('adds thousands separators', () {
      expect(Money.formatEgp(1250), '1,250.00 ج.م');
    });

    test('handles negative amounts', () {
      expect(Money.formatEgp(-7.25), '-7.25 ج.م');
    });

    test('can drop the currency suffix', () {
      expect(Money.formatEgp(10, withCurrency: false), '10.00');
    });
  });
}
