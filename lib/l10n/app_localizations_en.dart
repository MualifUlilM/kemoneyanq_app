// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Kemoneyanq';

  @override
  String get dashboardTitle => 'Dashboard';

  @override
  String get summaryThisMonth => 'This Month Summary';

  @override
  String get incomeLabel => 'Income';

  @override
  String get expenseLabel => 'Expense';

  @override
  String get compareLastMonth => 'Compared to Last Month';

  @override
  String get recommendationTitle => 'Recommendations';

  @override
  String get recommendationEmpty =>
      'No recommendations yet. Add transactions to begin.';

  @override
  String get categoryBreakdownTitle => 'Spending by Category';

  @override
  String get categoryNoData => 'No category data yet.';

  @override
  String get trendTitle => '6-Month Trend';

  @override
  String get trendNoData => 'No trend data yet.';

  @override
  String get stableLabel => 'Stable';

  @override
  String get loadingLabel => 'Loading...';

  @override
  String get loadFailed => 'Failed to load.';

  @override
  String get transactionsTitle => 'Transactions';

  @override
  String get noTransactions => 'No transactions this month.';

  @override
  String get searchTransactions => 'Search transactions';

  @override
  String get filterAll => 'All';

  @override
  String get filterIncome => 'Income';

  @override
  String get filterExpense => 'Expense';

  @override
  String get filterTransfer => 'Transfer';

  @override
  String get allWallets => 'All Wallets';

  @override
  String monthPickerLabel(Object month) {
    return '$month';
  }

  @override
  String get transactionDetailTitle => 'Transaction Detail';

  @override
  String get transactionNotFound => 'Transaction not found.';

  @override
  String get typeLabel => 'Type';

  @override
  String get dateLabel => 'Date';

  @override
  String get amountLabel => 'Amount';

  @override
  String get transactionDeleteTitle => 'Delete Transaction';

  @override
  String get transactionDeleteMessage =>
      'This transaction will be deleted permanently. Continue?';

  @override
  String get addTransactionTitle => 'Add Transaction';

  @override
  String get editTransactionTitle => 'Edit Transaction';

  @override
  String get saveLabel => 'Save';

  @override
  String get updateLabel => 'Update';

  @override
  String get descriptionLabel => 'Description';

  @override
  String get categoryLabel => 'Category';

  @override
  String get walletLabel => 'Wallet';

  @override
  String get selectWalletFirst => 'Please choose a wallet first.';

  @override
  String get amountRequired => 'Amount is required.';

  @override
  String get amountInvalid => 'Amount is invalid.';

  @override
  String get saveFailed => 'Failed to save data.';

  @override
  String get loadCategoryFailed => 'Failed to load categories.';

  @override
  String get loadWalletFailed => 'Failed to load wallets.';

  @override
  String get noWallets => 'No wallets yet.';

  @override
  String get createMainWallet => 'Create Main Wallet';

  @override
  String get walletsTitle => 'Wallets';

  @override
  String get addWalletFirst => 'Add your first wallet';

  @override
  String get walletNameLabel => 'Wallet Name';

  @override
  String get currencyCodeLabel => 'Currency Code';

  @override
  String get initialBalanceLabel => 'Initial Balance';

  @override
  String get walletDeleteTitle => 'Delete Wallet';

  @override
  String walletDeleteMessage(Object name) {
    return 'Wallet $name will be deleted permanently.';
  }

  @override
  String get walletHasTransactions =>
      'This wallet still has transactions. Remove them first.';

  @override
  String get needTwoWallets => 'You need at least 2 wallets to transfer.';

  @override
  String get walletsMustDiffer =>
      'Source and destination wallets must be different.';

  @override
  String get transferTitle => 'Transfer Between Wallets';

  @override
  String get transferShort => 'Transfer';

  @override
  String get noCategoryLabel => 'No Category';

  @override
  String get editTransferTitle => 'Edit Transfer';

  @override
  String get fromWalletLabel => 'From Wallet';

  @override
  String get toWalletLabel => 'To Wallet';

  @override
  String get transferAmountLabel => 'Transfer Amount';

  @override
  String get transferButton => 'Transfer';

  @override
  String get savingsTitle => 'Savings';

  @override
  String get addSavingsGoal => 'Create savings goal';

  @override
  String get savingsGoalTitle => 'New Savings Goal';

  @override
  String get savingsTargetLabel => 'Target Amount';

  @override
  String get savingsNoteLabel => 'Note (optional)';

  @override
  String savingsRemainingLabel(Object value) {
    return 'Remaining: $value';
  }

  @override
  String get savingsAddDepositTitle => 'Add Savings';

  @override
  String get savingsDepositAmountLabel => 'Amount';

  @override
  String get savingsEditTitle => 'Edit Savings Goal';

  @override
  String get savingsDeleteTitle => 'Delete Savings Goal';

  @override
  String get savingsDeleteMessage =>
      'This goal will be deleted permanently. Continue?';

  @override
  String get savingsNeedWallet => 'Add a wallet first.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get dailyNotificationTitle => 'Daily Reminder';

  @override
  String get dailyNotificationLoading => 'Loading...';

  @override
  String dailyNotificationTime(Object time) {
    return 'Reminder at $time';
  }

  @override
  String get changeReminderTime => 'Change Reminder Time';

  @override
  String get languageLabel => 'Language';

  @override
  String get currencyDefaultLabel => 'Default Currency';

  @override
  String get securityLabel => 'Security';

  @override
  String get appLockTitle => 'Enter PIN';

  @override
  String get biometricTitle => 'Use Biometrics';

  @override
  String get biometricPrompt => 'Enable biometrics for faster unlock?';

  @override
  String get categoriesTitle => 'Categories';

  @override
  String get categoriesSubtitle => 'Manage categories & keywords';

  @override
  String get insightsTitle => 'Insights';

  @override
  String get insightsSubtitle => 'Charts & trends';

  @override
  String get backupTitle => 'Encrypted Backup';

  @override
  String get backupSubtitle => 'Save backup file on device';

  @override
  String get restoreTitle => 'Restore Backup';

  @override
  String get restoreSubtitle => 'Pick an encrypted backup file';

  @override
  String backupSaved(Object path) {
    return 'Backup saved: $path';
  }

  @override
  String get backupFailed => 'Failed to create backup.';

  @override
  String get restoreSuccess => 'Restore completed.';

  @override
  String get restoreFailed => 'Restore failed.';

  @override
  String get statusActive => 'Active';

  @override
  String get statusInactive => 'Inactive';

  @override
  String get optionalIfAvailable => 'Optional if available';

  @override
  String get onboardingTitle => 'Manage your finances offline';

  @override
  String get onboardingSubtitle =>
      'Track income, expenses, savings, and wallets without internet.';

  @override
  String get onboardingCard1Title => 'Log daily transactions';

  @override
  String get onboardingCard1Desc =>
      'Fast input with keyword-based auto category.';

  @override
  String get onboardingCard2Title => 'Track savings & wallets';

  @override
  String get onboardingCard2Desc =>
      'Multi-wallet and goal progress stay visible.';

  @override
  String get onboardingCard3Title => 'Daily reminder';

  @override
  String get onboardingCard3Desc => 'Set a reminder time so you never forget.';

  @override
  String get onboardingStart => 'Get Started';

  @override
  String get onboardingSetupPin => 'Set PIN & Biometrics';

  @override
  String get setPinTitle => 'Set PIN';

  @override
  String get appLockSubtitle => 'To keep your financial data secure.';

  @override
  String get pinLabel => 'PIN';

  @override
  String get confirmPinLabel => 'Confirm PIN';

  @override
  String get unlockButton => 'Unlock';

  @override
  String get biometricButton => 'Use Biometrics';

  @override
  String get pinWrong => 'Wrong PIN';

  @override
  String get pinTooShort => 'PIN must be at least 4 digits.';

  @override
  String get pinMismatch => 'PINs do not match.';

  @override
  String get biometricFailed => 'Biometric failed';

  @override
  String get categoriesEmpty => 'Add a category';

  @override
  String get categoryTypeExpense => 'Expense';

  @override
  String get categoryTypeIncome => 'Income';

  @override
  String get keywordLabel => 'Keywords (comma separated)';

  @override
  String get nameLabel => 'Name';

  @override
  String get deleteCategoryTitle => 'Delete Category';

  @override
  String deleteCategoryMessage(Object name) {
    return 'Category $name will be deleted permanently.';
  }

  @override
  String get insightTrendTitle => 'Income vs Expense (6 months)';

  @override
  String get insightCategoryTitle => 'Spending by Category';

  @override
  String get insightNoTrend => 'No trend data yet.';

  @override
  String get insightNoCategory => 'No category data yet.';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonSave => 'Save';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonEdit => 'Edit';

  @override
  String get commonAdd => 'Add';

  @override
  String get commonYes => 'Yes';

  @override
  String get commonNo => 'No';

  @override
  String get commonStart => 'Start';

  @override
  String get commonContinue => 'Continue';
}
