import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/transaction_item.dart';
import '../providers/finance_provider.dart';
import '../providers/language_provider.dart';
import '../utils/app_strings.dart';
import '../utils/categories.dart';
import '../utils/currency_formatter.dart';
import '../utils/formatters.dart';

class ThousandsSeparatorInputFormatter extends TextInputFormatter {
  final String langCode;

  ThousandsSeparatorInputFormatter({this.langCode = 'id'});

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (langCode == 'en') {
      final cleaned = newValue.text.replaceAll(RegExp(r'[^0-9.]'), '');
      if (cleaned.isEmpty) return const TextEditingValue(text: '');
      final parts = cleaned.split('.');
      final intDigits = parts[0];
      final intVal = int.tryParse(intDigits.isEmpty ? '0' : intDigits) ?? 0;
      final formattedInt = CurrencyFormatter.formatCompact(intVal, 'en');
      if (parts.length > 1) {
        final dec = parts.sublist(1).join('').substring(
              0,
              parts.sublist(1).join('').length > 2
                  ? 2
                  : parts.sublist(1).join('').length,
            );
        final res = '$formattedInt.$dec';
        return TextEditingValue(
          text: res,
          selection: TextSelection.collapsed(offset: res.length),
        );
      }
      return TextEditingValue(
        text: formattedInt,
        selection: TextSelection.collapsed(offset: formattedInt.length),
      );
    }

    final digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) {
      return const TextEditingValue(text: '');
    }
    final number = double.parse(digits);
    final formatted = CurrencyFormatter.formatCompact(number, 'id');
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

class TransactionFormSheet extends StatefulWidget {
  final int cycleId;
  final TransactionItem? existingItem;
  final TransactionType? initialType;
  final Future<void> Function(TransactionItem item) onSubmit;
  final Future<void> Function()? onDelete;

  const TransactionFormSheet({
    super.key,
    required this.cycleId,
    this.existingItem,
    this.initialType,
    required this.onSubmit,
    this.onDelete,
  });

  @override
  State<TransactionFormSheet> createState() => _TransactionFormSheetState();
}

class _TransactionFormSheetState extends State<TransactionFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _amountController;
  late final TextEditingController _noteController;

  late TransactionType _type;
  late String _category;
  late DateTime _selectedDate;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingItem;
    _type = existing?.type ?? widget.initialType ?? TransactionType.expense;
    _category = existing?.category ?? AppCategories.forType(_type).first.name;
    _selectedDate = existing?.date ?? DateTime.now();

    final langCode = context.read<LanguageProvider>().languageCode;
    _titleController = TextEditingController(text: existing?.title ?? '');
    _amountController = TextEditingController(
      text: existing != null
          ? CurrencyFormatter.formatCompact(existing.amount, langCode)
          : '',
    );
    _noteController = TextEditingController(text: existing?.note ?? '');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;

    final langCode = context.read<LanguageProvider>().languageCode;
    final amount =
        CurrencyFormatter.parseInput(_amountController.text, langCode);

    if (_type == TransactionType.expense || _type == TransactionType.saving) {
      final currentRemaining = context.read<FinanceProvider>().remainingBalance;
      final existing = widget.existingItem;
      final existingWasOutflow = existing != null &&
          (existing.type == TransactionType.expense ||
              existing.type == TransactionType.saving);
      final effectiveRemaining =
          currentRemaining + (existingWasOutflow ? existing.amount : 0.0);

      if (amount > effectiveRemaining) {
        final s = AppStrings(langCode);
        final projectedMinus = effectiveRemaining - amount;
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(s.overbudgetTitle),
            content: Text(
              s.overbudgetBody(
                  CurrencyFormatter.format(projectedMinus, langCode)),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: Text(s.cancel),
              ),
              FilledButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                child: Text(s.recordAnyway),
              ),
            ],
          ),
        );
        if (confirmed != true) return;
      }
    }

    setState(() => _isSaving = true);

    final item = TransactionItem(
      id: widget.existingItem?.id,
      cycleId: widget.cycleId,
      title: _titleController.text.trim(),
      amount: amount,
      type: _type,
      category: _category,
      note: _noteController.text.trim(),
      date: _selectedDate,
    );

    await widget.onSubmit(item);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final langCode = context.watch<LanguageProvider>().languageCode;
    final s = AppStrings(langCode);
    final categories = AppCategories.forType(_type);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + bottomInset),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.outlineVariant,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                widget.existingItem == null
                    ? s.addTransaction
                    : s.editTransaction,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _TypeChoiceButton(
                      label: s.salaryIn,
                      icon: Icons.payments_rounded,
                      color: AppCategories.emerald,
                      selected: _type == TransactionType.salary,
                      onTap: () => setState(() {
                        _type = TransactionType.salary;
                        _category = AppCategories.forType(_type).first.name;
                      }),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _TypeChoiceButton(
                      label: s.otherIncome,
                      icon: Icons.attach_money_rounded,
                      color: AppCategories.teal,
                      selected: _type == TransactionType.otherIncome,
                      onTap: () => setState(() {
                        _type = TransactionType.otherIncome;
                        _category = AppCategories.forType(_type).first.name;
                      }),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _TypeChoiceButton(
                      label: s.expense,
                      icon: Icons.arrow_upward_rounded,
                      color: AppCategories.coral,
                      selected: _type == TransactionType.expense,
                      onTap: () => setState(() {
                        _type = TransactionType.expense;
                        _category = AppCategories.forType(_type).first.name;
                      }),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _TypeChoiceButton(
                      label: s.saving,
                      icon: Icons.savings_rounded,
                      color: AppCategories.amber,
                      selected: _type == TransactionType.saving,
                      onTap: () => setState(() {
                        _type = TransactionType.saving;
                        _category = AppCategories.forType(_type).first.name;
                      }),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _amountController,
                keyboardType: TextInputType.numberWithOptions(
                  decimal: langCode == 'en',
                ),
                inputFormatters: [
                  ThousandsSeparatorInputFormatter(langCode: langCode),
                ],
                decoration: InputDecoration(
                  labelText: CurrencyFormatter.inputLabel(langCode),
                  prefixText: CurrencyFormatter.prefixText(langCode),
                  border: const OutlineInputBorder(),
                ),
                validator: (val) {
                  final parsed =
                      CurrencyFormatter.parseInput(val ?? '', langCode);
                  if (parsed <= 0) {
                    return s.invalidAmount;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _titleController,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: s.transactionTitle,
                  hintText: s.getTransactionTitleHint(_type.value),
                  border: const OutlineInputBorder(),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return s.requiredField;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: categories.any((c) => c.name == _category)
                    ? _category
                    : categories.first.name,
                decoration: InputDecoration(
                  labelText: s.category,
                  border: const OutlineInputBorder(),
                ),
                items: categories.map((c) {
                  return DropdownMenuItem(
                    value: c.name,
                    child: Row(
                      children: [
                        Icon(c.icon, size: 18, color: c.color),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            s.translateCategory(c.name),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _category = val);
                },
              ),
              const SizedBox(height: 12),
              InkWell(
                onTap: _pickDate,
                borderRadius: BorderRadius.circular(12),
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: s.date,
                    border: const OutlineInputBorder(),
                    suffixIcon:
                        const Icon(Icons.calendar_today_rounded, size: 18),
                  ),
                  child: Text(AppFormatters.formatDate(_selectedDate)),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _noteController,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: s.noteOptional,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton(
                  onPressed: _isSaving ? null : _handleSave,
                  child: _isSaving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(
                          widget.existingItem == null
                              ? s.saveTransaction
                              : s.update,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                ),
              ),
              if (widget.existingItem != null && widget.onDelete != null) ...[
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: OutlinedButton.icon(
                    onPressed: _isSaving
                        ? null
                        : () async {
                            final confirmed = await showDialog<bool>(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                title: Text(s.deleteTransactionTitle),
                                content: Text(
                                  s.deleteTransactionBody(
                                    widget.existingItem!.title,
                                  ),
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.of(ctx).pop(false),
                                    child: Text(s.cancel),
                                  ),
                                  FilledButton(
                                    onPressed: () =>
                                        Navigator.of(ctx).pop(true),
                                    style: FilledButton.styleFrom(
                                      backgroundColor:
                                          AppCategories.expenseColor(context),
                                      foregroundColor: Colors.white,
                                    ),
                                    child: Text(s.delete),
                                  ),
                                ],
                              ),
                            );
                            if (confirmed != true || !context.mounted) return;
                            setState(() => _isSaving = true);
                            await widget.onDelete!();
                            if (context.mounted) Navigator.of(context).pop();
                          },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppCategories.expenseColor(context),
                      side: BorderSide(
                        color: AppCategories.expenseColor(context)
                            .withValues(alpha: 0.6),
                      ),
                    ),
                    icon: const Icon(Icons.delete_outline_rounded, size: 18),
                    label: Text(
                      s.deleteTransaction,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _TypeChoiceButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  const _TypeChoiceButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: selected
          ? color.withValues(alpha: 0.16)
          : theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? color : theme.colorScheme.outlineVariant,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 16,
                color: selected ? color : theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                    color: selected ? color : theme.colorScheme.onSurface,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
