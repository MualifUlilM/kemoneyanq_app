import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
import 'package:kemoneyanq_app/l10n/app_localizations.dart';

import '../../app/providers.dart';
import '../../core/data/models/category.dart';
import '../../core/data/models/transaction.dart';

class CategoriesScreen extends ConsumerWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final categoriesAsync = ref.watch(categoriesProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.categoriesTitle),
      ),
      body: categoriesAsync.when(
        data: (categories) {
          if (categories.isEmpty) {
            return Center(
              child: TextButton.icon(
                onPressed: () => _showAddCategory(context, ref),
                icon: const Icon(Icons.add),
                label: Text(l10n.categoriesEmpty),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: categories.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final category = categories[index];
              return _CategoryTile(category: category);
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) =>
            Center(child: Text(AppLocalizations.of(context)!.loadFailed)),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddCategory(context, ref),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _CategoryTile extends ConsumerWidget {
  const _CategoryTile({required this.category});

  final Category category;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return Card(
      child: ListTile(
        title: Text(category.name),
        subtitle: Text(
          category.type == CategoryType.expense
              ? l10n.categoryTypeExpense
              : l10n.categoryTypeIncome,
        ),
        trailing: IconButton(
          icon: const Icon(Icons.more_vert),
          onPressed: () => _showCategoryMenu(context, ref, category),
        ),
      ),
    );
  }
}

Future<void> _showAddCategory(BuildContext context, WidgetRef ref) async {
  await _showCategoryForm(context, ref);
}

Future<void> _showCategoryMenu(
  BuildContext context,
  WidgetRef ref,
  Category category,
) async {
  final action = await showModalBottomSheet<String>(
    context: context,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.edit),
            title: Text(AppLocalizations.of(context)!.commonEdit),
            onTap: () => Navigator.pop(context, 'edit'),
          ),
          ListTile(
            leading: const Icon(Icons.delete_outline),
            title: Text(AppLocalizations.of(context)!.commonDelete),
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
    await _showCategoryForm(context, ref, category: category);
  } else if (action == 'delete') {
    await _confirmDeleteCategory(context, ref, category);
  }
}

Future<void> _showCategoryForm(
  BuildContext context,
  WidgetRef ref, {
  Category? category,
}) async {
  final nameController = TextEditingController(text: category?.name ?? '');
  final keywordController = TextEditingController(
    text: category?.keywords.join(', ') ?? '',
  );
  CategoryType type = category?.type ?? CategoryType.expense;

  final result = await showDialog<bool>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        title: Text(
          category == null
              ? AppLocalizations.of(context)!.categoriesTitle
              : AppLocalizations.of(context)!.commonEdit,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context)!.nameLabel,
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<CategoryType>(
              initialValue: type,
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context)!.typeLabel,
              ),
              items: [
                DropdownMenuItem(
                  value: CategoryType.expense,
                  child: Text(AppLocalizations.of(context)!.categoryTypeExpense),
                ),
                DropdownMenuItem(
                  value: CategoryType.income,
                  child: Text(AppLocalizations.of(context)!.categoryTypeIncome),
                ),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() => type = value);
                }
              },
            ),
            const SizedBox(height: 12),
            TextField(
              controller: keywordController,
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context)!.keywordLabel,
              ),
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
            child: Text(AppLocalizations.of(context)!.commonSave),
          ),
        ],
      ),
    ),
  );

  if (result != true) {
    nameController.dispose();
    keywordController.dispose();
    return;
  }

  final name = nameController.text.trim();
  final keywords = keywordController.text
      .split(',')
      .map((item) => item.trim())
      .where((item) => item.isNotEmpty)
      .toList();

  nameController.dispose();
  keywordController.dispose();

  if (name.isEmpty) {
    return;
  }

  final repo = await ref.read(categoryRepositoryProvider.future);
  final value = category ?? Category();
  value
    ..name = name
    ..type = type
    ..keywords = keywords;
  await repo.upsertCategory(value);
  ref.invalidate(categoriesProvider);
}

Future<void> _confirmDeleteCategory(
  BuildContext context,
  WidgetRef ref,
  Category category,
) async {
  final shouldDelete = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(AppLocalizations.of(context)!.deleteCategoryTitle),
      content: Text(
        AppLocalizations.of(context)!.deleteCategoryMessage(category.name),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(AppLocalizations.of(context)!.commonCancel),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(AppLocalizations.of(context)!.commonDelete),
        ),
      ],
    ),
  );

  if (shouldDelete != true) {
    return;
  }

  final isar = await ref.read(isarProvider.future);
  await isar.writeTxn(() async {
    final transactions = await isar.transactions
        .filter()
        .categoryIdEqualTo(category.id)
        .findAll();
    for (final tx in transactions) {
      tx.categoryId = null;
    }
    await isar.transactions.putAll(transactions);
    await isar.categorys.delete(category.id);
  });
  ref.invalidate(categoriesProvider);
  ref.invalidate(transactionsByMonthProvider);
  ref.invalidate(monthlySummaryProvider);
  ref.invalidate(recommendationsProvider);
  ref.invalidate(categoryBreakdownProvider);
  ref.invalidate(monthlyTrendProvider);
}
