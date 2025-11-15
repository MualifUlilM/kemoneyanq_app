import 'package:isar/isar.dart';

import '../data/models/category.dart';
import '../data/models/transaction.dart';
import '../security/crypto_service.dart';
import 'monthly_summary.dart';

class FinanceSummaryService {
  FinanceSummaryService(this._isar, this._crypto);

  final Isar _isar;
  final CryptoService _crypto;

  Future<MonthlySummary> buildSummary(int yearMonth) async {
    final previous = _previousYearMonth(yearMonth);

    final currentTransactions = await _isar.transactions
        .where()
        .yearMonthEqualTo(yearMonth)
        .findAll();

    final previousTransactions = await _isar.transactions
        .where()
        .yearMonthEqualTo(previous)
        .findAll();

    final currentTotals = await _sumByType(currentTransactions);
    final previousTotals = await _sumByType(previousTransactions);

    return MonthlySummary(
      yearMonth: yearMonth,
      income: currentTotals.income,
      expense: currentTotals.expense,
      prevIncome: previousTotals.income,
      prevExpense: previousTotals.expense,
    );
  }

  Future<_Totals> _sumByType(List<Transaction> transactions) async {
    var income = 0;
    var expense = 0;
    final categories = await _isar.categorys.where().findAll();
    final categoryMap = {
      for (final category in categories) category.id: category,
    };

    for (final tx in transactions) {
      if (tx.type == TransactionType.transfer) {
        continue;
      }
      if (tx.type == TransactionType.expense) {
        final category = tx.categoryId == null
            ? null
            : categoryMap[tx.categoryId];
        if (category != null && category.name == 'Tabungan') {
          continue;
        }
      }
      final amount = await _crypto.decryptInt(tx.encryptedAmount);
      if (tx.type == TransactionType.income) {
        income += amount;
      } else {
        expense += amount;
      }
    }

    return _Totals(income: income, expense: expense);
  }

  int _previousYearMonth(int yearMonth) {
    final year = yearMonth ~/ 100;
    final month = yearMonth % 100;
    if (month == 1) {
      return (year - 1) * 100 + 12;
    }
    return year * 100 + (month - 1);
  }
}

class _Totals {
  const _Totals({required this.income, required this.expense});

  final int income;
  final int expense;
}
