import 'package:isar/isar.dart';

import '../data/models/category.dart';
import '../data/models/savings_goal.dart';
import '../data/models/transaction.dart';
import '../security/crypto_service.dart';
import 'monthly_summary.dart';

class RecommendationService {
  RecommendationService(this._isar, this._crypto);

  final Isar _isar;
  final CryptoService _crypto;

  Future<List<String>> buildRecommendations(
    int yearMonth,
    MonthlySummary summary,
  ) async {
    final recommendations = <String>[];

    final topCategory = await _topExpenseCategory(yearMonth);
    final goal = await _pickGoal();

    if (topCategory != null && goal != null) {
      recommendations.add(
        'Yuk kurangi ${topCategory.name} supaya target ${goal.name} lebih cepat tercapai.',
      );
    } else if (topCategory != null) {
      recommendations.add(
        'Pengeluaran terbesar ada di ${topCategory.name}. Coba kurangi sedikit ya.',
      );
    }

    if (summary.expenseChangePercent >= 15) {
      final percent = summary.expenseChangePercent.toStringAsFixed(0);
      recommendations.add(
        'Pengeluaran naik $percent% dibanding bulan lalu. Cek kategori utama untuk penghematan.',
      );
    }

    if (summary.incomeChangePercent <= -10) {
      final percent = summary.incomeChangePercent.abs().toStringAsFixed(0);
      recommendations.add(
        'Pemasukan turun $percent% dibanding bulan lalu. Pertimbangkan menahan pengeluaran besar.',
      );
    }

    if (recommendations.isEmpty) {
      recommendations.add(
        'Transaksimu stabil. Pertahankan konsistensi mencatat keuangan ya.',
      );
    }

    return recommendations;
  }

  Future<Category?> _topExpenseCategory(int yearMonth) async {
    final transactions = await _isar.transactions
        .where()
        .yearMonthEqualTo(yearMonth)
        .findAll();

    final totals = <int, int>{};

    final categories = await _isar.categorys.where().findAll();
    final categoryMap = {for (final category in categories) category.id: category};

    for (final tx in transactions) {
      if (tx.type != TransactionType.expense) {
        continue;
      }
      final amount = await _crypto.decryptInt(tx.encryptedAmount);
      final categoryId = tx.categoryId;
      if (categoryId == null) {
        continue;
      }
      final category = categoryMap[categoryId];
      if (category != null && category.name == 'Tabungan') {
        continue;
      }
      totals[categoryId] = (totals[categoryId] ?? 0) + amount;
    }

    if (totals.isEmpty) {
      return null;
    }

    final topEntry = totals.entries.reduce(
      (a, b) => a.value >= b.value ? a : b,
    );

    return _isar.categorys.get(topEntry.key);
  }

  Future<SavingsGoal?> _pickGoal() async {
    final goals = await _isar.savingsGoals.where().findAll();
    if (goals.isEmpty) {
      return null;
    }

    SavingsGoal? bestGoal;
    int? bestRemaining;

    for (final goal in goals) {
      final remaining = await _remaining(goal);
      if (remaining <= 0) {
        continue;
      }
      if (bestRemaining == null || remaining < bestRemaining) {
        bestRemaining = remaining;
        bestGoal = goal;
      }
    }

    return bestGoal;
  }

  Future<int> _remaining(SavingsGoal goal) async {
    final target = goal.encryptedTargetAmount;
    final current = goal.encryptedCurrentAmount;
    if (target == null || current == null) {
      return 0;
    }

    final targetAmount = await _crypto.decryptInt(target);
    final currentAmount = await _crypto.decryptInt(current);
    return targetAmount - currentAmount;
  }
}
