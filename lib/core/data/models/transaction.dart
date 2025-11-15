import 'package:isar/isar.dart';

part 'transaction.g.dart';

enum TransactionType { income, expense, transfer }

@collection
class Transaction {
  Id id = Isar.autoIncrement;

  @Enumerated(EnumType.ordinal)
  late TransactionType type;

  @Index()
  late int yearMonth;

  @Index()
  late int dateMillis;

  @Index()
  late int walletId;

  @Index()
  int? targetWalletId;

  @Index()
  int? categoryId;

  String? description;
  String? note;

  late String encryptedAmount;
}
