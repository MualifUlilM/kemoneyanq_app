import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kemoneyanq_app/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../app/providers.dart';
import '../../core/data/models/transaction.dart';
import '../../core/data/models/wallet.dart';
import '../../core/logic/transaction_mapper.dart';

class TransactionsScreen extends ConsumerStatefulWidget {
  const TransactionsScreen({super.key});

  @override
  ConsumerState<TransactionsScreen> createState() =>
      _TransactionsScreenState();
}

class _TransactionsScreenState extends ConsumerState<TransactionsScreen> {
  late DateTime _selectedMonth;
  String _query = '';
  TransactionType? _filterType;
  int? _filterWalletId;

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
    final listAsync = ref.watch(transactionsByMonthProvider(yearMonth));
    final walletsAsync = ref.watch(walletsProvider);
    final monthLabel = DateFormat('MMMM yyyy', 'id_ID').format(_selectedMonth);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.transactionsTitle),
        actions: [
          TextButton.icon(
            onPressed: _pickMonth,
            icon: const Icon(Icons.calendar_today_rounded),
            label: Text(l10n.monthPickerLabel(monthLabel)),
          ),
        ],
      ),
      body: listAsync.when(
        data: (items) {
          final filtered = _applyFilters(items);
          if (filtered.isEmpty) {
            return ListView(
              padding: const EdgeInsets.all(20),
              children: [
                walletsAsync.when(
                  data: (wallets) => _FilterBar(
                    query: _query,
                    filterType: _filterType,
                    wallets: wallets,
                    selectedWalletId: _filterWalletId,
                    onQueryChanged: (value) => setState(() => _query = value),
                    onFilterChanged: (value) =>
                        setState(() => _filterType = value),
                    onWalletChanged: (value) =>
                        setState(() => _filterWalletId = value),
                  ),
                  loading: () => _FilterBar(
                    query: _query,
                    filterType: _filterType,
                    wallets: const [],
                    selectedWalletId: _filterWalletId,
                    onQueryChanged: (value) => setState(() => _query = value),
                    onFilterChanged: (value) =>
                        setState(() => _filterType = value),
                    onWalletChanged: (value) =>
                        setState(() => _filterWalletId = value),
                  ),
                  error: (_, _) => _FilterBar(
                    query: _query,
                    filterType: _filterType,
                    wallets: const [],
                    selectedWalletId: _filterWalletId,
                    onQueryChanged: (value) => setState(() => _query = value),
                    onFilterChanged: (value) =>
                        setState(() => _filterType = value),
                    onWalletChanged: (value) =>
                        setState(() => _filterWalletId = value),
                  ),
                ),
                const SizedBox(height: 24),
                Center(child: Text(l10n.noTransactions)),
              ],
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: filtered.length + 1,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              if (index == 0) {
                return walletsAsync.when(
                  data: (wallets) => _FilterBar(
                    query: _query,
                    filterType: _filterType,
                    wallets: wallets,
                    selectedWalletId: _filterWalletId,
                    onQueryChanged: (value) => setState(() => _query = value),
                    onFilterChanged: (value) =>
                        setState(() => _filterType = value),
                    onWalletChanged: (value) =>
                        setState(() => _filterWalletId = value),
                  ),
                  loading: () => _FilterBar(
                    query: _query,
                    filterType: _filterType,
                    wallets: const [],
                    selectedWalletId: _filterWalletId,
                    onQueryChanged: (value) => setState(() => _query = value),
                    onFilterChanged: (value) =>
                        setState(() => _filterType = value),
                    onWalletChanged: (value) =>
                        setState(() => _filterWalletId = value),
                  ),
                  error: (_, _) => _FilterBar(
                    query: _query,
                    filterType: _filterType,
                    wallets: const [],
                    selectedWalletId: _filterWalletId,
                    onQueryChanged: (value) => setState(() => _query = value),
                    onFilterChanged: (value) =>
                        setState(() => _filterType = value),
                    onWalletChanged: (value) =>
                        setState(() => _filterWalletId = value),
                  ),
                );
              }
              final item = filtered[index - 1];
              return _TransactionTile(item: item);
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(child: Text(l10n.loadFailed)),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/transactions/new'),
        child: const Icon(Icons.add),
      ),
    );
  }

  List<TransactionView> _applyFilters(List<TransactionView> items) {
    final query = _query.trim().toLowerCase();
    return items.where((item) {
      if (_filterType != null && item.type != _filterType) {
        return false;
      }
      if (_filterWalletId != null) {
        final walletMatch = item.walletId == _filterWalletId ||
            item.targetWalletId == _filterWalletId;
        if (!walletMatch) {
          return false;
        }
      }
      if (query.isEmpty) {
        return true;
      }
      final description = item.description ?? '';
      final category = item.categoryName ?? '';
      final wallet = item.walletName ?? '';
      final targetWallet = item.targetWalletName ?? '';
      return description.toLowerCase().contains(query) ||
          category.toLowerCase().contains(query) ||
          wallet.toLowerCase().contains(query) ||
          targetWallet.toLowerCase().contains(query);
    }).toList();
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({
    required this.query,
    required this.filterType,
    required this.wallets,
    required this.selectedWalletId,
    required this.onQueryChanged,
    required this.onFilterChanged,
    required this.onWalletChanged,
  });

  final String query;
  final TransactionType? filterType;
  final List<Wallet> wallets;
  final int? selectedWalletId;
  final ValueChanged<String> onQueryChanged;
  final ValueChanged<TransactionType?> onFilterChanged;
  final ValueChanged<int?> onWalletChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      children: [
        TextField(
          decoration: InputDecoration(
            labelText: l10n.searchTransactions,
            prefixIcon: const Icon(Icons.search),
          ),
          onChanged: onQueryChanged,
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<int?>(
          initialValue: selectedWalletId,
          decoration: InputDecoration(labelText: l10n.walletLabel),
          items: [
            DropdownMenuItem<int?>(
              value: null,
              child: Text(l10n.allWallets),
            ),
            ...wallets.map(
              (wallet) => DropdownMenuItem<int?>(
                value: wallet.id,
                child: Text(wallet.name),
              ),
            ),
          ],
          onChanged: onWalletChanged,
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          children: [
            _FilterChip(
              label: l10n.filterAll,
              selected: filterType == null,
              onTap: () => onFilterChanged(null),
            ),
            _FilterChip(
              label: l10n.filterIncome,
              selected: filterType == TransactionType.income,
              onTap: () => onFilterChanged(TransactionType.income),
            ),
            _FilterChip(
              label: l10n.filterExpense,
              selected: filterType == TransactionType.expense,
              onTap: () => onFilterChanged(TransactionType.expense),
            ),
            _FilterChip(
              label: l10n.filterTransfer,
              selected: filterType == TransactionType.transfer,
              onTap: () => onFilterChanged(TransactionType.transfer),
            ),
          ],
        ),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
    );
  }
}

class _TransactionTile extends StatelessWidget {
  const _TransactionTile({required this.item});

  final TransactionView item;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: '${item.currencyCode} ',
    );
    final amountLabel = _formatAmount(formatter, item);
    final dateLabel = DateFormat('dd MMM').format(item.date);
    final color = _amountColor(item.type, context);
    final title = _titleText(l10n, item);
    final subtitle = _subtitleText(l10n, item);

    return InkWell(
      onTap: () => context.push('/transactions/${item.id}'),
      borderRadius: BorderRadius.circular(16),
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        builder: (context, value, child) => Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, (1 - value) * 6),
            child: child,
          ),
        ),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: color.withAlpha(26),
                  child: Icon(
                    _iconFor(item.type),
                    color: color,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      amountLabel,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: color,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      dateLabel,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _amountColor(TransactionType type, BuildContext context) {
    switch (type) {
      case TransactionType.income:
        return const Color(0xFF1A7F37);
      case TransactionType.expense:
        return const Color(0xFFB42318);
      case TransactionType.transfer:
        return Theme.of(context).colorScheme.primary;
    }
  }

  IconData _iconFor(TransactionType type) {
    switch (type) {
      case TransactionType.income:
        return Icons.arrow_downward_rounded;
      case TransactionType.expense:
        return Icons.arrow_upward_rounded;
      case TransactionType.transfer:
        return Icons.swap_horiz_rounded;
    }
  }

  String _formatAmount(NumberFormat formatter, TransactionView item) {
    final base = formatter.format(item.amount);
    switch (item.type) {
      case TransactionType.income:
        return '+$base';
      case TransactionType.expense:
        return '-$base';
      case TransactionType.transfer:
        return base;
    }
  }

  String _titleText(AppLocalizations l10n, TransactionView item) {
    final desc = item.description?.trim();
    if (desc != null && desc.isNotEmpty) {
      return desc;
    }
    if (item.type == TransactionType.transfer) {
      return l10n.transferShort;
    }
    return item.categoryName ?? l10n.noCategoryLabel;
  }

  String _subtitleText(AppLocalizations l10n, TransactionView item) {
    if (item.type == TransactionType.transfer) {
      final from = item.walletName ?? l10n.walletLabel;
      final to = item.targetWalletName ?? l10n.walletLabel;
      return '$from -> $to';
    }
    final category = item.categoryName ?? l10n.noCategoryLabel;
    final wallet = item.walletName ?? l10n.walletLabel;
    return '$category - $wallet';
  }
}
