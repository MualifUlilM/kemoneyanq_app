import 'package:isar/isar.dart';

import '../data/models/category.dart';
import '../data/models/transaction.dart';
import '../data/models/wallet.dart';
import '../security/crypto_service.dart';

class TransactionView {
  TransactionView({
    required this.id,
    required this.type,
    required this.amount,
    required this.date,
    required this.title,
    required this.subtitle,
    required this.currencyCode,
    required this.walletId,
    required this.targetWalletId,
    required this.description,
    required this.categoryName,
    required this.walletName,
    required this.targetWalletName,
  });

  final int id;
  final TransactionType type;
  final int amount;
  final DateTime date;
  final String title;
  final String subtitle;
  final String currencyCode;
  final int walletId;
  final int? targetWalletId;
  final String? description;
  final String? categoryName;
  final String? walletName;
  final String? targetWalletName;
}

class TransactionMapper {
  TransactionMapper(this._isar, this._crypto);

  final Isar _isar;
  final CryptoService _crypto;

  Future<List<TransactionView>> mapList(List<Transaction> transactions) async {
    final wallets = await _isar.wallets.where().findAll();
    final categories = await _isar.categorys.where().findAll();

    final walletMap = {for (final wallet in wallets) wallet.id: wallet};
    final categoryMap = {for (final category in categories) category.id: category};

    final views = <TransactionView>[];

    for (final tx in transactions) {
      final wallet = walletMap[tx.walletId];
      final targetWallet = tx.targetWalletId == null
          ? null
          : walletMap[tx.targetWalletId];
      final category =
          tx.categoryId == null ? null : categoryMap[tx.categoryId];
      final amount = await _crypto.decryptInt(tx.encryptedAmount);

      final title = _titleFor(tx, category);
      final subtitle = _subtitleFor(tx, category, wallet, targetWallet);
      final currencyCode = wallet?.currencyCode ?? 'IDR';

      views.add(
        TransactionView(
          id: tx.id,
          type: tx.type,
          amount: amount,
          date: DateTime.fromMillisecondsSinceEpoch(tx.dateMillis),
          title: title,
          subtitle: subtitle,
          currencyCode: currencyCode,
          walletId: tx.walletId,
          targetWalletId: tx.targetWalletId,
          description: tx.description,
          categoryName: category?.name,
          walletName: wallet?.name,
          targetWalletName: targetWallet?.name,
        ),
      );
    }

    return views;
  }

  String _titleFor(Transaction tx, Category? category) {
    if (tx.description != null && tx.description!.trim().isNotEmpty) {
      return tx.description!.trim();
    }
    if (tx.type == TransactionType.transfer) {
      return 'Transfer';
    }
    return category?.name ?? 'Transaksi';
  }

  String _subtitleFor(
    Transaction tx,
    Category? category,
    Wallet? wallet,
    Wallet? targetWallet,
  ) {
    if (tx.type == TransactionType.transfer) {
      final fromName = wallet?.name ?? 'Wallet';
      final toName = targetWallet?.name ?? 'Wallet';
      return '$fromName -> $toName';
    }

    final categoryName = category?.name ?? 'Tanpa kategori';
    final walletName = wallet?.name ?? 'Wallet';
    return '$categoryName - $walletName';
  }
}
