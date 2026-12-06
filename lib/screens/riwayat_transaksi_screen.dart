import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/transaction_item.dart';
import '../providers/finance_provider.dart';
import '../providers/language_provider.dart';
import '../utils/app_snackbar.dart';
import '../utils/app_strings.dart';
import '../utils/categories.dart';
import '../utils/currency_formatter.dart';
import '../widgets/transaction_form_sheet.dart';
import '../widgets/transaction_tile.dart';

class RiwayatTransaksiScreen extends StatefulWidget {
  const RiwayatTransaksiScreen({super.key});

  @override
  State<RiwayatTransaksiScreen> createState() => _RiwayatTransaksiScreenState();
}

class _RiwayatTransaksiScreenState extends State<RiwayatTransaksiScreen> {
  TransactionType? _activeFilter;

  void _openEditForm(
    BuildContext context,
    FinanceProvider provider,
    TransactionItem item,
    AppStrings s,
  ) {
    final cycleId = provider.selectedCycle?.id;
    if (cycleId == null) return;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => TransactionFormSheet(
        cycleId: cycleId,
        existingItem: item,
        onSubmit: (updated) => provider.updateTransaction(updated),
        onDelete: () async {
          final id = item.id;
          if (id == null) return;
          await provider.deleteTransaction(id);
          if (!context.mounted) return;
          AppSnackBar.show(context, '${item.title} ${s.deleted}');
        },
      ),
    );
  }

  Future<void> _confirmClearAll(
    BuildContext context,
    FinanceProvider provider,
    String cycleTitle,
    AppStrings s,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.deleteAllTransactionsTitle(cycleTitle)),
        content: Text(s.deleteAllTransactionsBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(s.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: AppCategories.expenseColor(context),
              foregroundColor: Colors.white,
            ),
            child: Text(s.deleteAll),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await provider.clearCurrentCycleTransactions();
      if (!context.mounted) return;
      AppSnackBar.show(context, s.allTransactionsCleared);
    }
  }

  Color _accentForFilter(ThemeData theme, TransactionType? filter) {
    switch (filter) {
      case TransactionType.salary:
        return AppCategories.emerald;
      case TransactionType.otherIncome:
        return AppCategories.teal;
      case TransactionType.expense:
        return AppCategories.coral;
      case TransactionType.saving:
        return AppCategories.amber;
      case null:
        return theme.colorScheme.primary;
    }
  }

  String _formatFullDate(DateTime date) {
    const months = [
      'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
    ];
    final day = date.day.toString().padLeft(2, '0');
    return '$day ${months[date.month - 1]} ${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = context.watch<FinanceProvider>();
    final langCode = context.watch<LanguageProvider>().languageCode;
    final s = AppStrings(langCode);
    final cycleTitle = provider.selectedCycle?.title ?? 'Siklus Aktif';

    final filtered = _activeFilter == null
        ? provider.transactions
        : provider.transactions.where((t) => t.type == _activeFilter).toList();

    final totalFiltered = filtered.fold<double>(0.0, (sum, t) => sum + t.amount);
    final summaryColor = _activeFilter == null
        ? theme.colorScheme.onSurface
        : _accentForFilter(theme, _activeFilter);

    // Group transactions by date
    final Map<String, List<TransactionItem>> grouped = {};
    for (final tx in filtered) {
      final key = _formatFullDate(tx.date);
      grouped.putIfAbsent(key, () => []).add(tx);
    }

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              s.transactionHistory,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            Text(
              cycleTitle,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: s.deleteAll,
            onPressed: provider.transactions.isEmpty
                ? null
                : () => _confirmClearAll(context, provider, cycleTitle, s),
            icon: const Icon(Icons.delete_sweep_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Mini Summary Strip
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: theme.colorScheme.outlineVariant.withValues(alpha: 0.4),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${filtered.length} ${s.transactions}',
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Text(
                          CurrencyFormatter.format(totalFiltered, langCode),
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: summaryColor,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // 2-Row Proportional Filter Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _FilterPill(
                          label: s.all,
                          selected: _activeFilter == null,
                          accentColor: theme.colorScheme.primary,
                          onTap: () => setState(() => _activeFilter = null),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _FilterPill(
                          label: s.salaryIn,
                          selected: _activeFilter == TransactionType.salary,
                          accentColor: AppCategories.emerald,
                          onTap: () => setState(
                            () => _activeFilter = TransactionType.salary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _FilterPill(
                          label: s.otherIncome,
                          selected: _activeFilter == TransactionType.otherIncome,
                          accentColor: AppCategories.teal,
                          onTap: () => setState(
                            () => _activeFilter = TransactionType.otherIncome,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: _FilterPill(
                          label: s.expense,
                          selected: _activeFilter == TransactionType.expense,
                          accentColor: AppCategories.coral,
                          onTap: () => setState(
                            () => _activeFilter = TransactionType.expense,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _FilterPill(
                          label: s.saving,
                          selected: _activeFilter == TransactionType.saving,
                          accentColor: AppCategories.amber,
                          onTap: () => setState(
                            () => _activeFilter = TransactionType.saving,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Transaction List or Empty State
            Expanded(
              child: filtered.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(28),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 72,
                              height: 72,
                              decoration: BoxDecoration(
                                color: AppCategories.emerald.withValues(alpha: 0.12),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.receipt_long_rounded,
                                size: 34,
                                color: AppCategories.emerald,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              s.emptyHistoryTitle,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              s.emptyHistorySubtitle,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                      itemCount: grouped.length,
                      itemBuilder: (context, groupIndex) {
                        final dateLabel = grouped.keys.elementAt(groupIndex);
                        final items = grouped[dateLabel]!;

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(top: 8, bottom: 8),
                              child: Text(
                                dateLabel,
                                style: theme.textTheme.labelMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                            ...items.map((tx) {
                              return TransactionTile(
                                item: tx,
                                onTap: () =>
                                    _openEditForm(context, provider, tx, s),
                                onDismissed: () async {
                                  final id = tx.id;
                                  if (id == null) return;
                                  await provider.deleteTransaction(id);
                                  if (!context.mounted) return;
                                  AppSnackBar.show(
                                    context,
                                    '${tx.title} ${s.deleted}',
                                    actionLabel: s.undo,
                                    onAction: () =>
                                        provider.restoreTransaction(tx),
                                  );
                                },
                              );
                            }),
                          ],
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  final String label;
  final bool selected;
  final Color accentColor;
  final VoidCallback onTap;

  const _FilterPill({
    required this.label,
    required this.selected,
    required this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: selected
              ? accentColor.withValues(alpha: 0.15)
              : theme.colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected
                ? accentColor
                : theme.colorScheme.outlineVariant.withValues(alpha: 0.45),
            width: selected ? 1.4 : 1,
          ),
        ),
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              maxLines: 1,
              softWrap: false,
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                color: selected ? accentColor : theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
