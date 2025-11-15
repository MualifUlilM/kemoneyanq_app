import 'package:isar/isar.dart';

import '../data/models/category.dart';
import '../data/models/transaction.dart';
import '../security/crypto_service.dart';

class CategoryBreakdownItem {
  CategoryBreakdownItem({required this.name, required this.amount});

  final String name;
  final int amount;
}

class CategoryBreakdownService {
  CategoryBreakdownService(this._isar, this._crypto);

  final Isar _isar;
  final CryptoService _crypto;

  Future<List<CategoryBreakdownItem>> build(int yearMonth) async {
    final transactions = await _isar.transactions
        .where()
        .yearMonthEqualTo(yearMonth)
        .findAll();
    final categories = await _isar.categorys.where().findAll();
    final categoryMap = {for (final c in categories) c.id: c};

    final totals = <int, int>{};

    for (final tx in transactions) {
      if (tx.type != TransactionType.expense) {
        continue;
      }
      final categoryId = tx.categoryId;
      if (categoryId == null) {
        continue;
      }
      final category = categoryMap[categoryId];
      if (category != null && category.name == 'Tabungan') {
        continue;
      }
      final amount = await _crypto.decryptInt(tx.encryptedAmount);
      totals[categoryId] = (totals[categoryId] ?? 0) + amount;
    }

    final items = <CategoryBreakdownItem>[];
    for (final entry in totals.entries) {
      final category = categoryMap[entry.key];
      if (category == null) {
        continue;
      }
      items.add(CategoryBreakdownItem(name: category.name, amount: entry.value));
    }

    items.sort((a, b) => b.amount.compareTo(a.amount));
    return items;
  }
}
