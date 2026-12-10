import 'package:intl/intl.dart';

class DateFormatter {
  const DateFormatter({this.locale = 'en_US'});

  final String locale;

  String short(DateTime date) => DateFormat.yMd(locale).format(date);

  String long(DateTime date) => DateFormat.yMMMMd(locale).format(date);

  String withTime(DateTime date) =>
      DateFormat.yMd(locale).add_Hm().format(date);

  String timeOnly(DateTime date) => DateFormat.Hm(locale).format(date);
}

class NumberFormatter {
  const NumberFormatter({this.locale = 'en_US'});

  final String locale;

  String format(num value, {int decimals = 0}) {
    return NumberFormat.decimalPatternDigits(
      locale: locale,
      decimalDigits: decimals,
    ).format(value);
  }

  String currency(num value, {String symbol = r'$', int decimals = 2}) {
    return NumberFormat.currency(
      locale: locale,
      symbol: symbol,
      decimalDigits: decimals,
    ).format(value);
  }

  String percent(num value, {int decimals = 1}) {
    return '${format(value, decimals: decimals)}%';
  }
}
