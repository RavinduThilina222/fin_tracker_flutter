import 'package:intl/intl.dart';

class Formatters {
  static String money(double value, {String currency = 'LKR'}) {
    final formatter = NumberFormat.currency(
      name: currency,
      symbol: '$currency ',
      decimalDigits: 2,
    );
    return formatter.format(value);
  }

  static String shortDate(DateTime date) => DateFormat('dd MMM yyyy').format(date);
  static String isoDate(DateTime date) => DateFormat('yyyy-MM-dd').format(date);
}
