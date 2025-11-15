import 'package:isar/isar.dart';

part 'wallet.g.dart';

@collection
class Wallet {
  Id id = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  late String name;

  String currencyCode = 'IDR';

  String? encryptedInitialBalance;
}
