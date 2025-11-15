import 'package:isar/isar.dart';

import 'models/category.dart';

class DefaultCategories {
  static Future<void> seed(Isar isar) async {
    final count = await isar.categorys.count();
    if (count > 0) {
      final existing = await isar.categorys
          .filter()
          .nameEqualTo('Tabungan')
          .findFirst();
      if (existing == null) {
        final tabungan = _expense('Tabungan', ['tabungan', 'menabung', 'saving']);
        await isar.writeTxn(() => isar.categorys.put(tabungan));
      }
      return;
    }

    final categories = <Category>[
      _expense('Makan', ['makan', 'sarapan', 'lunch', 'dinner', 'warung']),
      _expense('Jajan', ['jajan', 'snack', 'kopi', 'cafe', 'boba']),
      _expense('Transport', ['transport', 'ojek', 'grab', 'gojek', 'bensin']),
      _expense('Tagihan', ['tagihan', 'listrik', 'air', 'internet', 'pulsa']),
      _expense('Belanja', ['belanja', 'market', 'mall', 'tokopedia', 'shopee']),
      _expense('Kesehatan', ['obat', 'dokter', 'rs', 'rumah sakit']),
      _expense('Hiburan', ['hiburan', 'movie', 'bioskop', 'game']),
      _expense('Pendidikan', ['kursus', 'sekolah', 'kuliah', 'buku']),
      _expense('Rumah', ['rumah', 'perabot', 'sewa', 'kontrakan']),
      _expense('Tabungan', ['tabungan', 'menabung', 'saving']),
      _expense('Lainnya', ['lainnya']),
      _income('Gaji', ['gaji', 'salary', 'payroll']),
      _income('Bonus', ['bonus', 'thr', 'insentif']),
      _income('Freelance', ['freelance', 'project', 'fee']),
      _income('Investasi', ['investasi', 'dividen', 'bunga']),
      _income('Lainnya', ['lainnya']),
    ];

    await isar.writeTxn(() => isar.categorys.putAll(categories));
  }

  static Category _expense(String name, List<String> keywords) {
    return Category()
      ..name = name
      ..type = CategoryType.expense
      ..keywords = keywords;
  }

  static Category _income(String name, List<String> keywords) {
    return Category()
      ..name = name
      ..type = CategoryType.income
      ..keywords = keywords;
  }
}
