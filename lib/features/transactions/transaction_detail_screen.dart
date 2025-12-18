import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kemoneyanq_app/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../app/providers.dart';
import '../../core/data/models/transaction.dart';
import '../../core/logic/transaction_mapper.dart';

class TransactionDetailScreen extends ConsumerWidget {
  const TransactionDetailScreen({super.key, required this.id});

  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    if (id <= 0) {
      return Scaffold(
        body: Center(child: Text(l10n.transactionNotFound)),
      );
    }

    final detailAsync = ref.watch(transactionDetailProvider(id));
    final detail = detailAsync.valueOrNull;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.transactionDetailTitle),
        actions: [
          if (detail != null)
            IconButton(
              onPressed: () => _openEdit(context, detail),
              icon: const Icon(Icons.edit),
            ),
          if (detail != null)
            IconButton(
              onPressed: () => _confirmDelete(context, ref, detail),
              icon: const Icon(Icons.delete_outline),
            ),
        ],
      ),
      body: detailAsync.when(
        data: (detail) {
          if (detail == null) {
            return Center(child: Text(l10n.transactionNotFound));
          }
          final formatter = NumberFormat.currency(
            locale: 'id_ID',
            symbol: '${detail.currencyCode} ',
          );
          final amountLabel = _formatAmount(formatter, detail);
          final dateLabel = DateFormat('dd MMM yyyy').format(detail.date);

          final title = _titleText(l10n, detail);
          final subtitle = _subtitleText(l10n, detail);

          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 24),
                _DetailRow(label: l10n.typeLabel, value: _typeLabel(context, detail.type)),
                const SizedBox(height: 12),
                _DetailRow(label: l10n.dateLabel, value: dateLabel),
                const SizedBox(height: 12),
                _DetailRow(label: l10n.amountLabel, value: amountLabel),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(child: Text(l10n.loadFailed)),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
      ],
    );
  }
}

String _typeLabel(BuildContext context, TransactionType type) {
  final l10n = AppLocalizations.of(context)!;
  switch (type) {
    case TransactionType.income:
      return l10n.filterIncome;
    case TransactionType.expense:
      return l10n.filterExpense;
    case TransactionType.transfer:
      return l10n.filterTransfer;
  }
}

String _formatAmount(NumberFormat formatter, TransactionView detail) {
  final base = formatter.format(detail.amount);
  switch (detail.type) {
    case TransactionType.income:
      return '+$base';
    case TransactionType.expense:
      return '-$base';
    case TransactionType.transfer:
      return base;
  }
}

String _titleText(AppLocalizations l10n, TransactionView detail) {
  final desc = detail.description?.trim();
  if (desc != null && desc.isNotEmpty) {
    return desc;
  }
  if (detail.type == TransactionType.transfer) {
    return l10n.transferShort;
  }
  return detail.categoryName ?? l10n.noCategoryLabel;
}

String _subtitleText(AppLocalizations l10n, TransactionView detail) {
  if (detail.type == TransactionType.transfer) {
    final from = detail.walletName ?? l10n.walletLabel;
    final to = detail.targetWalletName ?? l10n.walletLabel;
    return '$from -> $to';
  }
  final category = detail.categoryName ?? l10n.noCategoryLabel;
  final wallet = detail.walletName ?? l10n.walletLabel;
  return '$category - $wallet';
}

Future<void> _confirmDelete(
  BuildContext context,
  WidgetRef ref,
  TransactionView detail,
) async {
  final l10n = AppLocalizations.of(context)!;
  final shouldDelete = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l10n.transactionDeleteTitle),
      content: Text(l10n.transactionDeleteMessage),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l10n.commonCancel),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(l10n.commonDelete),
        ),
      ],
    ),
  );

  if (shouldDelete != true) {
    return;
  }

  final repo = await ref.read(transactionRepositoryProvider.future);
  await repo.deleteTransaction(detail.id);
  ref.invalidate(transactionsByMonthProvider);
  ref.invalidate(walletBalanceProvider);
  ref.invalidate(monthlySummaryProvider);
  ref.invalidate(recommendationsProvider);
  ref.invalidate(categoryBreakdownProvider);
  ref.invalidate(monthlyTrendProvider);

  if (context.mounted) {
    Navigator.pop(context);
  }
}

void _openEdit(BuildContext context, TransactionView detail) {
  if (detail.type == TransactionType.transfer) {
    context.push('/wallets/transfer/${detail.id}');
    return;
  }
  context.push('/transactions/${detail.id}/edit');
}
