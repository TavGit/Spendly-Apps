import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/cycle.dart';
import '../providers/finance_provider.dart';
import '../providers/language_provider.dart';
import '../providers/theme_provider.dart';
import '../utils/app_snackbar.dart';
import '../utils/app_strings.dart';
import '../utils/categories.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _showAddCycleDialog(
    BuildContext context,
    FinanceProvider provider,
    AppStrings s,
  ) async {
    final result = await showDialog<String>(
      context: context,
      builder: (_) => _AddCycleDialog(strings: s),
    );

    if (result != null && result.isNotEmpty) {
      await provider.addCycle(result);
    }
  }

  Future<void> _copyRecap(
    BuildContext context,
    FinanceProvider provider,
    AppStrings s,
  ) async {
    final recap = provider.generateRecapText(langCode: s.lang);
    await Clipboard.setData(ClipboardData(text: recap));
    if (!context.mounted) return;
    AppSnackBar.show(context, s.summaryCopied);
  }

  Future<void> _confirmDeleteCycle(
    BuildContext context,
    FinanceProvider provider,
    AppStrings s,
  ) async {
    if (provider.cycles.length <= 1) {
      AppSnackBar.show(context, s.minOneCycle);
      return;
    }

    final cycleTitle = provider.selectedCycle?.title ?? '';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.deleteCycleTitle),
        content: Text(s.deleteCycleBody(cycleTitle)),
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
            child: Text(s.delete),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final deleted = await provider.deleteCurrentCycle();
      if (!context.mounted) return;
      if (deleted) {
        AppSnackBar.show(context, s.cycleDeleted(cycleTitle));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final provider = context.watch<FinanceProvider>();
    final themeProvider = context.watch<ThemeProvider>();
    final langProvider = context.watch<LanguageProvider>();
    final s = AppStrings(langProvider.languageCode);

    final cardColor =
        isDark ? AppCategories.darkSurface : AppCategories.lightSurface;
    final cardBorder = AppCategories.borderColor(context);
    final accentIncome = AppCategories.incomeColor(context);
    final accentExpense = AppCategories.expenseColor(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(s.navSettings),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                s.paydayCycleAndSummary,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              Card(
                elevation: 0,
                color: cardColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(color: cardBorder, width: 1),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.activePaydayCycle,
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<int>(
                        isExpanded: true,
                        initialValue: provider.selectedCycle?.id,
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                        items: provider.cycles
                            .map(
                              (Cycle c) => DropdownMenuItem<int>(
                                value: c.id,
                                child: Text(
                                  c.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          if (value == null) return;
                          final chosen =
                              provider.cycles.firstWhere((c) => c.id == value);
                          provider.selectCycle(chosen);
                        },
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        height: 46,
                        child: OutlinedButton.icon(
                          onPressed: () =>
                              _showAddCycleDialog(context, provider, s),
                          icon: const Icon(Icons.add_rounded, size: 18),
                          label: Text(
                            s.addNewCycle,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        height: 46,
                        child: OutlinedButton.icon(
                          onPressed: () =>
                              _confirmDeleteCycle(context, provider, s),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: accentExpense,
                            side: BorderSide(
                              color: accentExpense.withValues(alpha: 0.6),
                            ),
                          ),
                          icon: const Icon(Icons.delete_outline_rounded,
                              size: 18),
                          label: Text(
                            s.deleteActiveCycle,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        height: 46,
                        child: FilledButton.icon(
                          onPressed: () => _copyRecap(context, provider, s),
                          style: FilledButton.styleFrom(
                            backgroundColor: accentIncome,
                            foregroundColor: Colors.white,
                          ),
                          icon: const Icon(Icons.copy_all_rounded, size: 18),
                          label: Text(
                            s.copyCycleSummary,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                s.appearance,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              Card(
                elevation: 0,
                color: cardColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(color: cardBorder, width: 1),
                ),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.translate_rounded,
                                  color: accentIncome),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Text(
                                  s.languageLabel,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          DropdownButtonFormField<String>(
                            isExpanded: true,
                            initialValue: langProvider.languageCode,
                            decoration: const InputDecoration(
                              border: OutlineInputBorder(),
                              isDense: true,
                            ),
                            items: [
                              DropdownMenuItem(
                                value: 'id',
                                child: Text(
                                  s.langOptionId,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              DropdownMenuItem(
                                value: 'en',
                                child: Text(
                                  s.langOptionEn,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                            onChanged: (val) {
                              if (val != null) {
                                langProvider.setLanguage(val);
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                    Divider(height: 1, color: cardBorder),
                    SwitchListTile(
                      secondary: Icon(
                        isDark
                            ? Icons.dark_mode_rounded
                            : Icons.light_mode_rounded,
                        color: accentIncome,
                      ),
                      title: Text(
                        s.darkMode,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(
                        isDark ? s.darkThemeActive : s.lightThemeActive,
                      ),
                      value: isDark,
                      onChanged: (_) => themeProvider.toggleTheme(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text(
                s.userGuide,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              Card(
                elevation: 0,
                color: cardColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(color: cardBorder, width: 1),
                ),
                child: ExpansionTile(
                  shape: const Border(),
                  leading: Icon(
                    Icons.menu_book_rounded,
                    color: accentIncome,
                  ),
                  title: Text(
                    s.howToUseSpendly,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  children: [
                    _GuideItem(title: s.guide1Title, description: s.guide1Desc),
                    const SizedBox(height: 10),
                    _GuideItem(title: s.guide2Title, description: s.guide2Desc),
                    const SizedBox(height: 10),
                    _GuideItem(title: s.guide3Title, description: s.guide3Desc),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text(
                s.aboutApp,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              Card(
                elevation: 0,
                color: cardColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(color: cardBorder, width: 1),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.asset(
                          'assets/images/spendly_icon.png',
                          width: 44,
                          height: 44,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Spendly — Personal Finance Tracker',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              s.version,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              s.credit,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: accentIncome,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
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

class _GuideItem extends StatelessWidget {
  final String title;
  final String description;

  const _GuideItem({
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          description,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            height: 1.4,
          ),
        ),
      ],
    );
  }
}

class _AddCycleDialog extends StatefulWidget {
  final AppStrings strings;

  const _AddCycleDialog({required this.strings});

  @override
  State<_AddCycleDialog> createState() => _AddCycleDialogState();
}

class _AddCycleDialogState extends State<_AddCycleDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.strings;
    return AlertDialog(
      title: Text(s.newCycleTitle),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        decoration: InputDecoration(
          labelText: s.cycleName,
          hintText: s.cycleNameHint,
          border: const OutlineInputBorder(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(s.cancel),
        ),
        FilledButton(
          onPressed: () {
            final text = _controller.text.trim();
            if (text.isNotEmpty) {
              Navigator.of(context).pop(text);
            }
          },
          child: Text(s.add),
        ),
      ],
    );
  }
}
