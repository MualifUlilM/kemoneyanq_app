import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kemoneyanq_app/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

import '../../app/providers.dart';
import '../../core/analytics/category_breakdown_service.dart';
import '../../core/analytics/monthly_summary.dart';

class InsightsScreen extends ConsumerStatefulWidget {
  const InsightsScreen({super.key});

  @override
  ConsumerState<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends ConsumerState<InsightsScreen> {
  late DateTime _selectedMonth;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedMonth = DateTime(now.year, now.month);
  }

  Future<void> _pickMonth() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedMonth,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked == null) {
      return;
    }
    setState(() {
      _selectedMonth = DateTime(picked.year, picked.month);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final yearMonth = _selectedMonth.year * 100 + _selectedMonth.month;
    final monthLabel = DateFormat('MMMM yyyy', 'id_ID').format(_selectedMonth);
    final breakdownAsync = ref.watch(categoryBreakdownProvider(yearMonth));
    final trendAsync = ref.watch(monthlyTrendProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.insightsTitle),
        actions: [
          TextButton.icon(
            onPressed: _pickMonth,
            icon: const Icon(Icons.calendar_today_rounded),
            label: Text(l10n.monthPickerLabel(monthLabel)),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            l10n.insightTrendTitle,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          trendAsync.when(
            data: (items) {
              if (items.isEmpty) {
                return _EmptyCard(text: l10n.insightNoTrend);
              }
              final maxValue = items
                  .map((item) => item.income > item.expense
                      ? item.income
                      : item.expense)
                  .reduce((a, b) => a > b ? a : b);
              return _TrendChart(items: items, maxValue: maxValue);
            },
            loading: () => _EmptyCard(text: l10n.loadingLabel),
            error: (_, _) => _EmptyCard(text: l10n.loadFailed),
          ),
          const SizedBox(height: 20),
          Text(
            l10n.insightCategoryTitle,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          breakdownAsync.when(
            data: (items) {
              if (items.isEmpty) {
                return _EmptyCard(text: l10n.insightNoCategory);
              }
              return _PieSection(items: items);
            },
            loading: () => _EmptyCard(text: l10n.loadingLabel),
            error: (_, _) => _EmptyCard(text: l10n.loadFailed),
          ),
        ],
      ),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Text(text),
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
    const incomeColor = Color(0xFF1A7F37);
    const expenseColor = Color(0xFFB42318);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: items.map((item) {
            final incomeRatio = maxValue == 0 ? 0.0 : item.income / maxValue;
            final expenseRatio = maxValue == 0 ? 0.0 : item.expense / maxValue;
            final label = _monthLabel(item.yearMonth);
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    SizedBox(
                      height: 90,
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            _Bar(color: incomeColor, ratio: incomeRatio),
                            const SizedBox(height: 4),
                            _Bar(color: expenseColor, ratio: expenseRatio),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      label,
                      style: Theme.of(context).textTheme.labelSmall,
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
    return DateFormat('MMM', 'id_ID').format(DateTime(year, month));
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.color, required this.ratio});

  final Color color;
  final double ratio;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: (ratio.clamp(0, 1) * 70).toDouble() + 6,
      width: 14,
      decoration: BoxDecoration(
        color: color.withAlpha(230),
        borderRadius: BorderRadius.circular(8),
      ),
    );
  }
}

class _PieSection extends StatelessWidget {
  const _PieSection({required this.items});

  final List<CategoryBreakdownItem> items;

  @override
  Widget build(BuildContext context) {
    final total = items.fold<int>(0, (sum, item) => sum + item.amount);
    final colors = [
      const Color(0xFF1F6FEB),
      const Color(0xFF0EA5E9),
      const Color(0xFF22C55E),
      const Color(0xFFF97316),
      const Color(0xFFE11D48),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            SizedBox(
              height: 180,
              child: CustomPaint(
                painter: _PiePainter(items: items, colors: colors),
                child: Center(
                  child: Text(
                    total == 0 ? '0' : NumberFormat.compact().format(total),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Column(
              children: items.take(5).toList().asMap().entries.map((entry) {
                final index = entry.key;
                final item = entry.value;
                final color = colors[index % colors.length];
                final percent = total == 0
                    ? 0
                    : (item.amount / total * 100).round();
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(child: Text(item.name)),
                      Text('$percent%'),
                    ],
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}

class _PiePainter extends CustomPainter {
  _PiePainter({required this.items, required this.colors});

  final List<CategoryBreakdownItem> items;
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    final total = items.fold<double>(0, (sum, item) => sum + item.amount);
    if (total <= 0) {
      return;
    }

    final rect = Rect.fromCircle(
      center: Offset(size.width / 2, size.height / 2),
      radius: min(size.width, size.height) / 2.4,
    );
    var startAngle = -pi / 2;

    for (var i = 0; i < items.length; i++) {
      final sweep = (items[i].amount / total) * 2 * pi;
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 26
        ..color = colors[i % colors.length];
      canvas.drawArc(rect, startAngle, sweep, false, paint);
      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _PiePainter oldDelegate) {
    return oldDelegate.items != items;
  }
}
