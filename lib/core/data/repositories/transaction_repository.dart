import 'package:isar/isar.dart';

import '../../security/crypto_service.dart';
import '../models/transaction.dart';

class TransactionRepository {
  TransactionRepository(this._isar, this._crypto);

  final Isar _isar;
  final CryptoService _crypto;

  Future<int> addTransaction({
    required TransactionType type,
    required int amount,
    required DateTime date,
    required int walletId,
    int? categoryId,
    int? targetWalletId,
    String? description,
    String? note,
  }) async {
    final encryptedAmount = await _crypto.encryptInt(amount);
    final record = Transaction()
      ..type = type
      ..yearMonth = date.year * 100 + date.month
      ..dateMillis = date.millisecondsSinceEpoch
      ..walletId = walletId
      ..targetWalletId = targetWalletId
      ..categoryId = categoryId
      ..description = description
      ..note = note
      ..encryptedAmount = encryptedAmount;

    return _isar.writeTxn(() => _isar.transactions.put(record));
  }

  Future<List<Transaction>> getTransactionsByMonth(int yearMonth) {
    return _isar.transactions
        .where()
        .yearMonthEqualTo(yearMonth)
        .sortByDateMillisDesc()
        .findAll();
  }

  Future<Transaction?> getById(int id) {
    return _isar.transactions.get(id);
  }

  Future<int> updateTransaction({
    required int id,
    required TransactionType type,
    required int amount,
    required DateTime date,
    required int walletId,
    int? categoryId,
    int? targetWalletId,
    String? description,
    String? note,
  }) async {
    final existing = await _isar.transactions.get(id);
    if (existing == null) {
      return 0;
    }

    existing
      ..type = type
      ..yearMonth = date.year * 100 + date.month
      ..dateMillis = date.millisecondsSinceEpoch
      ..walletId = walletId
      ..targetWalletId = targetWalletId
      ..categoryId = categoryId
      ..description = description
      ..note = note
      ..encryptedAmount = await _crypto.encryptInt(amount);

    return _isar.writeTxn(() => _isar.transactions.put(existing));
  }

  Future<bool> deleteTransaction(int id) {
    return _isar.writeTxn(() => _isar.transactions.delete(id));
  }

  Future<int> addTransfer({
    required int amount,
    required DateTime date,
    required int fromWalletId,
    required int toWalletId,
    String? description,
    String? note,
  }) {
    return addTransaction(
      type: TransactionType.transfer,
      amount: amount,
      date: date,
      walletId: fromWalletId,
      targetWalletId: toWalletId,
      description: description,
      note: note,
    );
  }
}
