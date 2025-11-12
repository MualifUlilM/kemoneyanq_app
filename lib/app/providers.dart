import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:isar/isar.dart';

import '../core/data/isar_service.dart';
import '../core/data/repositories/category_repository.dart';
import '../core/data/repositories/savings_goal_repository.dart';
import '../core/data/repositories/transaction_repository.dart';
import '../core/data/repositories/wallet_repository.dart';
import '../core/analytics/finance_summary_service.dart';
import '../core/analytics/monthly_summary.dart';
import '../core/analytics/recommendation_service.dart';
import '../core/analytics/wallet_balance_service.dart';
import '../core/analytics/category_breakdown_service.dart';
import '../core/analytics/monthly_trend_service.dart';
import '../core/security/crypto_service.dart';
import '../core/security/key_manager.dart';
import '../core/security/backup_service.dart';
import '../core/data/models/category.dart';
import '../core/data/models/savings_goal.dart';
import '../core/data/models/transaction.dart';
import '../core/data/models/wallet.dart';
import '../core/notifications/notification_controller.dart';
import '../core/logic/savings_goal_mapper.dart';
import '../core/logic/transaction_mapper.dart';
import '../core/onboarding/onboarding_service.dart';

export '../core/security/app_lock_controller.dart';
export '../core/notifications/notification_controller.dart';

final onboardingServiceProvider = FutureProvider<OnboardingService>((ref) async {
  const storage = FlutterSecureStorage();
  return OnboardingService(storage);
});

final onboardingStatusProvider = FutureProvider<bool>((ref) async {
  final service = await ref.watch(onboardingServiceProvider.future);
  return service.isComplete();
});

final isarProvider = FutureProvider<Isar>((ref) async {
  final service = IsarService();
  return service.open();
});

final cryptoServiceProvider = FutureProvider<CryptoService>((ref) async {
  const storage = FlutterSecureStorage();
  final manager = KeyManager(storage);
  final key = await manager.getOrCreateKey();
  return CryptoService(key);
});

final transactionRepositoryProvider = FutureProvider<TransactionRepository>(
  (ref) async {
    final isar = await ref.watch(isarProvider.future);
    final crypto = await ref.watch(cryptoServiceProvider.future);
    return TransactionRepository(isar, crypto);
  },
);

final categoryRepositoryProvider = FutureProvider<CategoryRepository>(
  (ref) async {
    final isar = await ref.watch(isarProvider.future);
    return CategoryRepository(isar);
  },
);

final walletRepositoryProvider = FutureProvider<WalletRepository>(
  (ref) async {
    final isar = await ref.watch(isarProvider.future);
    final crypto = await ref.watch(cryptoServiceProvider.future);
    return WalletRepository(isar, crypto);
  },
);

final savingsGoalRepositoryProvider = FutureProvider<SavingsGoalRepository>(
  (ref) async {
    final isar = await ref.watch(isarProvider.future);
    final crypto = await ref.watch(cryptoServiceProvider.future);
    return SavingsGoalRepository(isar, crypto);
  },
);

final backupServiceProvider = FutureProvider<BackupService>((ref) async {
  final isar = await ref.watch(isarProvider.future);
  final crypto = await ref.watch(cryptoServiceProvider.future);
  return BackupService(isar, crypto);
});

final notificationControllerProvider =
    AsyncNotifierProvider<NotificationController, NotificationSettings>(
  NotificationController.new,
);

final savingsGoalViewsProvider = FutureProvider<List<SavingsGoalView>>((ref) async {
  final isar = await ref.watch(isarProvider.future);
  final crypto = await ref.watch(cryptoServiceProvider.future);
  final mapper = SavingsGoalMapper(crypto);
  final goals = await isar.savingsGoals.where().sortByName().findAll();
  final views = <SavingsGoalView>[];
  for (final goal in goals) {
    views.add(await mapper.map(goal));
  }
  return views;
});

final transactionsByMonthProvider =
    FutureProvider.family<List<TransactionView>, int>((ref, yearMonth) async {
  final isar = await ref.watch(isarProvider.future);
  final crypto = await ref.watch(cryptoServiceProvider.future);
  final mapper = TransactionMapper(isar, crypto);
  final transactions = await isar.transactions
      .where()
      .yearMonthEqualTo(yearMonth)
      .sortByDateMillisDesc()
      .findAll();
  return mapper.mapList(transactions);
});

final transactionDetailProvider =
    FutureProvider.family<TransactionView?, int>((ref, id) async {
  final isar = await ref.watch(isarProvider.future);
  final crypto = await ref.watch(cryptoServiceProvider.future);
  final mapper = TransactionMapper(isar, crypto);
  final tx = await isar.transactions.get(id);
  if (tx == null) {
    return null;
  }
  final views = await mapper.mapList([tx]);
  return views.isEmpty ? null : views.first;
});

final categoryBreakdownProvider =
    FutureProvider.family<List<CategoryBreakdownItem>, int>((ref, yearMonth) async {
  final isar = await ref.watch(isarProvider.future);
  final crypto = await ref.watch(cryptoServiceProvider.future);
  final service = CategoryBreakdownService(isar, crypto);
  return service.build(yearMonth);
});

final monthlyTrendProvider = FutureProvider<List<MonthlySummary>>((ref) async {
  final isar = await ref.watch(isarProvider.future);
  final crypto = await ref.watch(cryptoServiceProvider.future);
  final service = MonthlyTrendService(isar, crypto);
  return service.lastMonths(6, DateTime.now());
});

final categoriesProvider = FutureProvider<List<Category>>((ref) async {
  final repo = await ref.watch(categoryRepositoryProvider.future);
  return repo.getAll();
});

final walletsProvider = FutureProvider<List<Wallet>>((ref) async {
  final repo = await ref.watch(walletRepositoryProvider.future);
  return repo.getAll();
});

final walletBalanceProvider = FutureProvider.family<int, Wallet>((ref, wallet) async {
  final isar = await ref.watch(isarProvider.future);
  final crypto = await ref.watch(cryptoServiceProvider.future);
  final service = WalletBalanceService(isar, crypto);
  return service.balanceForWallet(wallet);
});

final monthlySummaryProvider = FutureProvider.family<MonthlySummary, int>(
  (ref, yearMonth) async {
    final isar = await ref.watch(isarProvider.future);
    final crypto = await ref.watch(cryptoServiceProvider.future);
    final service = FinanceSummaryService(isar, crypto);
    return service.buildSummary(yearMonth);
  },
);

final recommendationsProvider = FutureProvider.family<List<String>, int>(
  (ref, yearMonth) async {
    final summary = await ref.watch(monthlySummaryProvider(yearMonth).future);
    final isar = await ref.watch(isarProvider.future);
    final crypto = await ref.watch(cryptoServiceProvider.future);
    final service = RecommendationService(isar, crypto);
    return service.buildRecommendations(yearMonth, summary);
  },
);
