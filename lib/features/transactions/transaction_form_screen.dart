import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kemoneyanq_app/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../app/providers.dart';
import '../../core/data/default_categories.dart';
import '../../core/data/models/category.dart';
import '../../core/data/models/transaction.dart';
import '../../core/data/models/wallet.dart';
import '../../core/logic/category_matcher.dart';

class TransactionFormScreen extends ConsumerStatefulWidget {
  const TransactionFormScreen({super.key, this.transactionId});

  final int? transactionId;

  @override
  ConsumerState<TransactionFormScreen> createState() =>
      _TransactionFormScreenState();
}

class _TransactionFormScreenState extends ConsumerState<TransactionFormScreen> {
  final _descriptionController = TextEditingController();
  final _amountController = TextEditingController();

  TransactionType _type = TransactionType.expense;
  Category? _selectedCategory;
  Wallet? _selectedWallet;
  DateTime _selectedDate = DateTime.now();
  bool _manualCategorySelection = false;
  bool _isSaving = false;
  int? _initialCategoryId;
  int? _initialWalletId;
  bool _loadedExisting = false;
  bool get _isEditing => widget.transactionId != null;

  @override
  void initState() {
    super.initState();
    _descriptionController.addListener(_handleDescriptionChange);
    _seedDefaults();
    if (widget.transactionId != null) {
      _loadExisting();
    }
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _seedDefaults() async {
    final isar = await ref.read(isarProvider.future);
    await DefaultCategories.seed(isar);
    ref.invalidate(categoriesProvider);
  }

  Future<void> _loadExisting() async {
    final repo = await ref.read(transactionRepositoryProvider.future);
    final tx = await repo.getById(widget.transactionId!);
    if (tx == null) {
      return;
    }
    if (tx.type == TransactionType.transfer) {
      if (mounted) {
        _showSnackBar('Transfer tidak bisa diedit dari sini.');
        Future.microtask(() => Navigator.of(context).maybePop());
      }
      return;
    }

    final crypto = await ref.read(cryptoServiceProvider.future);
    final amount = await crypto.decryptInt(tx.encryptedAmount);
    if (!mounted) {
      return;
    }
    setState(() {
      _type = tx.type;
      _selectedDate = DateTime.fromMillisecondsSinceEpoch(tx.dateMillis);
      _descriptionController.text = tx.description ?? '';
      _amountController.text = amount.toString();
      _initialCategoryId = tx.categoryId;
      _initialWalletId = tx.walletId;
      _manualCategorySelection = true;
      _loadedExisting = true;
    });
  }

  void _handleDescriptionChange() {
    if (_manualCategorySelection) {
      return;
    }
    final categories = ref.read(categoriesProvider).value;
    if (categories == null || categories.isEmpty) {
      return;
    }
    _applySuggestion(categories);
  }

  void _applySuggestion(List<Category> categories) {
    if (_manualCategorySelection) {
      return;
    }
    final eligible = categories
        .where((category) => category.type == _categoryType)
        .toList();

    final suggestion = CategoryMatcher.match(
      _descriptionController.text,
      eligible,
    );

    if (suggestion == null || suggestion.id == _selectedCategory?.id) {
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _selectedCategory = suggestion;
      });
    });
  }

  void _applyInitialCategory(List<Category> categories) {
    if (_selectedCategory != null || _initialCategoryId == null) {
      return;
    }
    Category? match;
    for (final category in categories) {
      if (category.id == _initialCategoryId) {
        match = category;
        break;
      }
    }
    if (match == null) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        setState(() => _selectedCategory = match);
      }
    });
  }

  void _applyInitialWallet(List<Wallet> wallets) {
    if (_selectedWallet != null || _initialWalletId == null) {
      return;
    }
    Wallet? match;
    for (final wallet in wallets) {
      if (wallet.id == _initialWalletId) {
        match = wallet;
        break;
      }
    }
    if (match == null) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        setState(() => _selectedWallet = match);
      }
    });
  }

  CategoryType get _categoryType => _type == TransactionType.income
      ? CategoryType.income
      : CategoryType.expense;

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _createDefaultWallet() async {
    final repo = await ref.read(walletRepositoryProvider.future);
    await repo.addWallet(
      name: 'Dompet Utama',
      currencyCode: 'IDR',
      initialBalance: 0,
    );
    ref.invalidate(walletsProvider);
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context)!;
    if (_selectedWallet == null) {
      _showSnackBar(l10n.selectWalletFirst);
      return;
    }

    final amountText = _amountController.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (amountText.isEmpty) {
      _showSnackBar(l10n.amountRequired);
      return;
    }

    final amount = int.tryParse(amountText);
    if (amount == null || amount <= 0) {
      _showSnackBar(l10n.amountInvalid);
      return;
    }

    setState(() => _isSaving = true);
    try {
      final repo = await ref.read(transactionRepositoryProvider.future);
      if (_isEditing) {
        await repo.updateTransaction(
          id: widget.transactionId!,
          type: _type,
          amount: amount,
          date: _selectedDate,
          walletId: _selectedWallet!.id,
          categoryId: _selectedCategory?.id,
          description: _descriptionController.text.trim(),
        );
      } else {
        await repo.addTransaction(
          type: _type,
          amount: amount,
          date: _selectedDate,
          walletId: _selectedWallet!.id,
          categoryId: _selectedCategory?.id,
          description: _descriptionController.text.trim(),
        );
      }
      ref.invalidate(transactionsByMonthProvider);
      ref.invalidate(walletBalanceProvider);
      ref.invalidate(monthlySummaryProvider);
      ref.invalidate(recommendationsProvider);
      ref.invalidate(categoryBreakdownProvider);
      ref.invalidate(monthlyTrendProvider);
      if (!mounted) {
        return;
      }
      context.pop();
    } catch (_) {
      if (mounted) {
        _showSnackBar(l10n.saveFailed);
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final dateLabel = DateFormat('dd MMM yyyy', 'id_ID').format(_selectedDate);
    final categoriesAsync = ref.watch(categoriesProvider);
    final walletsAsync = ref.watch(walletsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? l10n.editTransactionTitle : l10n.addTransactionTitle),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          SegmentedButton<TransactionType>(
            segments: [
              ButtonSegment(
                value: TransactionType.expense,
                label: Text(l10n.filterExpense),
                icon: const Icon(Icons.arrow_downward_rounded),
              ),
              ButtonSegment(
                value: TransactionType.income,
                label: Text(l10n.filterIncome),
                icon: const Icon(Icons.arrow_upward_rounded),
              ),
            ],
            selected: {_type},
            onSelectionChanged: (value) {
              setState(() {
                _type = value.first;
                _manualCategorySelection = false;
                _selectedCategory = null;
                _loadedExisting = false;
                _initialCategoryId = null;
              });
            },
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _descriptionController,
            decoration: InputDecoration(
              labelText: l10n.descriptionLabel,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _amountController,
            decoration: InputDecoration(
              labelText: l10n.amountLabel,
            ),
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 16),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.dateLabel),
            subtitle: Text(dateLabel),
            trailing: const Icon(Icons.calendar_today_rounded),
            onTap: _pickDate,
          ),
          const SizedBox(height: 16),
          categoriesAsync.when(
            data: (categories) {
              if (_loadedExisting) {
                _applyInitialCategory(categories);
              } else {
                _applySuggestion(categories);
              }
              final filtered = categories
                  .where((category) => category.type == _categoryType)
                  .toList();

              return DropdownButtonFormField<Category>(
                initialValue: _selectedCategory,
                decoration: InputDecoration(
                  labelText: l10n.categoryLabel,
                ),
                items: filtered
                    .map(
                      (category) => DropdownMenuItem<Category>(
                        value: category,
                        child: Text(category.name),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    _manualCategorySelection = true;
                    _selectedCategory = value;
                  });
                },
              );
            },
            loading: () => const SizedBox(
              height: 56,
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (_, _) => Text(l10n.loadCategoryFailed),
          ),
          const SizedBox(height: 16),
          walletsAsync.when(
            data: (wallets) {
              if (wallets.isEmpty) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.noWallets),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: _createDefaultWallet,
                      icon: const Icon(Icons.account_balance_wallet_outlined),
                      label: Text(l10n.createMainWallet),
                    ),
                  ],
                );
              }

              if (_loadedExisting) {
                _applyInitialWallet(wallets);
              } else {
                _selectedWallet ??= wallets.first;
              }
              return DropdownButtonFormField<Wallet>(
                initialValue: _selectedWallet,
                decoration: InputDecoration(
                  labelText: l10n.walletLabel,
                ),
                items: wallets
                    .map(
                      (wallet) => DropdownMenuItem<Wallet>(
                        value: wallet,
                        child: Text(wallet.name),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  setState(() => _selectedWallet = value);
                },
              );
            },
            loading: () => const SizedBox(
              height: 56,
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (_, _) => Text(l10n.loadWalletFailed),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isSaving ? null : _save,
              child: _isSaving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(_isEditing ? l10n.updateLabel : l10n.saveLabel),
            ),
          ),
        ],
      ),
    );
  }
}
