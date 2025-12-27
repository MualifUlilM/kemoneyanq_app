import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
import 'package:kemoneyanq_app/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

import '../../app/providers.dart';
import '../../core/data/models/category.dart';
import '../../core/data/models/savings_goal.dart';
import '../../core/data/models/transaction.dart';
import '../../core/data/models/wallet.dart';
import '../../core/logic/savings_goal_mapper.dart';

class SavingsScreen extends ConsumerWidget {
  const SavingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final goalsAsync = ref.watch(savingsGoalViewsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.savingsTitle),
      ),
      body: goalsAsync.when(
        data: (goals) {
          if (goals.isEmpty) {
            return Center(
              child: TextButton.icon(
                onPressed: () => _showAddGoal(context, ref),
                icon: const Icon(Icons.add),
                label: Text(l10n.addSavingsGoal),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: goals.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final goal = goals[index];
              return _GoalCard(goal: goal);
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(child: Text(l10n.loadFailed)),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddGoal(context, ref),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _GoalCard extends ConsumerWidget {
  const _GoalCard({required this.goal});

  final SavingsGoalView goal;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final formatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ');

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              goal.goal.name,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Text(
              '${formatter.format(goal.currentAmount)} / ${formatter.format(goal.targetAmount)}',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(value: goal.progress.clamp(0, 1)),
            const SizedBox(height: 12),
            Row(
              children: [
                Text(
                  l10n.savingsRemainingLabel(
                    formatter.format(goal.remaining),
                  ),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => _showGoalMenu(context, ref, goal),
                  icon: const Icon(Icons.more_vert),
                ),
                TextButton(
                  onPressed: () => _showDeposit(context, ref, goal.goal),
                  child: Text(l10n.commonAdd),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> _showAddGoal(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context)!;
  final nameController = TextEditingController();
  final targetController = TextEditingController();
  final noteController = TextEditingController();

  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l10n.savingsGoalTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: nameController,
            decoration: InputDecoration(labelText: l10n.nameLabel),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: targetController,
            decoration: InputDecoration(labelText: l10n.savingsTargetLabel),
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: noteController,
            decoration: InputDecoration(labelText: l10n.savingsNoteLabel),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l10n.commonCancel),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(l10n.commonSave),
        ),
      ],
    ),
  );

  if (result != true) {
    nameController.dispose();
    targetController.dispose();
    noteController.dispose();
    return;
  }

  final name = nameController.text.trim();
  final targetText = targetController.text.replaceAll(RegExp(r'[^0-9]'), '');
  final target = int.tryParse(targetText) ?? 0;
  final note = noteController.text.trim();

  nameController.dispose();
  targetController.dispose();
  noteController.dispose();

  if (name.isEmpty || target <= 0) {
    return;
  }

  final repo = await ref.read(savingsGoalRepositoryProvider.future);
  await repo.addGoal(
    name: name,
    targetAmount: target,
    note: note.isEmpty ? null : note,
  );
  ref.invalidate(savingsGoalViewsProvider);
}

Future<void> _showDeposit(
  BuildContext context,
  WidgetRef ref,
  SavingsGoal goal,
) async {
  final wallets = await ref.read(walletsProvider.future);
  if (!context.mounted) {
    return;
  }
  if (wallets.isEmpty) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.savingsNeedWallet)),
      );
    }
    return;
  }

  Wallet? selectedWallet = wallets.first;
  final amountController = TextEditingController();
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.savingsAddDepositTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<Wallet>(
              initialValue: selectedWallet,
              decoration: InputDecoration(labelText: AppLocalizations.of(context)!.walletLabel),
              items: wallets
                  .map(
                    (wallet) => DropdownMenuItem<Wallet>(
                      value: wallet,
                      child: Text(wallet.name),
                    ),
                  )
                  .toList(),
              onChanged: (value) => setState(() => selectedWallet = value),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: amountController,
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context)!.savingsDepositAmountLabel,
              ),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppLocalizations.of(context)!.commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(AppLocalizations.of(context)!.commonAdd),
          ),
        ],
      ),
    ),
  );

  if (result != true) {
    amountController.dispose();
    return;
  }

  final amountText = amountController.text.replaceAll(RegExp(r'[^0-9]'), '');
  final amount = int.tryParse(amountText) ?? 0;
  amountController.dispose();

  if (amount <= 0) {
    return;
  }

  final wallet = selectedWallet;
  if (wallet == null) {
    return;
  }

  final repo = await ref.read(savingsGoalRepositoryProvider.future);
  await repo.addDeposit(goal: goal, amount: amount);
  final categoryId = await _getOrCreateSavingsCategoryId(ref);
  if (categoryId != null) {
    final transactionRepo = await ref.read(transactionRepositoryProvider.future);
    await transactionRepo.addTransaction(
      type: TransactionType.expense,
      amount: amount,
      date: DateTime.now(),
      walletId: wallet.id,
      categoryId: categoryId,
      description: 'Setoran tabungan: ${goal.name}',
    );
  }

  ref.invalidate(savingsGoalViewsProvider);
  ref.invalidate(transactionsByMonthProvider);
  ref.invalidate(walletBalanceProvider);
  ref.invalidate(monthlySummaryProvider);
  ref.invalidate(recommendationsProvider);
  ref.invalidate(categoryBreakdownProvider);
  ref.invalidate(monthlyTrendProvider);
}

Future<int?> _getOrCreateSavingsCategoryId(WidgetRef ref) async {
  final isar = await ref.read(isarProvider.future);
  final existing = await isar.categorys
      .filter()
      .nameEqualTo('Tabungan')
      .findFirst();
  if (existing != null) {
    return existing.id;
  }

  final category = Category()
    ..name = 'Tabungan'
    ..type = CategoryType.expense
    ..keywords = ['tabungan', 'menabung', 'saving'];
  final id = await isar.writeTxn(() => isar.categorys.put(category));
  ref.invalidate(categoriesProvider);
  return id;
}

Future<void> _showGoalMenu(
  BuildContext context,
  WidgetRef ref,
  SavingsGoalView goal,
) async {
  final l10n = AppLocalizations.of(context)!;
  final action = await showModalBottomSheet<String>(
    context: context,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.edit),
            title: Text(l10n.commonEdit),
            onTap: () => Navigator.pop(context, 'edit'),
          ),
          ListTile(
            leading: const Icon(Icons.delete_outline),
            title: Text(l10n.commonDelete),
            onTap: () => Navigator.pop(context, 'delete'),
          ),
        ],
      ),
    ),
  );

  if (!context.mounted) {
    return;
  }

  if (action == 'edit') {
    await _showEditGoal(context, ref, goal);
  } else if (action == 'delete') {
    await _confirmDeleteGoal(context, ref, goal);
  }
}

Future<void> _showEditGoal(
  BuildContext context,
  WidgetRef ref,
  SavingsGoalView goal,
) async {
  final l10n = AppLocalizations.of(context)!;
  final nameController = TextEditingController(text: goal.goal.name);
  final targetController =
      TextEditingController(text: goal.targetAmount.toString());
  final noteController = TextEditingController(text: goal.goal.note ?? '');

  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l10n.savingsEditTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: nameController,
            decoration: InputDecoration(labelText: l10n.nameLabel),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: targetController,
            decoration: InputDecoration(labelText: l10n.savingsTargetLabel),
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: noteController,
            decoration: InputDecoration(labelText: l10n.savingsNoteLabel),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l10n.commonCancel),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(l10n.commonSave),
        ),
      ],
    ),
  );

  if (result != true) {
    nameController.dispose();
    targetController.dispose();
    noteController.dispose();
    return;
  }

  final name = nameController.text.trim();
  final targetText = targetController.text.replaceAll(RegExp(r'[^0-9]'), '');
  final target = int.tryParse(targetText) ?? 0;
  final note = noteController.text.trim();

  nameController.dispose();
  targetController.dispose();
  noteController.dispose();

  if (name.isEmpty || target <= 0) {
    return;
  }

  final repo = await ref.read(savingsGoalRepositoryProvider.future);
  await repo.updateGoal(
    goal: goal.goal,
    name: name,
    targetAmount: target,
    note: note.isEmpty ? null : note,
  );
  ref.invalidate(savingsGoalViewsProvider);
}

Future<void> _confirmDeleteGoal(
  BuildContext context,
  WidgetRef ref,
  SavingsGoalView goal,
) async {
  final l10n = AppLocalizations.of(context)!;
  final shouldDelete = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l10n.savingsDeleteTitle),
      content: Text(l10n.savingsDeleteMessage),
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

  final repo = await ref.read(savingsGoalRepositoryProvider.future);
  await repo.deleteGoal(goal.goal.id);
  ref.invalidate(savingsGoalViewsProvider);
}
