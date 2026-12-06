import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/routine_template.dart';
import '../models/transaction_item.dart';
import '../providers/language_provider.dart';
import '../utils/app_strings.dart';
import '../utils/categories.dart';
import '../utils/currency_formatter.dart';
import 'transaction_form_sheet.dart';

class RoutineFormSheet extends StatefulWidget {
  final RoutineTemplate? existingTemplate;
  final Future<void> Function(RoutineTemplate template) onSubmit;

  const RoutineFormSheet({
    super.key,
    this.existingTemplate,
    required this.onSubmit,
  });

  @override
  State<RoutineFormSheet> createState() => _RoutineFormSheetState();
}

class _RoutineFormSheetState extends State<RoutineFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _amountController;

  late TransactionType _type;
  late String _category;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingTemplate;
    final langCode = context.read<LanguageProvider>().languageCode;

    _type = existing?.type ?? TransactionType.expense;
    _category = existing?.category ?? AppCategories.forType(_type).first.name;
    _titleController = TextEditingController(text: existing?.title ?? '');
    _amountController = TextEditingController(
      text: existing != null
          ? CurrencyFormatter.formatCompact(existing.amount, langCode)
          : '',
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  void _applyPreset({
    required String title,
    required TransactionType type,
    required String category,
  }) {
    setState(() {
      _titleController.text = title;
      _type = type;
      _category = category;
    });
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    final langCode = context.read<LanguageProvider>().languageCode;
    final amount = CurrencyFormatter.parseInput(_amountController.text, langCode);

    final tpl = RoutineTemplate(
      id: widget.existingTemplate?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      title: _titleController.text.trim(),
      amount: amount,
      type: _type,
      category: _category,
    );

    await widget.onSubmit(tpl);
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
      padding: EdgeInsets.fromLTRB(20, 16, 20, 20 + bottomInset),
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
                widget.existingTemplate == null
                    ? s.addRecurringTemplate
                    : s.editRecurringTemplate,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (widget.existingTemplate == null) ...[
                const SizedBox(height: 12),
                Text(
                  s.quickPresets,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ActionChip(
                      avatar: Icon(
                        Icons.savings_rounded,
                        size: 16,
                        color: AppCategories.savingColor(context),
                      ),
                      label: Text(s.presetMandatorySavings),
                      onPressed: () => _applyPreset(
                        title: s.presetMandatorySavings,
                        type: TransactionType.saving,
                        category: 'Dana Darurat',
                      ),
                    ),
                    ActionChip(
                      avatar: Icon(
                        Icons.favorite_rounded,
                        size: 16,
                        color: AppCategories.expenseColor(context),
                      ),
                      label: Text(s.presetFamilySupport),
                      onPressed: () => _applyPreset(
                        title: s.presetFamilySupport,
                        type: TransactionType.expense,
                        category: 'Tagihan & Kewajiban',
                      ),
                    ),
                    ActionChip(
                      avatar: Icon(
                        Icons.wifi_rounded,
                        size: 16,
                        color: AppCategories.expenseColor(context),
                      ),
                      label: Text(s.presetInternetBill),
                      onPressed: () => _applyPreset(
                        title: s.presetInternetBill,
                        type: TransactionType.expense,
                        category: 'Tagihan & Kewajiban',
                      ),
                    ),
                    ActionChip(
                      avatar: Icon(
                        Icons.bolt_rounded,
                        size: 16,
                        color: AppCategories.expenseColor(context),
                      ),
                      label: Text(s.presetUtilities),
                      onPressed: () => _applyPreset(
                        title: s.presetUtilities,
                        type: TransactionType.expense,
                        category: 'Tagihan & Kewajiban',
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 16),
              SegmentedButton<TransactionType>(
                expandedInsets: EdgeInsets.zero,
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: TransactionType.expense,
                    icon: const Icon(Icons.arrow_upward_rounded, size: 16),
                    label: Text(
                      s.expense,
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.visible,
                    ),
                  ),
                  ButtonSegment(
                    value: TransactionType.saving,
                    icon: const Icon(Icons.savings_rounded, size: 16),
                    label: Text(
                      s.saving,
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.visible,
                    ),
                  ),
                ],
                selected: {_type},
                onSelectionChanged: (selection) {
                  final next = selection.first;
                  setState(() {
                    _type = next;
                    _category = AppCategories.forType(next).first.name;
                  });
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _titleController,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: s.itemName,
                  hintText: s.getRecurringTitleHint(_type.value),
                  border: const OutlineInputBorder(),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? s.requiredField : null,
              ),
              const SizedBox(height: 12),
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
                validator: (v) {
                  final parsed = CurrencyFormatter.parseInput(v ?? '', langCode);
                  if (parsed <= 0) {
                    return s.invalidAmount;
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
                items: categories
                    .map(
                      (c) => DropdownMenuItem(
                        value: c.name,
                        child: Text(
                          s.translateCategory(c.name),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _category = val);
                },
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton(
                  onPressed: _isSaving ? null : _handleSave,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppCategories.incomeColor(context),
                    foregroundColor: Colors.white,
                  ),
                  child: _isSaving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            widget.existingTemplate == null
                                ? s.saveToRecurringList
                                : s.update,
                            maxLines: 1,
                            softWrap: false,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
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
