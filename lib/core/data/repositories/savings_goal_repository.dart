import 'package:isar/isar.dart';

import '../../security/crypto_service.dart';
import '../models/savings_goal.dart';

class SavingsGoalRepository {
  SavingsGoalRepository(this._isar, this._crypto);

  final Isar _isar;
  final CryptoService _crypto;

  Future<int> addGoal({
    required String name,
    required int targetAmount,
    int currentAmount = 0,
    int? deadlineMillis,
    int? walletId,
    String? note,
  }) async {
    final goal = SavingsGoal()
      ..name = name
      ..encryptedTargetAmount = await _crypto.encryptInt(targetAmount)
      ..encryptedCurrentAmount = await _crypto.encryptInt(currentAmount)
      ..deadlineMillis = deadlineMillis
      ..walletId = walletId
      ..note = note;

    return _isar.writeTxn(() => _isar.savingsGoals.put(goal));
  }

  Future<List<SavingsGoal>> getAll() {
    return _isar.savingsGoals.where().sortByName().findAll();
  }

  Future<int> updateGoal({
    required SavingsGoal goal,
    required String name,
    required int targetAmount,
    String? note,
  }) async {
    goal
      ..name = name
      ..encryptedTargetAmount = await _crypto.encryptInt(targetAmount)
      ..note = note;
    return _isar.writeTxn(() => _isar.savingsGoals.put(goal));
  }

  Future<bool> deleteGoal(int id) {
    return _isar.writeTxn(() => _isar.savingsGoals.delete(id));
  }

  Future<void> addDeposit({
    required SavingsGoal goal,
    required int amount,
  }) async {
    final currentEncrypted = goal.encryptedCurrentAmount;
    final current = currentEncrypted == null
        ? 0
        : await _crypto.decryptInt(currentEncrypted);
    final nextValue = current + amount;
    goal.encryptedCurrentAmount = await _crypto.encryptInt(nextValue);
    await _isar.writeTxn(() => _isar.savingsGoals.put(goal));
  }
}
