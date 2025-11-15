class MonthlySummary {
  MonthlySummary({
    required this.yearMonth,
    required this.income,
    required this.expense,
    required this.prevIncome,
    required this.prevExpense,
  });

  final int yearMonth;
  final int income;
  final int expense;
  final int prevIncome;
  final int prevExpense;

  int get net => income - expense;

  double get expenseChangePercent {
    if (prevExpense <= 0) {
      return 0;
    }
    return (expense - prevExpense) / prevExpense * 100;
  }

  double get incomeChangePercent {
    if (prevIncome <= 0) {
      return 0;
    }
    return (income - prevIncome) / prevIncome * 100;
  }
}
