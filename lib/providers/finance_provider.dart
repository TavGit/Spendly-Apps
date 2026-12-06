import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../database/database_helper.dart';
import '../models/cycle.dart';
import '../models/routine_template.dart';
import '../models/transaction_item.dart';
import '../utils/app_strings.dart';
import '../utils/currency_formatter.dart';
import '../utils/formatters.dart';

class FinanceProvider extends ChangeNotifier {
  static const String _templatesKey = 'spendly_routine_templates';
  final DatabaseHelper _db = DatabaseHelper.instance;

  List<Cycle> _cycles = [];
  Cycle? _selectedCycle;
  List<TransactionItem> _transactions = [];
  List<RoutineTemplate> _templates = [];
  bool _isLoading = true;

  List<Cycle> get cycles => List.unmodifiable(_cycles);
  Cycle? get selectedCycle => _selectedCycle;
  List<TransactionItem> get transactions => List.unmodifiable(_transactions);
  List<RoutineTemplate> get templates => List.unmodifiable(_templates);
  bool get isLoading => _isLoading;

  double get totalSalary => _transactions
      .where((t) => t.type == TransactionType.salary)
      .fold(0.0, (sum, t) => sum + t.amount);

  double get totalOtherIncome => _transactions
      .where((t) => t.type == TransactionType.otherIncome)
      .fold(0.0, (sum, t) => sum + t.amount);

  double get totalIncome => totalSalary + totalOtherIncome;

  double get totalExpense => _transactions
      .where((t) => t.type == TransactionType.expense)
      .fold(0.0, (sum, t) => sum + t.amount);

  double get totalSaving => _transactions
      .where((t) => t.type == TransactionType.saving)
      .fold(0.0, (sum, t) => sum + t.amount);

  double get remainingBalance => totalIncome - totalExpense - totalSaving;

  double get remainingRatio {
    if (totalIncome <= 0) return 0.0;
    return (remainingBalance / totalIncome).clamp(0.0, 1.0);
  }

  /// Breakdown of expenses and savings by category for the Donut Chart.
  Map<String, ({double amount, TransactionType type})> get analyticsBreakdown {
    final Map<String, ({double amount, TransactionType type})> map = {};
    for (final t in _transactions) {
      if (t.type.isIncome) continue;
      final existing = map[t.category];
      if (existing != null) {
        map[t.category] = (
          amount: existing.amount + t.amount,
          type: t.type,
        );
      } else {
        map[t.category] = (amount: t.amount, type: t.type);
      }
    }
    return map;
  }

  Future<void> init() async {
    _isLoading = true;

    await _loadTemplates();
    _cycles = await _db.getAllCycles();
    if (_cycles.isEmpty) {
      final now = DateTime.now();
      final monthYear = AppFormatters.formatMonthYear(now);
      final initialCycle = await _db.insertCycle(
        Cycle(
          title: monthYear,
          monthYear: monthYear,
          createdAt: now.toIso8601String(),
        ),
      );
      _cycles = [initialCycle];
    }

    _selectedCycle = _cycles.first;
    await _loadTransactions();

    _isLoading = false;
    notifyListeners();
  }

  Future<void> selectCycle(Cycle cycle) async {
    if (_selectedCycle?.id == cycle.id) return;
    _selectedCycle = cycle;
    notifyListeners();
    await _loadTransactions();
    notifyListeners();
  }

  Future<void> addCycle(String title) async {
    final now = DateTime.now();
    final newCycle = await _db.insertCycle(
      Cycle(
        title: title.trim(),
        monthYear: title.trim(),
        createdAt: now.toIso8601String(),
      ),
    );
    _cycles = [newCycle, ..._cycles];
    _selectedCycle = newCycle;
    _transactions = [];
    notifyListeners();
  }

  Future<bool> deleteCurrentCycle() async {
    if (_cycles.length <= 1 || _selectedCycle?.id == null) {
      return false;
    }
    final targetId = _selectedCycle!.id!;
    await _db.deleteCycle(targetId);
    _cycles.removeWhere((c) => c.id == targetId);
    _selectedCycle = _cycles.first;
    await _loadTransactions();
    notifyListeners();
    return true;
  }

  Future<void> _loadTransactions() async {
    final cycleId = _selectedCycle?.id;
    if (cycleId == null) {
      _transactions = [];
      return;
    }
    _transactions = await _db.getTransactionsByCycle(cycleId);
  }

  Future<void> addTransaction(TransactionItem item) async {
    final inserted = await _db.insertTransaction(item);
    _transactions = [inserted, ..._transactions]
      ..sort((a, b) => b.date.compareTo(a.date));
    notifyListeners();
  }

  Future<void> updateTransaction(TransactionItem item) async {
    await _db.updateTransaction(item);
    final index = _transactions.indexWhere((t) => t.id == item.id);
    if (index != -1) {
      _transactions[index] = item;
      _transactions.sort((a, b) => b.date.compareTo(a.date));
      notifyListeners();
    }
  }

  Future<void> deleteTransaction(int id) async {
    await _db.deleteTransaction(id);
    _transactions.removeWhere((t) => t.id == id);
    notifyListeners();
  }

  Future<void> clearCurrentCycleTransactions() async {
    final cycleId = _selectedCycle?.id;
    if (cycleId == null) return;
    await _db.deleteTransactionsByCycle(cycleId);
    _transactions = [];
    notifyListeners();
  }

  Future<void> restoreTransaction(TransactionItem item) async {
    final restored = await _db.insertTransaction(item.copyWith(id: null));
    _transactions = [restored, ..._transactions]
      ..sort((a, b) => b.date.compareTo(a.date));
    notifyListeners();
  }

  // --- Pos Rutin (Routine Templates) ---

  Future<void> _loadTemplates() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_templatesKey);
    if (raw != null && raw.isNotEmpty) {
      _templates = RoutineTemplate.decodeList(raw);
    } else {
      _templates = [];
    }
  }

  Future<void> _saveTemplates() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_templatesKey, RoutineTemplate.encodeList(_templates));
  }

  Future<void> addTemplate(RoutineTemplate template) async {
    _templates = [..._templates, template];
    notifyListeners();
    await _saveTemplates();
  }

  Future<void> updateTemplate(RoutineTemplate updated) async {
    final index = _templates.indexWhere((t) => t.id == updated.id);
    if (index != -1) {
      _templates[index] = updated;
      notifyListeners();
      await _saveTemplates();
    }
  }

  Future<void> deleteTemplate(String id) async {
    _templates.removeWhere((t) => t.id == id);
    notifyListeners();
    await _saveTemplates();
  }

  Future<int> applySelectedTemplatesToCurrentCycle(
    List<RoutineTemplate> selected,
  ) async {
    final cycleId = _selectedCycle?.id;
    if (cycleId == null || selected.isEmpty) return 0;

    final now = DateTime.now();
    for (final tpl in selected) {
      final item = TransactionItem(
        cycleId: cycleId,
        title: tpl.title,
        amount: tpl.amount,
        type: tpl.type,
        category: tpl.category,
        note: 'Pos Rutin',
        date: now,
      );
      await _db.insertTransaction(item);
    }

    await _loadTransactions();
    notifyListeners();
    return selected.length;
  }

  Future<int> applyTemplatesToCurrentCycle() async {
    return applySelectedTemplatesToCurrentCycle(_templates);
  }

  String generateRecapText({String langCode = 'id'}) {
    final s = AppStrings(langCode);
    final cycleTitle = _selectedCycle?.title ?? s.activePaydayCycle;
    final buffer = StringBuffer()
      ..writeln('📊 Spendly - $cycleTitle')
      ..writeln('────────────────────────')
      ..writeln('💼 ${s.salaryIn}: ${CurrencyFormatter.format(totalSalary, langCode)}')
      ..writeln('💵 ${s.otherIncome}: ${CurrencyFormatter.format(totalOtherIncome, langCode)}')
      ..writeln('💰 ${s.income}: ${CurrencyFormatter.format(totalIncome, langCode)}')
      ..writeln('💸 ${s.expense}: ${CurrencyFormatter.format(totalExpense, langCode)}')
      ..writeln('🏦 ${s.savings}: ${CurrencyFormatter.format(totalSaving, langCode)}')
      ..writeln('────────────────────────')
      ..writeln('✨ ${s.remainingBalance}: ${CurrencyFormatter.format(remainingBalance, langCode)}');

    final breakdown = analyticsBreakdown;
    if (breakdown.isNotEmpty) {
      buffer.writeln('\n📌 ${s.category}:');
      breakdown.forEach((category, data) {
        buffer.writeln(
          '• ${s.translateCategory(category)}: ${CurrencyFormatter.format(data.amount, langCode)}',
        );
      });
    }
    return buffer.toString().trim();
  }
}
