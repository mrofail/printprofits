import 'package:intl/intl.dart';

class CurrencyFormatter {
  static String format(double amount, String currencyCode) {
    final formatter = NumberFormat.currency(
      locale: _localeFor(currencyCode),
      symbol: _symbolFor(currencyCode),
      decimalDigits: 2,
    );
    return formatter.format(amount);
  }

  static String formatCompact(double amount, String currencyCode) {
    return '${_symbolFor(currencyCode)}${amount.toStringAsFixed(2)}';
  }

  static String formatNoSymbol(double amount) => amount.toStringAsFixed(2);

  static String _symbolFor(String code) {
    const map = {
      'CAD': 'CA\$',
      'USD': '\$',
      'EUR': '€',
      'GBP': '£',
      'AUD': 'A\$',
    };
    return map[code] ?? '\$';
  }

  static String _localeFor(String code) {
    const map = {
      'CAD': 'en_CA',
      'USD': 'en_US',
      'EUR': 'de_DE',
      'GBP': 'en_GB',
      'AUD': 'en_AU',
    };
    return map[code] ?? 'en_US';
  }

  static String symbol(String currencyCode) => _symbolFor(currencyCode);

  static String formatWeight(double grams) {
    if (grams >= 1000) {
      return '${(grams / 1000).toStringAsFixed(2)} kg';
    }
    return '${grams.toStringAsFixed(1)} g';
  }

  static String formatMinutes(int minutes) {
    final h = minutes ~/ 60;
    final m = minutes % 60;
    if (h == 0) return '${m}m';
    if (m == 0) return '${h}h';
    return '${h}h ${m}m';
  }
}
