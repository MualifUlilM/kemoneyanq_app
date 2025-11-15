import '../data/models/savings_goal.dart';
import '../security/crypto_service.dart';

class SavingsGoalView {
  SavingsGoalView({
    required this.goal,
    required this.targetAmount,
    required this.currentAmount,
  });

  final SavingsGoal goal;
  final int targetAmount;
  final int currentAmount;

  int get remaining => targetAmount - currentAmount;

  double get progress {
    if (targetAmount <= 0) {
      return 0;
    }
    return currentAmount / targetAmount;
  }
}

class SavingsGoalMapper {
  SavingsGoalMapper(this._crypto);

  final CryptoService _crypto;

  Future<SavingsGoalView> map(SavingsGoal goal) async {
    final target = goal.encryptedTargetAmount;
    final current = goal.encryptedCurrentAmount;
    final targetAmount =
        target == null ? 0 : await _crypto.decryptInt(target);
    final currentAmount =
        current == null ? 0 : await _crypto.decryptInt(current);

    return SavingsGoalView(
      goal: goal,
      targetAmount: targetAmount,
      currentAmount: currentAmount,
    );
  }
}
