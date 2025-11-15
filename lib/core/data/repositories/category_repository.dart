import 'package:isar/isar.dart';

import '../models/category.dart';

class CategoryRepository {
  CategoryRepository(this._isar);

  final Isar _isar;

  Future<int> upsertCategory(Category category) {
    return _isar.writeTxn(() => _isar.categorys.put(category));
  }

  Future<List<Category>> getAll() {
    return _isar.categorys.where().sortByName().findAll();
  }
}
