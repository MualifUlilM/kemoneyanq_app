import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
import 'package:kemoneyanq_app/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../app/providers.dart';
import '../../core/data/models/transaction.dart';
import '../../core/data/models/wallet.dart';

class WalletsScreen extends ConsumerWidget {
  const WalletsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final walletsAsync = ref.watch(walletsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.walletsTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.swap_horiz_rounded),
            onPressed: () => context.push('/wallets/transfer'),
          ),
        ],
      ),
      body: walletsAsync.when(
        data: (wallets) {
          if (wallets.isEmpty) {
            return Center(
              child: TextButton.icon(
                onPressed: () => _showAddWallet(context, ref),
                icon: const Icon(Icons.add),
                label: Text(l10n.addWalletFirst),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: wallets.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final wallet = wallets[index];
              return _WalletTile(wallet: wallet);
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(child: Text(l10n.loadFailed)),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddWallet(context, ref),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _WalletTile extends ConsumerWidget {
  const _WalletTile({required this.wallet});

  final Wallet wallet;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final balanceAsync = ref.watch(walletBalanceProvider(wallet));

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    wallet.name,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  onPressed: () => _showWalletMenu(context, ref, wallet),
                  icon: const Icon(Icons.more_vert),
                ),
              ],
            ),
            const SizedBox(height: 6),
            balanceAsync.when(
              data: (balance) {
                final formatter = NumberFormat.currency(
                  locale: 'id_ID',
                  symbol: '${wallet.currencyCode} ',
                );
                return Text(
                  formatter.format(balance),
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                );
              },
              loading: () => Text(l10n.loadingLabel),
              error: (_, _) => Text(l10n.loadFailed),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> _showAddWallet(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context)!;
  final nameController = TextEditingController();
  final currencyController = TextEditingController(text: 'IDR');
  final balanceController = TextEditingController();

  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l10n.walletsTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: nameController,
            decoration: InputDecoration(labelText: l10n.walletNameLabel),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: currencyController,
            decoration: InputDecoration(labelText: l10n.currencyCodeLabel),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: balanceController,
            decoration: InputDecoration(labelText: l10n.initialBalanceLabel),
            keyboardType: TextInputType.number,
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
    currencyController.dispose();
    balanceController.dispose();
    return;
  }

  final name = nameController.text.trim();
  final currency = currencyController.text.trim().toUpperCase();
  final balanceText = balanceController.text.replaceAll(RegExp(r'[^0-9]'), '');

  nameController.dispose();
  currencyController.dispose();
  balanceController.dispose();

  if (name.isEmpty || currency.isEmpty) {
    return;
  }

  final balance = int.tryParse(balanceText) ?? 0;
  final repo = await ref.read(walletRepositoryProvider.future);
  await repo.addWallet(
    name: name,
    currencyCode: currency,
    initialBalance: balance,
  );
  ref.invalidate(walletsProvider);
}

Future<void> _showWalletMenu(
  BuildContext context,
  WidgetRef ref,
  Wallet wallet,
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
    await _showEditWallet(context, ref, wallet);
  } else if (action == 'delete') {
    await _confirmDeleteWallet(context, ref, wallet);
  }
}

Future<void> _showEditWallet(
  BuildContext context,
  WidgetRef ref,
  Wallet wallet,
) async {
  final l10n = AppLocalizations.of(context)!;
  final nameController = TextEditingController(text: wallet.name);
  final currencyController = TextEditingController(text: wallet.currencyCode);
  final balanceController = TextEditingController();
  final crypto = await ref.read(cryptoServiceProvider.future);
  if (wallet.encryptedInitialBalance != null) {
    final initial = await crypto.decryptInt(wallet.encryptedInitialBalance!);
    balanceController.text = initial.toString();
  }
  if (!context.mounted) {
    return;
  }

  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l10n.commonEdit),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: nameController,
            decoration: InputDecoration(labelText: l10n.walletNameLabel),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: currencyController,
            decoration: InputDecoration(labelText: l10n.currencyCodeLabel),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: balanceController,
            decoration: InputDecoration(labelText: l10n.initialBalanceLabel),
            keyboardType: TextInputType.number,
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
    currencyController.dispose();
    balanceController.dispose();
    return;
  }

  final name = nameController.text.trim();
  final currency = currencyController.text.trim().toUpperCase();
  final balanceText = balanceController.text.replaceAll(RegExp(r'[^0-9]'), '');

  nameController.dispose();
  currencyController.dispose();
  balanceController.dispose();

  if (name.isEmpty || currency.isEmpty) {
    return;
  }

  final initial = int.tryParse(balanceText) ?? 0;
  final repo = await ref.read(walletRepositoryProvider.future);
  await repo.updateWallet(
    wallet: wallet,
    name: name,
    currencyCode: currency,
    initialBalance: initial,
  );
  ref.invalidate(walletsProvider);
  ref.invalidate(walletBalanceProvider);
}

Future<void> _confirmDeleteWallet(
  BuildContext context,
  WidgetRef ref,
  Wallet wallet,
) async {
  final isar = await ref.read(isarProvider.future);
  final hasTransactions = await isar.transactions
      .filter()
      .walletIdEqualTo(wallet.id)
      .or()
      .targetWalletIdEqualTo(wallet.id)
      .count();
  if (hasTransactions > 0) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.walletHasTransactions)),
      );
    }
    return;
  }

  if (!context.mounted) {
    return;
  }

  final shouldDelete = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(AppLocalizations.of(context)!.walletDeleteTitle),
      content: Text(
        AppLocalizations.of(context)!.walletDeleteMessage(wallet.name),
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

  final repo = await ref.read(walletRepositoryProvider.future);
  await repo.deleteWallet(wallet.id);
  ref.invalidate(walletsProvider);
}
