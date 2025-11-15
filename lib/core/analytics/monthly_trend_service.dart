import 'package:isar/isar.dart';

import '../security/crypto_service.dart';
import 'finance_summary_service.dart';
import 'monthly_summary.dart';

class MonthlyTrendService {
  MonthlyTrendService(this._isar, this._crypto);

  final Isar _isar;
  final CryptoService _crypto;

  Future<List<MonthlySummary>> lastMonths(int count, DateTime from) async {
    final summaries = <MonthlySummary>[];
    final service = FinanceSummaryService(_isar, _crypto);

    var current = DateTime(from.year, from.month);
    for (var i = 0; i < count; i++) {
      final yearMonth = current.year * 100 + current.month;
      summaries.add(await service.buildSummary(yearMonth));
      current = DateTime(current.year, current.month - 1);
    }

    return summaries.reversed.toList();
  }
}
