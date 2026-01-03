import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kemoneyanq_app/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../app/providers.dart';
import '../../core/data/models/transaction.dart';
import '../../core/data/models/wallet.dart';

class TransferScreen extends ConsumerStatefulWidget {
  const TransferScreen({super.key, this.transactionId});

  final int? transactionId;

  @override
  ConsumerState<TransferScreen> createState() => _TransferScreenState();
}

class _TransferScreenState extends ConsumerState<TransferScreen> {
  Wallet? _fromWallet;
  Wallet? _toWallet;
  final _amountController = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  bool _isSaving = false;

  bool get _isEditing => widget.transactionId != null;

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    if (widget.transactionId != null) {
      _loadExisting();
    }
  }

  Future<void> _loadExisting() async {
    final repo = await ref.read(transactionRepositoryProvider.future);
    final tx = await repo.getById(widget.transactionId!);
    if (tx == null || tx.type != TransactionType.transfer) {
      return;
    }
    final wallets = await ref.read(walletsProvider.future);
    final crypto = await ref.read(cryptoServiceProvider.future);
    final amount = await crypto.decryptInt(tx.encryptedAmount);
    if (!mounted) {
      return;
    }
    setState(() {
      _selectedDate = DateTime.fromMillisecondsSinceEpoch(tx.dateMillis);
      _amountController.text = amount.toString();
      _fromWallet = _findWallet(wallets, tx.walletId);
      _toWallet = _findWallet(wallets, tx.targetWalletId);
    });
  }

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

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context)!;
    if (_fromWallet == null || _toWallet == null) {
      _showSnackBar(l10n.selectWalletFirst);
      return;
    }
    if (_fromWallet!.id == _toWallet!.id) {
      _showSnackBar(l10n.walletsMustDiffer);
      return;
    }

    final amountText = _amountController.text.replaceAll(RegExp(r'[^0-9]'), '');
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
          type: TransactionType.transfer,
          amount: amount,
          date: _selectedDate,
          walletId: _fromWallet!.id,
          targetWalletId: _toWallet!.id,
        );
      } else {
        await repo.addTransfer(
          amount: amount,
          date: _selectedDate,
          fromWalletId: _fromWallet!.id,
          toWalletId: _toWallet!.id,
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

  Wallet? _findWallet(List<Wallet> wallets, int? id) {
    if (id == null) {
      return null;
    }
    for (final wallet in wallets) {
      if (wallet.id == id) {
        return wallet;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final dateLabel = DateFormat('dd MMM yyyy', 'id_ID').format(_selectedDate);
    final walletsAsync = ref.watch(walletsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? l10n.editTransferTitle : l10n.transferTitle),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          walletsAsync.when(
            data: (wallets) {
              if (wallets.length < 2) {
                return Text(l10n.needTwoWallets);
              }

              _fromWallet ??= wallets.first;
              _toWallet ??= wallets.last;

              return Column(
                children: [
                  DropdownButtonFormField<Wallet>(
                    initialValue: _fromWallet,
                    decoration: InputDecoration(
                      labelText: l10n.fromWalletLabel,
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
                      setState(() => _fromWallet = value);
                    },
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<Wallet>(
                    initialValue: _toWallet,
                    decoration: InputDecoration(
                      labelText: l10n.toWalletLabel,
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
                      setState(() => _toWallet = value);
                    },
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _amountController,
                    decoration: InputDecoration(
                      labelText: l10n.transferAmountLabel,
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
                          : Text(_isEditing ? l10n.updateLabel : l10n.transferButton),
                    ),
                  ),
                ],
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) => Text(l10n.loadWalletFailed),
          ),
        ],
      ),
    );
  }
}
