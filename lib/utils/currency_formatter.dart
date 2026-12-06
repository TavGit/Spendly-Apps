import 'package:intl/intl.dart';

class CurrencyFormatter {
  static String format(num amount, String langCode) {
    final isEn = langCode == 'en';
    final isNegative = amount < 0;
    final absVal = amount.abs();

    if (isEn) {
      final hasDecimals = absVal % 1 != 0;
      final formatter = NumberFormat.currency(
        locale: 'en_US',
        symbol: '\$',
        decimalDigits: hasDecimals ? 2 : 0,
      );
      final formatted = formatter.format(absVal);
      return isNegative ? '-$formatted' : formatted;
    } else {
      final formatter = NumberFormat.currency(
        locale: 'id_ID',
        symbol: 'Rp ',
        decimalDigits: 0,
      );
      final formatted = formatter.format(absVal.round());
      return isNegative ? '-$formatted' : formatted;
    }
  }

  static String formatCompact(num amount, String langCode) {
    final isEn = langCode == 'en';
    if (isEn) {
      final hasDecimals = amount % 1 != 0;
      return NumberFormat.decimalPatternDigits(
        locale: 'en_US',
        decimalDigits: hasDecimals ? 2 : 0,
      ).format(amount);
    }
    return NumberFormat.decimalPattern('id_ID').format(amount.round());
  }

  static String symbol(String langCode) {
    return langCode == 'en' ? '\$' : 'Rp';
  }

  static String prefixText(String langCode) {
    return langCode == 'en' ? '\$ ' : 'Rp ';
  }

  static String inputLabel(String langCode) {
    return langCode == 'en' ? 'Amount (\$)' : 'Nominal (Rp)';
  }

  /// Safely parses formatted currency input from either ID (dot thousands)
  /// or EN (comma thousands, optional dot decimal) into a double.
  static double parseInput(String raw, String langCode) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return 0.0;

    if (langCode == 'en') {
      final cleaned = trimmed.replaceAll(',', '').replaceAll(RegExp(r'[^0-9.]'), '');
      return double.tryParse(cleaned) ?? 0.0;
    } else {
      final cleaned = trimmed.replaceAll(RegExp(r'[^0-9]'), '');
      return double.tryParse(cleaned) ?? 0.0;
    }
  }
}
