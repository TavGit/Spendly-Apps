import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/language_provider.dart';
import '../utils/app_strings.dart';
import '../utils/categories.dart';
import '../utils/currency_formatter.dart';

class HeroSummaryCard extends StatelessWidget {
  final String cycleTitle;
  final double remainingBalance;
  final double totalIncome;
  final double totalSalary;
  final double totalOtherIncome;
  final double totalExpense;
  final double totalSaving;
  final double remainingRatio;
  final int transactionCount;
  final VoidCallback onHistoryTap;

  const HeroSummaryCard({
    super.key,
    required this.cycleTitle,
    required this.remainingBalance,
    required this.totalIncome,
    required this.totalSalary,
    required this.totalOtherIncome,
    required this.totalExpense,
    required this.totalSaving,
    required this.remainingRatio,
    required this.transactionCount,
    required this.onHistoryTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final langCode = context.watch<LanguageProvider>().languageCode;
    final s = AppStrings(langCode);
    final isNegative = remainingBalance < 0;
    final statusColor = isNegative
        ? AppCategories.expenseColor(context)
        : (remainingRatio < 0.2 && totalIncome > 0
            ? AppCategories.savingColor(context)
            : AppCategories.incomeColor(context));

    final percentageText = totalIncome > 0
        ? '${(remainingRatio * 100).toStringAsFixed(0)}% ${s.left}'
        : s.noIncomeYet;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppCategories.darkSurface : AppCategories.lightSurface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppCategories.borderColor(context),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '${s.remainingBalance} • $cycleTitle',
                    maxLines: 1,
                    softWrap: false,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  percentageText,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: statusColor,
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
              CurrencyFormatter.format(remainingBalance, langCode),
              style: theme.textTheme.headlineLarge?.copyWith(
                fontWeight: FontWeight.w800,
                color: isNegative ? AppCategories.coral : theme.colorScheme.onSurface,
                letterSpacing: -0.5,
              ),
            ),
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: remainingRatio,
              minHeight: 8,
              backgroundColor: theme.colorScheme.surfaceContainerHighest,
              valueColor: AlwaysStoppedAnimation<Color>(statusColor),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 92,
                  child: _MetricItem(
                    label: s.income,
                    amount: totalIncome,
                    langCode: langCode,
                    color: AppCategories.incomeColor(context),
                    icon: Icons.arrow_downward_rounded,
                    subDetail:
                        '${s.salaryShort}: ${CurrencyFormatter.formatCompact(totalSalary, langCode)} • ${s.otherShort}: ${CurrencyFormatter.formatCompact(totalOtherIncome, langCode)}',
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SizedBox(
                  height: 92,
                  child: _MetricItem(
                    label: s.spent,
                    amount: totalExpense,
                    langCode: langCode,
                    color: AppCategories.expenseColor(context),
                    icon: Icons.arrow_upward_rounded,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 92,
                  child: _MetricItem(
                    label: s.savings,
                    amount: totalSaving,
                    langCode: langCode,
                    color: AppCategories.savingColor(context),
                    icon: Icons.savings_rounded,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SizedBox(
                  height: 92,
                  child: _HistoryActionCard(
                    label: s.history,
                    countLabel: '$transactionCount ${s.transactions}',
                    tapLabel: s.tapToView,
                    onTap: onHistoryTap,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetricItem extends StatelessWidget {
  final String label;
  final double amount;
  final String langCode;
  final Color color;
  final IconData icon;
  final String? subDetail;

  const _MetricItem({
    required this.label,
    required this.amount,
    required this.langCode,
    required this.color,
    required this.icon,
    this.subDetail,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Icon(icon, size: 15, color: color),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              CurrencyFormatter.format(amount, langCode),
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: theme.colorScheme.onSurface,
              ),
            ),
          ),
          if (subDetail != null) ...[
            const SizedBox(height: 3),
            Text(
              subDetail!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                fontSize: 10,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _HistoryActionCard extends StatelessWidget {
  final String label;
  final String countLabel;
  final String tapLabel;
  final VoidCallback onTap;

  const _HistoryActionCard({
    required this.label,
    required this.countLabel,
    required this.tapLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: theme.colorScheme.primary.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Icon(
                          Icons.history_rounded,
                          size: 15,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 18,
                    color: theme.colorScheme.primary,
                  ),
                ],
              ),
              const SizedBox(height: 6),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  countLabel,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ),
              const SizedBox(height: 3),
              Text(
                tapLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(
                  fontSize: 10,
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
