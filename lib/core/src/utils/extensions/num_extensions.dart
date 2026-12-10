import 'package:intl/intl.dart';

extension NumExtensions on num {
  String formatted({String locale = 'en_US', int decimals = 2}) {
    return NumberFormat.decimalPatternDigits(
      locale: locale,
      decimalDigits: decimals,
    ).format(this);
  }

  String toCurrency({
    String symbol = r'$',
    String locale = 'en_US',
    int decimals = 2,
  }) {
    return NumberFormat.currency(
      locale: locale,
      symbol: symbol,
      decimalDigits: decimals,
    ).format(this);
  }
}
