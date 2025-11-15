import 'package:isar/isar.dart';

import '../data/models/transaction.dart';
import '../data/models/wallet.dart';
import '../security/crypto_service.dart';

class WalletBalanceService {
  WalletBalanceService(this._isar, this._crypto);

  final Isar _isar;
  final CryptoService _crypto;

  Future<int> balanceForWallet(Wallet wallet) async {
    var balance = 0;
    if (wallet.encryptedInitialBalance != null) {
      balance = await _crypto.decryptInt(wallet.encryptedInitialBalance!);
    }

    final sourceTxs = await _isar.transactions
        .where()
        .walletIdEqualTo(wallet.id)
        .findAll();

    for (final tx in sourceTxs) {
      final amount = await _crypto.decryptInt(tx.encryptedAmount);
      if (tx.type == TransactionType.income) {
        balance += amount;
      } else if (tx.type == TransactionType.expense) {
        balance -= amount;
      } else if (tx.type == TransactionType.transfer) {
        balance -= amount;
      }
    }

    final targetTxs = await _isar.transactions
        .where()
        .targetWalletIdEqualTo(wallet.id)
        .findAll();

    for (final tx in targetTxs) {
      if (tx.type != TransactionType.transfer) {
        continue;
      }
      final amount = await _crypto.decryptInt(tx.encryptedAmount);
      balance += amount;
    }

    return balance;
  }
}
