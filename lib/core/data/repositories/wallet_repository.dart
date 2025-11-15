import 'package:isar/isar.dart';

import '../../security/crypto_service.dart';
import '../models/wallet.dart';

class WalletRepository {
  WalletRepository(this._isar, this._crypto);

  final Isar _isar;
  final CryptoService _crypto;

  Future<int> addWallet({
    required String name,
    required String currencyCode,
    int initialBalance = 0,
  }) async {
    final wallet = Wallet()
      ..name = name
      ..currencyCode = currencyCode
      ..encryptedInitialBalance = await _crypto.encryptInt(initialBalance);

    return _isar.writeTxn(() => _isar.wallets.put(wallet));
  }

  Future<List<Wallet>> getAll() {
    return _isar.wallets.where().sortByName().findAll();
  }

  Future<int> updateWallet({
    required Wallet wallet,
    required String name,
    required String currencyCode,
    required int initialBalance,
  }) async {
    wallet
      ..name = name
      ..currencyCode = currencyCode
      ..encryptedInitialBalance = await _crypto.encryptInt(initialBalance);
    return _isar.writeTxn(() => _isar.wallets.put(wallet));
  }

  Future<bool> deleteWallet(int id) {
    return _isar.writeTxn(() => _isar.wallets.delete(id));
  }
}
