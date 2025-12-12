import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kemoneyanq_app/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

import '../../app/providers.dart';
import '../../core/analytics/monthly_summary.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final now = DateTime.now();
    final yearMonth = now.year * 100 + now.month;
    final summaryAsync = ref.watch(monthlySummaryProvider(yearMonth));
    final recommendationsAsync = ref.watch(recommendationsProvider(yearMonth));
    final breakdownAsync = ref.watch(categoryBreakdownProvider(yearMonth));
    final trendAsync = ref.watch(monthlyTrendProvider);
    final formatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ');

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.dashboardTitle),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            l10n.summaryThisMonth,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          summaryAsync.when(
            data: (summary) => _SummaryCard(
              title: l10n.incomeLabel,
              amount: formatter.format(summary.income),
            ),
            loading: () => _SummaryCard(
              title: l10n.incomeLabel,
              amount: l10n.loadingLabel,
            ),
            error: (_, _) => _SummaryCard(
              title: l10n.incomeLabel,
              amount: l10n.loadFailed,
            ),
          ),
          const SizedBox(height: 12),
          summaryAsync.when(
            data: (summary) => _SummaryCard(
              title: l10n.expenseLabel,
              amount: formatter.format(summary.expense),
            ),
            loading: () => _SummaryCard(
              title: l10n.expenseLabel,
              amount: l10n.loadingLabel,
            ),
            error: (_, _) => _SummaryCard(
              title: l10n.expenseLabel,
              amount: l10n.loadFailed,
            ),
          ),
          const SizedBox(height: 12),
          summaryAsync.when(
            data: (summary) {
              final change = summary.expenseChangePercent;
              final label = change == 0
                  ? l10n.stableLabel
                  : '${change > 0 ? '+' : ''}${change.toStringAsFixed(0)}%';
              return _SummaryCard(
                title: l10n.compareLastMonth,
                amount: label,
              );
            },
            loading: () => _SummaryCard(
              title: l10n.compareLastMonth,
              amount: l10n.loadingLabel,
            ),
            error: (_, _) => _SummaryCard(
              title: l10n.compareLastMonth,
              amount: l10n.loadFailed,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            l10n.recommendationTitle,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          recommendationsAsync.when(
            data: (items) => Column(
              children: items
                  .map((text) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _RecommendationCard(text: text),
                      ))
                  .toList(),
            ),
            loading: () => _RecommendationCard(
              text: l10n.loadingLabel,
            ),
            error: (_, _) => _RecommendationCard(
              text: l10n.loadFailed,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            l10n.categoryBreakdownTitle,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          breakdownAsync.when(
            data: (items) {
              if (items.isEmpty) {
                return _RecommendationCard(text: l10n.categoryNoData);
              }
              final maxAmount =
                  items.map((item) => item.amount).reduce((a, b) => a > b ? a : b);
              return Column(
                children: items.take(5).map((item) {
                  final ratio = maxAmount == 0 ? 0.0 : item.amount / maxAmount;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _CategoryBar(
                      label: item.name,
                      value: formatter.format(item.amount),
                      ratio: ratio,
                    ),
                  );
                }).toList(),
              );
            },
            loading: () => _RecommendationCard(text: l10n.loadingLabel),
            error: (_, _) => _RecommendationCard(
              text: l10n.loadFailed,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            l10n.trendTitle,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          trendAsync.when(
            data: (items) {
              if (items.isEmpty) {
                return _RecommendationCard(text: l10n.trendNoData);
              }
              final maxValue = items
                  .map((item) => item.income > item.expense
                      ? item.income
                      : item.expense)
                  .reduce((a, b) => a > b ? a : b);
              return _TrendChart(items: items, maxValue: maxValue);
            },
            loading: () => _RecommendationCard(text: l10n.loadingLabel),
            error: (_, _) => _RecommendationCard(
              text: l10n.loadFailed,
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.title, required this.amount});

  final String title;
  final String amount;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            Text(
              amount,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecommendationCard extends StatelessWidget {
  const _RecommendationCard({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          text,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ),
    );
  }
}

class _CategoryBar extends StatelessWidget {
  const _CategoryBar({
    required this.label,
    required this.value,
    required this.ratio,
  });

  final String label;
  final String value;
  final double ratio;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: ratio.clamp(0, 1),
                      minHeight: 8,
                      backgroundColor: color.withAlpha(31),
                      valueColor: AlwaysStoppedAnimation<Color>(color),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  value,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TrendChart extends StatelessWidget {
  const _TrendChart({required this.items, required this.maxValue});

  final List<MonthlySummary> items;
  final int maxValue;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    const incomeColor = Color(0xFF1A7F37);
    const expenseColor = Color(0xFFB42318);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: items.map((item) {
            final incomeRatio =
                maxValue == 0 ? 0.0 : item.income / maxValue;
            final expenseRatio =
                maxValue == 0 ? 0.0 : item.expense / maxValue;
            final label = _monthLabel(item.yearMonth);
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    SizedBox(
                      height: 80,
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            _Bar(
                              color: incomeColor,
                              ratio: incomeRatio,
                            ),
                            const SizedBox(height: 4),
                            _Bar(
                              color: expenseColor,
                              ratio: expenseRatio,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      label,
                      style: Theme.of(context)
                          .textTheme
                          .labelSmall
                          ?.copyWith(color: primary.withAlpha(179)),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  String _monthLabel(int yearMonth) {
    final year = yearMonth ~/ 100;
    final month = yearMonth % 100;
    final date = DateTime(year, month);
    return DateFormat('MMM', 'id_ID').format(date);
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.color, required this.ratio});

  final Color color;
  final double ratio;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: Container(
        height: (ratio.clamp(0, 1) * 60).toDouble() + 6,
        width: 14,
        decoration: BoxDecoration(
          color: color.withAlpha(230),
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }
}
