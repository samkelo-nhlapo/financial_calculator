import 'package:financial_calculator/core/services/local_storage_service.dart';
import 'package:financial_calculator/core/utils/currency_helper.dart';
import 'package:financial_calculator/core/widgets/glass_background.dart';
import 'package:financial_calculator/core/widgets/glass_container.dart';
import 'package:financial_calculator/core/widgets/glass_dialog.dart';
import 'package:financial_calculator/core/widgets/themed_app_bar.dart';
import 'package:financial_calculator/features/finance/models/category.dart';
import 'package:financial_calculator/features/finance/models/financial_item.dart';
import 'package:financial_calculator/features/finance/models/financial_model.dart';
import 'package:financial_calculator/features/finance/models/monthly_history.dart';
import 'package:financial_calculator/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

enum _HistoryView {
  monthly,
  deleted,
}

enum _HistoryMonthFilter {
  all,
  income,
  expense,
  saving,
}

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  _HistoryView _selectedView = _HistoryView.monthly;
  DateTime _selectedMonth = DateTime(DateTime.now().year, DateTime.now().month);
  _HistoryMonthFilter _selectedMonthFilter = _HistoryMonthFilter.all;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final financeModel = context.watch<FinanceModel>();
    final localStorage = context.watch<LocalStorageService>();
    final currencyCode = localStorage.getCurrencyCode();
    final currencyFormat = CurrencyHelper.currencyFormat(
      CurrencyHelper.deviceLocale,
      currencyCode,
    );
    final availableMonths = financeModel.availableHistoryMonths;
    final selectedMonth = _resolveSelectedMonth(availableMonths);

    return GlassBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: ThemedAppBar(
          title: l10n.history,
        ),
        body: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          child: Column(
            children: [
              SegmentedButton<_HistoryView>(
                showSelectedIcon: false,
                segments: <ButtonSegment<_HistoryView>>[
                  ButtonSegment<_HistoryView>(
                    value: _HistoryView.monthly,
                    icon: const Icon(Icons.calendar_month),
                    label: Text(l10n.monthlyHistory),
                  ),
                  ButtonSegment<_HistoryView>(
                    value: _HistoryView.deleted,
                    icon: const Icon(Icons.restore_from_trash),
                    label: Text(l10n.deletedItems),
                  ),
                ],
                selected: <_HistoryView>{_selectedView},
                onSelectionChanged: (selection) {
                  setState(() {
                    _selectedView = selection.first;
                  });
                },
              ),
              const SizedBox(height: 16),
              Expanded(
                child: _selectedView == _HistoryView.monthly
                    ? _buildMonthlyHistoryView(
                        context,
                        l10n,
                        financeModel,
                        selectedMonth,
                        availableMonths,
                        currencyFormat,
                      )
                    : _buildDeletedItemsView(
                        context,
                        l10n,
                        financeModel,
                        currencyFormat,
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMonthlyHistoryView(
    BuildContext context,
    AppLocalizations l10n,
    FinanceModel financeModel,
    DateTime selectedMonth,
    List<DateTime> availableMonths,
    NumberFormat currencyFormat,
  ) {
    final snapshot = financeModel.monthlyHistoryFor(selectedMonth);
    final filteredSnapshot = _applyMonthFilter(snapshot);
    final selectedMonthIndex = availableMonths.indexWhere(
      (month) => _isSameMonth(month, selectedMonth),
    );

    return ListView(
      children: [
        _buildMonthNavigator(
          context,
          l10n,
          selectedMonth,
          selectedMonthIndex,
          availableMonths,
        ),
        const SizedBox(height: 16),
        _buildMonthStatusCard(
          context,
          l10n,
          financeModel,
          selectedMonth,
        ),
        const SizedBox(height: 16),
        _buildMonthFilters(context, l10n, snapshot),
        const SizedBox(height: 16),
        _buildSummaryGrid(context, l10n, filteredSnapshot, currencyFormat),
        const SizedBox(height: 16),
        _buildCalendarGrid(context, filteredSnapshot, currencyFormat),
        const SizedBox(height: 16),
        if (filteredSnapshot.isEmpty)
          _buildMonthlyEmptyState(context, l10n)
        else
          _buildMonthlyEntriesList(
            context,
            l10n,
            filteredSnapshot,
            currencyFormat,
          ),
      ],
    );
  }

  Widget _buildMonthNavigator(
    BuildContext context,
    AppLocalizations l10n,
    DateTime selectedMonth,
    int selectedMonthIndex,
    List<DateTime> availableMonths,
  ) {
    final theme = Theme.of(context);

    return GlassContainer(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          IconButton(
            tooltip: l10n.previousMonth,
            onPressed: selectedMonthIndex > 0
                ? () {
                    setState(() {
                      _selectedMonth = availableMonths[selectedMonthIndex - 1];
                    });
                  }
                : null,
            icon: const Icon(Icons.chevron_left),
          ),
          Expanded(
            child: Column(
              children: [
                OutlinedButton(
                  key: const ValueKey<String>('historyMonthPickerButton'),
                  onPressed: () => _showMonthPicker(
                    context,
                    l10n,
                    selectedMonth: selectedMonth,
                    availableMonths: availableMonths,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          DateFormat.yMMMM().format(selectedMonth),
                          style: theme.textTheme.titleMedium,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(Icons.unfold_more_rounded, size: 18),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.monthActivity,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: l10n.nextMonth,
            onPressed: selectedMonthIndex >= 0 &&
                    selectedMonthIndex < availableMonths.length - 1
                ? () {
                    setState(() {
                      _selectedMonth = availableMonths[selectedMonthIndex + 1];
                    });
                  }
                : null,
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthStatusCard(
    BuildContext context,
    AppLocalizations l10n,
    FinanceModel financeModel,
    DateTime selectedMonth,
  ) {
    final isActiveMonth = _isSameMonth(
      selectedMonth,
      financeModel.activeFinanceMonth,
    );

    return GlassContainer(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 12,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isActiveMonth
                        ? l10n.activeFinanceMonth
                        : l10n.closedMonthSnapshot,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    DateFormat.yMMMM().format(selectedMonth),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withValues(alpha: 0.72),
                        ),
                  ),
                ],
              ),
              if (isActiveMonth)
                FilledButton.icon(
                  key: const ValueKey<String>('closeActiveMonthButton'),
                  onPressed: () => _closeSelectedMonth(
                    context,
                    l10n,
                    financeModel,
                    selectedMonth,
                  ),
                  icon: const Icon(Icons.task_alt),
                  label: Text(l10n.closeMonth),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            isActiveMonth
                ? l10n.activeFinanceMonthDescription
                : l10n.closedMonthSnapshotDescription,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.78),
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthFilters(
    BuildContext context,
    AppLocalizations l10n,
    MonthlyHistorySnapshot snapshot,
  ) {
    return GlassContainer(
      padding: const EdgeInsets.all(16),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          _buildMonthFilterChip(
            context,
            label: l10n.allActivity,
            count: snapshot.entries.length,
            filter: _HistoryMonthFilter.all,
          ),
          _buildMonthFilterChip(
            context,
            label: l10n.income,
            count: snapshot.entries
                .where(
                  (entry) => entry.category == MonthlyHistoryCategory.income,
                )
                .length,
            filter: _HistoryMonthFilter.income,
          ),
          _buildMonthFilterChip(
            context,
            label: l10n.expenses,
            count: snapshot.entries
                .where(
                  (entry) => entry.category == MonthlyHistoryCategory.expense,
                )
                .length,
            filter: _HistoryMonthFilter.expense,
          ),
          _buildMonthFilterChip(
            context,
            label: l10n.savings,
            count: snapshot.entries
                .where(
                  (entry) => entry.category == MonthlyHistoryCategory.saving,
                )
                .length,
            filter: _HistoryMonthFilter.saving,
          ),
        ],
      ),
    );
  }

  Widget _buildMonthFilterChip(
    BuildContext context, {
    required String label,
    required int count,
    required _HistoryMonthFilter filter,
  }) {
    return ChoiceChip(
      key: ValueKey<String>('historyMonthFilter_${filter.name}'),
      label: Text('$label ($count)'),
      selected: _selectedMonthFilter == filter,
      onSelected: (_) {
        setState(() {
          _selectedMonthFilter = filter;
        });
      },
      selectedColor:
          Theme.of(context).colorScheme.primary.withValues(alpha: 0.18),
    );
  }

  Widget _buildSummaryGrid(
    BuildContext context,
    AppLocalizations l10n,
    MonthlyHistorySnapshot snapshot,
    NumberFormat currencyFormat,
  ) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.45,
      children: [
        _buildMetricCard(
          context,
          label: l10n.income,
          amount: snapshot.totalIncome,
          currencyFormat: currencyFormat,
          color: const Color(0xFF16A34A),
        ),
        _buildMetricCard(
          context,
          label: l10n.expenses,
          amount: snapshot.totalExpenses,
          currencyFormat: currencyFormat,
          color: const Color(0xFFDC2626),
        ),
        _buildMetricCard(
          context,
          label: l10n.savings,
          amount: snapshot.totalSavings,
          currencyFormat: currencyFormat,
          color: const Color(0xFF2563EB),
        ),
        _buildMetricCard(
          context,
          label: l10n.disposableIncome,
          amount: snapshot.disposableIncome,
          currencyFormat: currencyFormat,
          color: snapshot.disposableIncome >= 0
              ? const Color(0xFF0F766E)
              : const Color(0xFFB45309),
          signed: true,
        ),
      ],
    );
  }

  Widget _buildMetricCard(
    BuildContext context, {
    required String label,
    required double amount,
    required NumberFormat currencyFormat,
    required Color color,
    bool signed = false,
  }) {
    final formattedAmount = signed
        ? '${amount >= 0 ? '+' : '-'}${currencyFormat.format(amount.abs())}'
        : currencyFormat.format(amount);

    return GlassContainer(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.7),
                ),
          ),
          const SizedBox(height: 8),
          Text(
            formattedAmount,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildCalendarGrid(
    BuildContext context,
    MonthlyHistorySnapshot snapshot,
    NumberFormat currencyFormat,
  ) {
    final materialLocalizations = MaterialLocalizations.of(context);
    final weekdayLabels = _weekdayLabels(materialLocalizations);
    final firstDayOffset = _firstDayOffset(
      snapshot.month,
      materialLocalizations.firstDayOfWeekIndex,
    );
    final daysInMonth = DateUtils.getDaysInMonth(
      snapshot.month.year,
      snapshot.month.month,
    );
    final totalCells = firstDayOffset + daysInMonth;
    final trailingCells = (7 - (totalCells % 7)) % 7;
    final cellCount = totalCells + trailingCells;

    return GlassContainer(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: weekdayLabels.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 1.6,
            ),
            itemBuilder: (context, index) {
              return Center(
                child: Text(
                  weekdayLabels[index],
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.72),
                      ),
                ),
              );
            },
          ),
          const SizedBox(height: 8),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: cellCount,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 0.82,
            ),
            itemBuilder: (context, index) {
              if (index < firstDayOffset || index >= firstDayOffset + daysInMonth) {
                return const SizedBox.shrink();
              }

              final day = index - firstDayOffset + 1;
              final dayDate = DateTime(
                snapshot.month.year,
                snapshot.month.month,
                day,
              );
              final dayEntries =
                  snapshot.entriesByDay[dayDate] ?? const <MonthlyHistoryEntry>[];

              return _buildDayCell(
                context,
                day: day,
                dayDate: dayDate,
                dayEntries: dayEntries,
                currencyFormat: currencyFormat,
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDayCell(
    BuildContext context, {
    required int day,
    required DateTime dayDate,
    required List<MonthlyHistoryEntry> dayEntries,
    required NumberFormat currencyFormat,
  }) {
    final theme = Theme.of(context);
    final incomeTotal = dayEntries
        .where((entry) => entry.category == MonthlyHistoryCategory.income)
        .fold(0.0, (sum, entry) => sum + entry.amount);
    final expenseTotal = dayEntries
        .where((entry) => entry.category == MonthlyHistoryCategory.expense)
        .fold(0.0, (sum, entry) => sum + entry.amount);
    final savingTotal = dayEntries
        .where((entry) => entry.category == MonthlyHistoryCategory.saving)
        .fold(0.0, (sum, entry) => sum + entry.amount);
    final dailyNet = incomeTotal - expenseTotal - savingTotal;
    final isToday = DateUtils.isSameDay(dayDate, DateTime.now());

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: dayEntries.isEmpty
            ? Colors.white.withValues(alpha: 0.18)
            : theme.colorScheme.surface.withValues(alpha: 0.48),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isToday
              ? theme.colorScheme.primary.withValues(alpha: 0.85)
              : Colors.white.withValues(alpha: dayEntries.isEmpty ? 0.12 : 0.28),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                '$day',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              if (dayEntries.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '${dayEntries.length}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
          const Spacer(),
          if (dayEntries.isNotEmpty) ...[
            Text(
              '${dailyNet >= 0 ? '+' : '-'}${currencyFormat.format(dailyNet.abs())}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: dailyNet >= 0
                    ? const Color(0xFF15803D)
                    : const Color(0xFFB91C1C),
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 4,
              runSpacing: 4,
              children: dayEntries.take(3).map((entry) {
                return Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: _entryColor(entry.category),
                    shape: BoxShape.circle,
                  ),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMonthlyEntriesList(
    BuildContext context,
    AppLocalizations l10n,
    MonthlyHistorySnapshot snapshot,
    NumberFormat currencyFormat,
  ) {
    final groupedEntries = snapshot.entriesByDay.entries.toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            l10n.monthActivity,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        const SizedBox(height: 12),
        ...groupedEntries.map((group) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: GlassContainer(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    DateFormat.yMMMMEEEEd().format(group.key),
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 12),
                  ...group.value.asMap().entries.map((entry) {
                    final item = entry.value;
                    final hasDivider = entry.key < group.value.length - 1;

                    return Column(
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: _entryColor(item.category)
                                    .withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                item.icon,
                                color: _entryColor(item.category),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.name,
                                    style:
                                        Theme.of(context).textTheme.titleSmall,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    _entryLabel(l10n, item),
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .onSurface
                                              .withValues(alpha: 0.7),
                                        ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              '${item.category == MonthlyHistoryCategory.income ? '+' : '-'}${currencyFormat.format(item.amount)}',
                              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: _entryColor(item.category),
                                  ),
                            ),
                          ],
                        ),
                        if (hasDivider) ...[
                          const SizedBox(height: 12),
                          Divider(
                            height: 1,
                            color: Colors.white.withValues(alpha: 0.12),
                          ),
                          const SizedBox(height: 12),
                        ],
                      ],
                    );
                  }),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildMonthlyEmptyState(
    BuildContext context,
    AppLocalizations l10n,
  ) {
    return GlassContainer(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.calendar_view_month,
            size: 56,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: 16),
          Text(
            l10n.noHistoryForMonth,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.78),
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildDeletedItemsView(
    BuildContext context,
    AppLocalizations l10n,
    FinanceModel financeModel,
    NumberFormat currencyFormat,
  ) {
    final deletedItems = financeModel.deletedItems;

    if (deletedItems.isEmpty) {
      return _buildDeletedEmptyState(context, l10n);
    }

    return ListView.separated(
      itemCount: deletedItems.length,
      itemBuilder: (context, index) {
        final deletedItem = deletedItems[index];
        final FinancialItem item = deletedItem.item;

        return GlassContainer(
          padding: EdgeInsets.zero,
          child: ListTile(
            leading: Icon(
              item.icon,
              color: Theme.of(context).colorScheme.primary,
            ),
            title: Text(item.name),
            subtitle: Text(
              '${_categoryLabel(l10n, deletedItem.category)} • ${currencyFormat.format(item.amount)}',
            ),
            trailing: FilledButton.icon(
              icon: const Icon(Icons.restore_from_trash),
              label: Text(l10n.restore),
              onPressed: () {
                financeModel.restoreItem(deletedItem);

                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    SnackBar(
                      content: Text(l10n.itemRestored(item.name)),
                      duration: const Duration(seconds: 2),
                    ),
                  );
              },
            ),
          ),
        );
      },
      separatorBuilder: (context, index) => const SizedBox(height: 12),
    );
  }

  Widget _buildDeletedEmptyState(BuildContext context, AppLocalizations l10n) {
    final colorScheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: GlassContainer(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.history,
                size: 64,
                color: colorScheme.primary,
              ),
              const SizedBox(height: 16),
              Text(
                l10n.recycleBinEmpty,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: colorScheme.onSurface.withValues(alpha: 0.7),
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: () => Navigator.of(context).maybePop(),
                child: Text(l10n.backToOverview),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<String> _weekdayLabels(MaterialLocalizations materialLocalizations) {
    final labels = materialLocalizations.narrowWeekdays;
    final firstDayOfWeek = materialLocalizations.firstDayOfWeekIndex;

    return <String>[
      for (var index = 0; index < labels.length; index++)
        labels[(firstDayOfWeek + index) % labels.length],
    ];
  }

  int _firstDayOffset(DateTime month, int firstDayOfWeekIndex) {
    final weekdayFromSunday = DateTime(month.year, month.month, 1).weekday % 7;
    return (weekdayFromSunday - firstDayOfWeekIndex + 7) % 7;
  }

  DateTime _resolveSelectedMonth(List<DateTime> availableMonths) {
    for (final month in availableMonths) {
      if (_isSameMonth(month, _selectedMonth)) {
        return month;
      }
    }
    return availableMonths.last;
  }

  bool _isSameMonth(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month;
  }

  MonthlyHistorySnapshot _applyMonthFilter(MonthlyHistorySnapshot snapshot) {
    if (_selectedMonthFilter == _HistoryMonthFilter.all) {
      return snapshot;
    }

    final category = switch (_selectedMonthFilter) {
      _HistoryMonthFilter.all => null,
      _HistoryMonthFilter.income => MonthlyHistoryCategory.income,
      _HistoryMonthFilter.expense => MonthlyHistoryCategory.expense,
      _HistoryMonthFilter.saving => MonthlyHistoryCategory.saving,
    };

    return MonthlyHistorySnapshot(
      month: snapshot.month,
      entries: snapshot.entries
          .where((entry) => entry.category == category)
          .toList(growable: false),
    );
  }

  Future<void> _showMonthPicker(
    BuildContext context,
    AppLocalizations l10n, {
    required DateTime selectedMonth,
    required List<DateTime> availableMonths,
  }) async {
    final selected = await showDialog<DateTime>(
      context: context,
      builder: (context) {
        final months = availableMonths.reversed.toList(growable: false);

        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: GlassContainer(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: 480,
                maxHeight: MediaQuery.of(context).size.height * 0.72,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.jumpToMonth,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: ListView.separated(
                      itemCount: months.length,
                      itemBuilder: (context, index) {
                        final month = months[index];
                        final isSelected = _isSameMonth(month, selectedMonth);

                        return ListTile(
                          key: ValueKey<String>(
                            'historyMonthOption_${month.year}_${month.month}',
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          title: Text(DateFormat.yMMMM().format(month)),
                          trailing: isSelected
                              ? Icon(
                                  Icons.check_circle,
                                  color: Theme.of(context).colorScheme.primary,
                                )
                              : null,
                          onTap: () => Navigator.of(context).pop(month),
                        );
                      },
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 8),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );

    if (!mounted || selected == null) {
      return;
    }

    setState(() {
      _selectedMonth = selected;
    });
  }

  Future<void> _closeSelectedMonth(
    BuildContext context,
    AppLocalizations l10n,
    FinanceModel financeModel,
    DateTime selectedMonth,
  ) async {
    final nextMonth = DateTime(selectedMonth.year, selectedMonth.month + 1);
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => GlassDialog(
        title: Text(l10n.closeMonthTitle),
        content: Text(
          l10n.closeMonthConfirmation(
            DateFormat.yMMMM().format(selectedMonth),
            DateFormat.yMMMM().format(nextMonth),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.closeAction),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) {
      return;
    }

    final closedMonth = financeModel.activeFinanceMonth;
    await financeModel.closeActiveMonth();

    if (!mounted) {
      return;
    }

    final newActiveMonth = financeModel.activeFinanceMonth;
    setState(() {
      _selectedMonth = newActiveMonth;
    });

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            l10n.monthClosedMessage(
              DateFormat.yMMMM().format(closedMonth),
              DateFormat.yMMMM().format(newActiveMonth),
            ),
          ),
          duration: const Duration(seconds: 3),
        ),
      );
  }

  String _entryLabel(AppLocalizations l10n, MonthlyHistoryEntry entry) {
    final category = switch (entry.category) {
      MonthlyHistoryCategory.income => l10n.income,
      MonthlyHistoryCategory.expense => l10n.expenses,
      MonthlyHistoryCategory.saving => l10n.savings,
    };

    if (!entry.isRecurring) {
      return category;
    }

    return '$category • ${l10n.recurringLabel}';
  }

  Color _entryColor(MonthlyHistoryCategory category) {
    switch (category) {
      case MonthlyHistoryCategory.income:
        return const Color(0xFF16A34A);
      case MonthlyHistoryCategory.expense:
        return const Color(0xFFDC2626);
      case MonthlyHistoryCategory.saving:
        return const Color(0xFF2563EB);
    }
  }

  String _categoryLabel(AppLocalizations l10n, Category category) {
    switch (category) {
      case Category.income:
        return l10n.income;
      case Category.expense:
        return l10n.expenses;
      case Category.saving:
        return l10n.savings;
    }
  }
}
