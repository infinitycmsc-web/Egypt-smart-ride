/// تنسيق المبالغ بالجنيه المصري. العملة الوحيدة في التطبيق هي الجنيه المصري.
class Money {
  const Money._();

  static const String currencySuffix = 'ج.م';

  /// ٢٥٠ جنيها و ٥٠ قرشا تصبح "250.50 ج.م".
  static String formatEgp(num amount, {bool withCurrency = true}) {
    final totalCents = (amount.abs() * 100).round();
    final whole = totalCents ~/ 100;
    final cents = totalCents % 100;
    final text =
        '${_withThousands(whole.toString())}.${cents.toString().padLeft(2, '0')}';
    final sign = amount.isNegative ? '-' : '';
    return withCurrency ? '$sign$text $currencySuffix' : '$sign$text';
  }

  static String _withThousands(String digits) {
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }
}
