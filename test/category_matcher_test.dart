import 'package:flutter_test/flutter_test.dart';

import 'package:kemoneyanq_app/core/data/models/category.dart';
import 'package:kemoneyanq_app/core/logic/category_matcher.dart';

void main() {
  test('CategoryMatcher matches keyword by description', () {
    final food = Category()
      ..name = 'Makan'
      ..type = CategoryType.expense
      ..keywords = ['makan', 'warung'];
    final transport = Category()
      ..name = 'Transport'
      ..type = CategoryType.expense
      ..keywords = ['ojek', 'bensin'];

    final result = CategoryMatcher.match(
      'Makan siang di warung',
      [food, transport],
    );

    expect(result?.name, 'Makan');
  });
}
