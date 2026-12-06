import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/routine_template.dart';
import '../models/transaction_item.dart';
import '../providers/finance_provider.dart';
import '../providers/language_provider.dart';
import '../utils/app_snackbar.dart';
import '../utils/app_strings.dart';
import '../utils/categories.dart';
import '../utils/currency_formatter.dart';
import '../widgets/routine_form_sheet.dart';

class PosRutinScreen extends StatefulWidget {
  const PosRutinScreen({super.key});

  @override
  State<PosRutinScreen> createState() => _PosRutinScreenState();
}

class _PosRutinScreenState extends State<PosRutinScreen> {
  final Set<String> _deselectedIds = {};

  void _openFormSheet(
    BuildContext context,
    FinanceProvider provider, {
    RoutineTemplate? existing,
  }) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => RoutineFormSheet(
        existingTemplate: existing,
        onSubmit: (tpl) async {
          if (existing == null) {
            await provider.addTemplate(tpl);
          } else {
            await provider.updateTemplate(tpl);
          }
        },
      ),
    );
  }

  Future<void> _confirmApplySelected(
    BuildContext context,
    FinanceProvider provider,
    List<RoutineTemplate> selectedTemplates,
    double selectedTotal,
    AppStrings s,
    String langCode,
  ) async {
    if (selectedTemplates.isEmpty) return;

    final cycleTitle = provider.selectedCycle?.title ?? '';
    final remaining = provider.remainingBalance;
    final isOverbudget = selectedTotal > remaining;
    final projectedMinus = remaining - selectedTotal;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.applyRecurringTitle),
        content: Text(
          isOverbudget
              ? s.applySelectedOverbudgetBody(
                  selectedTemplates.length,
                  cycleTitle,
                  CurrencyFormatter.format(projectedMinus, langCode),
                )
              : s.applyRecurringBody(selectedTemplates.length, cycleTitle),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(s.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(s.apply),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final count =
          await provider.applySelectedTemplatesToCurrentCycle(selectedTemplates);
      if (!context.mounted) return;
      AppSnackBar.show(context, s.appliedSuccess(count));
    }
  }

  bool _isAlreadyApplied(
    RoutineTemplate tpl,
    List<TransactionItem> transactions,
  ) {
    return transactions.any(
      (tx) =>
          tx.title.trim().toLowerCase() == tpl.title.trim().toLowerCase() &&
          (tx.amount - tpl.amount).abs() < 0.01,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final provider = context.watch<FinanceProvider>();
    final langCode = context.watch<LanguageProvider>().languageCode;
    final s = AppStrings(langCode);

    final templates = provider.templates;
    final selectedTemplates = templates
        .where((tpl) => !_deselectedIds.contains(tpl.id))
        .toList();

    final totalMandatory = templates.fold<double>(
      0.0,
      (sum, t) => sum + t.amount,
    );
    final mandatoryExpense = templates
        .where((t) => t.type == TransactionType.expense)
        .fold<double>(0.0, (sum, t) => sum + t.amount);
    final savingsTarget = templates
        .where((t) => t.type == TransactionType.saving)
        .fold<double>(0.0, (sum, t) => sum + t.amount);

    final selectedTotal = selectedTemplates.fold<double>(
      0.0,
      (sum, t) => sum + t.amount,
    );

    final totalSalary = provider.totalSalary;
    final salaryPct = totalSalary > 0
        ? ((totalMandatory / totalSalary) * 100).round()
        : 0;

    final cardColor =
        isDark ? AppCategories.darkSurface : AppCategories.lightSurface;
    final cardBorder = AppCategories.borderColor(context);
    final accentIncome = AppCategories.incomeColor(context);
    final accentExpense = AppCategories.expenseColor(context);
    final accentSaving = AppCategories.savingColor(context);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              s.navRecurring,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                height: 1.1,
              ),
            ),
            Text(
              s.blueprintSubtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: FilledButton.tonalIcon(
              onPressed: () => _openFormSheet(context, provider),
              style: FilledButton.styleFrom(
                backgroundColor: accentIncome.withValues(alpha: 0.14),
                foregroundColor: accentIncome,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                visualDensity: VisualDensity.compact,
              ),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: Text(
                s.addShort,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Payday Blueprint Summary Card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: cardBorder, width: 1),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  s.totalMandatoryPerCycle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.labelLarge?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: accentIncome.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  totalSalary > 0
                                      ? s.percentOfSalary(salaryPct)
                                      : s.noSalaryYet,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: accentIncome,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              CurrencyFormatter.format(totalMandatory, langCode),
                              style: theme.textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.5,
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: accentExpense.withValues(alpha: 0.08),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        s.mandatoryExpense,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: theme.textTheme.labelSmall?.copyWith(
                                          color: theme.colorScheme.onSurfaceVariant,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      FittedBox(
                                        fit: BoxFit.scaleDown,
                                        alignment: Alignment.centerLeft,
                                        child: Text(
                                          CurrencyFormatter.format(
                                            mandatoryExpense,
                                            langCode,
                                          ),
                                          style: theme.textTheme.titleSmall?.copyWith(
                                            color: accentExpense,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: accentSaving.withValues(alpha: 0.08),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        s.savingsTarget,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: theme.textTheme.labelSmall?.copyWith(
                                          color: theme.colorScheme.onSurfaceVariant,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      FittedBox(
                                        fit: BoxFit.scaleDown,
                                        alignment: Alignment.centerLeft,
                                        child: Text(
                                          CurrencyFormatter.format(
                                            savingsTarget,
                                            langCode,
                                          ),
                                          style: theme.textTheme.titleSmall?.copyWith(
                                            color: accentSaving,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    // List Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            '${s.recurringListTitle} (${templates.length})',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (templates.isNotEmpty)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              TextButton(
                                onPressed: () =>
                                    setState(() => _deselectedIds.clear()),
                                style: TextButton.styleFrom(
                                  visualDensity: VisualDensity.compact,
                                ),
                                child: Text(s.selectAll),
                              ),
                              TextButton(
                                onPressed: () => setState(() {
                                  _deselectedIds.addAll(
                                    templates.map((t) => t.id),
                                  );
                                }),
                                style: TextButton.styleFrom(
                                  visualDensity: VisualDensity.compact,
                                ),
                                child: Text(s.resetSelection),
                              ),
                            ],
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    // Empty State or Checklist
                    if (templates.isEmpty)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 36,
                        ),
                        decoration: BoxDecoration(
                          color: cardColor,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: cardBorder, width: 1),
                        ),
                        child: Column(
                          children: [
                            Container(
                              width: 68,
                              height: 68,
                              decoration: BoxDecoration(
                                color: accentIncome.withValues(alpha: 0.12),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.repeat_rounded,
                                size: 32,
                                color: accentIncome,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              s.emptyRecurringTitle,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              s.emptyRecurringSubtitle,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 16),
                            FilledButton.icon(
                              onPressed: () =>
                                  _openFormSheet(context, provider),
                              style: FilledButton.styleFrom(
                                backgroundColor: accentIncome,
                                foregroundColor: Colors.white,
                              ),
                              icon: const Icon(Icons.add_rounded, size: 18),
                              label: Text(
                                s.createFirstRecurring,
                                style: const TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      ...templates.map((tpl) {
                        final isSelected = !_deselectedIds.contains(tpl.id);
                        final applied = _isAlreadyApplied(
                          tpl,
                          provider.transactions,
                        );
                        final itemColor = tpl.type == TransactionType.saving
                            ? accentSaving
                            : accentExpense;

                        return Card(
                          margin: const EdgeInsets.only(bottom: 10),
                          elevation: 0,
                          color: cardColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                            side: BorderSide(color: cardBorder, width: 1),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 8,
                            ),
                            child: Row(
                              children: [
                                Checkbox(
                                  value: isSelected,
                                  activeColor: accentIncome,
                                  onChanged: (checked) {
                                    setState(() {
                                      if (checked == true) {
                                        _deselectedIds.remove(tpl.id);
                                      } else {
                                        _deselectedIds.add(tpl.id);
                                      }
                                    });
                                  },
                                ),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        tpl.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: theme.textTheme.bodyMedium?.copyWith(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Row(
                                        children: [
                                          Flexible(
                                            child: Text(
                                              s.translateCategory(tpl.category),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: theme.textTheme.labelSmall?.copyWith(
                                                color: theme.colorScheme.onSurfaceVariant,
                                              ),
                                            ),
                                          ),
                                          if (applied) ...[
                                            const SizedBox(width: 6),
                                            Container(
                                              padding: const EdgeInsets.symmetric(
                                                horizontal: 7,
                                                vertical: 2,
                                              ),
                                              decoration: BoxDecoration(
                                                color: accentIncome.withValues(alpha: 0.14),
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                              child: Text(
                                                s.appliedBadge,
                                                style: theme.textTheme.labelSmall?.copyWith(
                                                  fontSize: 10,
                                                  color: accentIncome,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 6),
                                ConstrainedBox(
                                  constraints: const BoxConstraints(maxWidth: 96),
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: Alignment.centerRight,
                                    child: Text(
                                      CurrencyFormatter.format(tpl.amount, langCode),
                                      style: theme.textTheme.bodyMedium?.copyWith(
                                        fontWeight: FontWeight.w800,
                                        color: itemColor,
                                      ),
                                    ),
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.edit_outlined, size: 18),
                                  visualDensity: VisualDensity.compact,
                                  onPressed: () => _openFormSheet(
                                    context,
                                    provider,
                                    existing: tpl,
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline_rounded, size: 18),
                                  visualDensity: VisualDensity.compact,
                                  onPressed: () {
                                    _deselectedIds.remove(tpl.id);
                                    provider.deleteTemplate(tpl.id);
                                  },
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                  ],
                ),
              ),
            ),

            // Sticky Apply Button
            if (templates.isNotEmpty)
              Container(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
                decoration: BoxDecoration(
                  color: cardColor,
                  border: Border(top: BorderSide(color: cardBorder, width: 1)),
                ),
                child: SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: FilledButton.icon(
                    onPressed: selectedTemplates.isEmpty
                        ? null
                        : () => _confirmApplySelected(
                              context,
                              provider,
                              selectedTemplates,
                              selectedTotal,
                              s,
                              langCode,
                            ),
                    style: FilledButton.styleFrom(
                      backgroundColor: accentIncome,
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.playlist_add_check_rounded),
                    label: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        s.applySelectedLabel(
                          selectedTemplates.length,
                          CurrencyFormatter.format(selectedTotal, langCode),
                        ),
                        maxLines: 1,
                        softWrap: false,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
