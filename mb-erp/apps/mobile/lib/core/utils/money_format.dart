import 'package:intl/intl.dart';

class MoneyFormat {
  static final NumberFormat _inr = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 0,
  );

  static String formatPaise(int paise) {
    final rupees = paise / 100.0;
    return _inr.format(rupees.round());
  }

  static int rupeesToPaise(double rupees) => (rupees * 100).round();
}
