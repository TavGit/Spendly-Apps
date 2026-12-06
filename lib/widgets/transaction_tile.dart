import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/transaction_item.dart';
import '../providers/language_provider.dart';
import '../utils/app_strings.dart';
import '../utils/categories.dart';
import '../utils/currency_formatter.dart';
import '../utils/formatters.dart';

class TransactionTile extends StatelessWidget {
  final TransactionItem item;
  final VoidCallback onTap;
  final VoidCallback onDismissed;

  const TransactionTile({
    super.key,
    required this.item,
    required this.onTap,
    required this.onDismissed,
  });

  Color _typeColor() {
    switch (item.type) {
      case TransactionType.salary:
        return AppCategories.emerald;
      case TransactionType.otherIncome:
        return AppCategories.teal;
      case TransactionType.expense:
        return AppCategories.coral;
      case TransactionType.saving:
        return AppCategories.amber;
    }
  }

  String _amountPrefix() {
    switch (item.type) {
      case TransactionType.salary:
      case TransactionType.otherIncome:
        return '+ ';
      case TransactionType.expense:
        return '- ';
      case TransactionType.saving:
        return '• ';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final langCode = context.watch<LanguageProvider>().languageCode;
    final s = AppStrings(langCode);
    final meta = AppCategories.find(item.category, item.type);
    final amountColor = _typeColor();

    return Dismissible(
      key: ValueKey('tx_${item.id ?? item.hashCode}'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDismissed(),
      background: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        alignment: Alignment.centerRight,
        decoration: BoxDecoration(
          color: AppCategories.expenseColor(context),
          borderRadius: BorderRadius.circular(18),
        ),
        child: const Icon(Icons.delete_outline_rounded, color: Colors.white),
      ),
      child: Card(
        margin: const EdgeInsets.only(bottom: 10),
        elevation: 0,
        color: theme.brightness == Brightness.dark
            ? AppCategories.darkSurface
            : AppCategories.lightSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(
            color: AppCategories.borderColor(context),
            width: 1,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: meta.color.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(meta.icon, color: meta.color, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${s.translateCategory(item.category)} • ${AppFormatters.formatDate(item.date)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 130),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Text(
                      '${_amountPrefix()}${CurrencyFormatter.format(item.amount, langCode)}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: amountColor,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
