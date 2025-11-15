import 'package:isar/isar.dart';

part 'category.g.dart';

enum CategoryType { income, expense }

@collection
class Category {
  Id id = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  late String name;

  @Enumerated(EnumType.ordinal)
  late CategoryType type;

  List<String> keywords = [];
}
