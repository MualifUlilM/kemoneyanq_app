import 'package:isar/isar.dart';

part 'savings_goal.g.dart';

@collection
class SavingsGoal {
  Id id = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  late String name;

  String? encryptedTargetAmount;
  String? encryptedCurrentAmount;

  int? deadlineMillis;
  int? walletId;

  String? note;
}
