import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';

import 'models/category.dart';
import 'models/savings_goal.dart';
import 'models/transaction.dart';
import 'models/wallet.dart';

class IsarService {
  Future<Isar> open() async {
    final dir = await getApplicationDocumentsDirectory();
    return Isar.open(
      [
        TransactionSchema,
        CategorySchema,
        WalletSchema,
        SavingsGoalSchema,
      ],
      directory: dir.path,
    );
  }
}
