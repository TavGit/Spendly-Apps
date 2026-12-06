import 'package:flutter_test/flutter_test.dart';
import 'package:spendly/models/transaction_item.dart';
import 'package:spendly/utils/app_strings.dart';
import 'package:spendly/utils/categories.dart';
import 'package:spendly/utils/currency_formatter.dart';

void main() {
  group('Spendly Core Smoke Tests', () {
    test('CurrencyFormatter memformat dan mem-parsing nominal IDR & USD', () {
      expect(CurrencyFormatter.parseInput('700.000', 'id'), 700000);
      expect(CurrencyFormatter.formatCompact(1500000, 'id'), '1.500.000');

      expect(CurrencyFormatter.parseInput('800,000', 'en'), 800000);
      expect(CurrencyFormatter.formatCompact(800000, 'en'), '800,000');
    });

    test('AppStrings dan AppCategories aktif untuk bahasa ID & EN', () {
      const sId = AppStrings('id');
      const sEn = AppStrings('en');

      expect(sId.addTransaction, isNotEmpty);
      expect(sEn.addTransaction, isNotEmpty);
      expect(sId.addTransaction, isNot(equals(sEn.addTransaction)));

      expect(AppCategories.forType(TransactionType.expense), isNotEmpty);
      expect(AppCategories.forType(TransactionType.salary), isNotEmpty);
    });

    test('Model TransactionItem menyimpan data transaksi dengan benar', () {
      final item = TransactionItem(
        id: 1,
        cycleId: 1,
        title: 'Beli Sepatu',
        amount: 700000,
        type: TransactionType.expense,
        category: 'Belanja',
        note: '',
        date: DateTime(2026, 12, 6),
      );

      expect(item.title, 'Beli Sepatu');
      expect(item.amount, 700000);
      expect(item.type, TransactionType.expense);
    });
  });
}
