import 'dart:convert';
import 'dart:io';

import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';

import '../data/models/category.dart';
import '../data/models/savings_goal.dart';
import '../data/models/transaction.dart';
import '../data/models/wallet.dart';
import 'crypto_service.dart';

class BackupService {
  BackupService(this._isar, this._crypto);

  final Isar _isar;
  final CryptoService _crypto;

  Future<File> exportEncrypted({String? filename}) async {
    final data = await _collectPlainData();
    final jsonString = jsonEncode(data);
    final encrypted = await _crypto.encryptString(jsonString);

    final dir = await getApplicationDocumentsDirectory();
    final name = filename ??
        'kemoneyanq_backup_${DateTime.now().millisecondsSinceEpoch}.enc';
    final file = File('${dir.path}/$name');
    return file.writeAsString(encrypted);
  }

  Future<File> exportToFile(File file) async {
    final data = await _collectPlainData();
    final jsonString = jsonEncode(data);
    final encrypted = await _crypto.encryptString(jsonString);
    return file.writeAsString(encrypted);
  }

  Future<void> restoreFromEncrypted({required String filename}) async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/$filename');
    if (!await file.exists()) {
      throw StateError('File backup tidak ditemukan.');
    }
    final encrypted = await file.readAsString();
    await _restoreFromEncryptedString(encrypted);
  }

  Future<void> restoreFromFile(File file) async {
    if (!await file.exists()) {
      throw StateError('File backup tidak ditemukan.');
    }
    final encrypted = await file.readAsString();
    await _restoreFromEncryptedString(encrypted);
  }

  Future<void> _restoreFromEncryptedString(String encrypted) async {
    final jsonString = await _crypto.decryptString(encrypted);
    final data = jsonDecode(jsonString) as Map<String, dynamic>;

    await _isar.writeTxn(() async {
      await _isar.transactions.clear();
      await _isar.categorys.clear();
      await _isar.wallets.clear();
      await _isar.savingsGoals.clear();

      await _isar.categorys.putAll(
        _decodeList<Category>(data['categories'], _decodeCategory),
      );
      await _isar.wallets.putAll(
        _decodeList<Wallet>(data['wallets'], _decodeWallet),
      );
      await _isar.transactions.putAll(
        _decodeList<Transaction>(data['transactions'], _decodeTransaction),
      );
      await _isar.savingsGoals.putAll(
        _decodeList<SavingsGoal>(data['savingsGoals'], _decodeSavingsGoal),
      );
    });
  }

  Future<Map<String, dynamic>> _collectPlainData() async {
    final categories = await _isar.categorys.where().findAll();
    final wallets = await _isar.wallets.where().findAll();
    final transactions = await _isar.transactions.where().findAll();
    final goals = await _isar.savingsGoals.where().findAll();

    return {
      'categories': categories.map(_encodeCategory).toList(),
      'wallets': wallets.map(_encodeWallet).toList(),
      'transactions': transactions.map(_encodeTransaction).toList(),
      'savingsGoals': goals.map(_encodeSavingsGoal).toList(),
    };
  }

  Map<String, dynamic> _encodeCategory(Category category) {
    return {
      'id': category.id,
      'name': category.name,
      'type': category.type.index,
      'keywords': category.keywords,
    };
  }

  Category _decodeCategory(Map<String, dynamic> data) {
    return Category()
      ..id = data['id'] as int
      ..name = data['name'] as String
      ..type = CategoryType.values[data['type'] as int]
      ..keywords = List<String>.from(data['keywords'] as List<dynamic>);
  }

  Map<String, dynamic> _encodeWallet(Wallet wallet) {
    return {
      'id': wallet.id,
      'name': wallet.name,
      'currencyCode': wallet.currencyCode,
      'encryptedInitialBalance': wallet.encryptedInitialBalance,
    };
  }

  Wallet _decodeWallet(Map<String, dynamic> data) {
    return Wallet()
      ..id = data['id'] as int
      ..name = data['name'] as String
      ..currencyCode = data['currencyCode'] as String
      ..encryptedInitialBalance = data['encryptedInitialBalance'] as String?;
  }

  Map<String, dynamic> _encodeTransaction(Transaction tx) {
    return {
      'id': tx.id,
      'type': tx.type.index,
      'yearMonth': tx.yearMonth,
      'dateMillis': tx.dateMillis,
      'walletId': tx.walletId,
      'targetWalletId': tx.targetWalletId,
      'categoryId': tx.categoryId,
      'description': tx.description,
      'note': tx.note,
      'encryptedAmount': tx.encryptedAmount,
    };
  }

  Transaction _decodeTransaction(Map<String, dynamic> data) {
    return Transaction()
      ..id = data['id'] as int
      ..type = TransactionType.values[data['type'] as int]
      ..yearMonth = data['yearMonth'] as int
      ..dateMillis = data['dateMillis'] as int
      ..walletId = data['walletId'] as int
      ..targetWalletId = data['targetWalletId'] as int?
      ..categoryId = data['categoryId'] as int?
      ..description = data['description'] as String?
      ..note = data['note'] as String?
      ..encryptedAmount = data['encryptedAmount'] as String;
  }

  Map<String, dynamic> _encodeSavingsGoal(SavingsGoal goal) {
    return {
      'id': goal.id,
      'name': goal.name,
      'encryptedTargetAmount': goal.encryptedTargetAmount,
      'encryptedCurrentAmount': goal.encryptedCurrentAmount,
      'deadlineMillis': goal.deadlineMillis,
      'walletId': goal.walletId,
      'note': goal.note,
    };
  }

  SavingsGoal _decodeSavingsGoal(Map<String, dynamic> data) {
    return SavingsGoal()
      ..id = data['id'] as int
      ..name = data['name'] as String
      ..encryptedTargetAmount = data['encryptedTargetAmount'] as String?
      ..encryptedCurrentAmount = data['encryptedCurrentAmount'] as String?
      ..deadlineMillis = data['deadlineMillis'] as int?
      ..walletId = data['walletId'] as int?
      ..note = data['note'] as String?;
  }

  List<T> _decodeList<T>(
    dynamic source,
    T Function(Map<String, dynamic>) mapper,
  ) {
    if (source is! List) {
      return [];
    }
    return source
        .map((item) => mapper(Map<String, dynamic>.from(item as Map)))
        .toList();
  }
}
