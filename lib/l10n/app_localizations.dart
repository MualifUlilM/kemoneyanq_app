import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_id.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('id'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Kemoneyanq'**
  String get appTitle;

  /// No description provided for @dashboardTitle.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get dashboardTitle;

  /// No description provided for @summaryThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This Month Summary'**
  String get summaryThisMonth;

  /// No description provided for @incomeLabel.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get incomeLabel;

  /// No description provided for @expenseLabel.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get expenseLabel;

  /// No description provided for @compareLastMonth.
  ///
  /// In en, this message translates to:
  /// **'Compared to Last Month'**
  String get compareLastMonth;

  /// No description provided for @recommendationTitle.
  ///
  /// In en, this message translates to:
  /// **'Recommendations'**
  String get recommendationTitle;

  /// No description provided for @recommendationEmpty.
  ///
  /// In en, this message translates to:
  /// **'No recommendations yet. Add transactions to begin.'**
  String get recommendationEmpty;

  /// No description provided for @categoryBreakdownTitle.
  ///
  /// In en, this message translates to:
  /// **'Spending by Category'**
  String get categoryBreakdownTitle;

  /// No description provided for @categoryNoData.
  ///
  /// In en, this message translates to:
  /// **'No category data yet.'**
  String get categoryNoData;

  /// No description provided for @trendTitle.
  ///
  /// In en, this message translates to:
  /// **'6-Month Trend'**
  String get trendTitle;

  /// No description provided for @trendNoData.
  ///
  /// In en, this message translates to:
  /// **'No trend data yet.'**
  String get trendNoData;

  /// No description provided for @stableLabel.
  ///
  /// In en, this message translates to:
  /// **'Stable'**
  String get stableLabel;

  /// No description provided for @loadingLabel.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loadingLabel;

  /// No description provided for @loadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load.'**
  String get loadFailed;

  /// No description provided for @transactionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get transactionsTitle;

  /// No description provided for @noTransactions.
  ///
  /// In en, this message translates to:
  /// **'No transactions this month.'**
  String get noTransactions;

  /// No description provided for @searchTransactions.
  ///
  /// In en, this message translates to:
  /// **'Search transactions'**
  String get searchTransactions;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @filterIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get filterIncome;

  /// No description provided for @filterExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get filterExpense;

  /// No description provided for @filterTransfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get filterTransfer;

  /// No description provided for @allWallets.
  ///
  /// In en, this message translates to:
  /// **'All Wallets'**
  String get allWallets;

  /// No description provided for @monthPickerLabel.
  ///
  /// In en, this message translates to:
  /// **'{month}'**
  String monthPickerLabel(Object month);

  /// No description provided for @transactionDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Transaction Detail'**
  String get transactionDetailTitle;

  /// No description provided for @transactionNotFound.
  ///
  /// In en, this message translates to:
  /// **'Transaction not found.'**
  String get transactionNotFound;

  /// No description provided for @typeLabel.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get typeLabel;

  /// No description provided for @dateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get dateLabel;

  /// No description provided for @amountLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amountLabel;

  /// No description provided for @transactionDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Transaction'**
  String get transactionDeleteTitle;

  /// No description provided for @transactionDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'This transaction will be deleted permanently. Continue?'**
  String get transactionDeleteMessage;

  /// No description provided for @addTransactionTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Transaction'**
  String get addTransactionTitle;

  /// No description provided for @editTransactionTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Transaction'**
  String get editTransactionTitle;

  /// No description provided for @saveLabel.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveLabel;

  /// No description provided for @updateLabel.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get updateLabel;

  /// No description provided for @descriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get descriptionLabel;

  /// No description provided for @categoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get categoryLabel;

  /// No description provided for @walletLabel.
  ///
  /// In en, this message translates to:
  /// **'Wallet'**
  String get walletLabel;

  /// No description provided for @selectWalletFirst.
  ///
  /// In en, this message translates to:
  /// **'Please choose a wallet first.'**
  String get selectWalletFirst;

  /// No description provided for @amountRequired.
  ///
  /// In en, this message translates to:
  /// **'Amount is required.'**
  String get amountRequired;

  /// No description provided for @amountInvalid.
  ///
  /// In en, this message translates to:
  /// **'Amount is invalid.'**
  String get amountInvalid;

  /// No description provided for @saveFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to save data.'**
  String get saveFailed;

  /// No description provided for @loadCategoryFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load categories.'**
  String get loadCategoryFailed;

  /// No description provided for @loadWalletFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load wallets.'**
  String get loadWalletFailed;

  /// No description provided for @noWallets.
  ///
  /// In en, this message translates to:
  /// **'No wallets yet.'**
  String get noWallets;

  /// No description provided for @createMainWallet.
  ///
  /// In en, this message translates to:
  /// **'Create Main Wallet'**
  String get createMainWallet;

  /// No description provided for @walletsTitle.
  ///
  /// In en, this message translates to:
  /// **'Wallets'**
  String get walletsTitle;

  /// No description provided for @addWalletFirst.
  ///
  /// In en, this message translates to:
  /// **'Add your first wallet'**
  String get addWalletFirst;

  /// No description provided for @walletNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Wallet Name'**
  String get walletNameLabel;

  /// No description provided for @currencyCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Currency Code'**
  String get currencyCodeLabel;

  /// No description provided for @initialBalanceLabel.
  ///
  /// In en, this message translates to:
  /// **'Initial Balance'**
  String get initialBalanceLabel;

  /// No description provided for @walletDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Wallet'**
  String get walletDeleteTitle;

  /// No description provided for @walletDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'Wallet {name} will be deleted permanently.'**
  String walletDeleteMessage(Object name);

  /// No description provided for @walletHasTransactions.
  ///
  /// In en, this message translates to:
  /// **'This wallet still has transactions. Remove them first.'**
  String get walletHasTransactions;

  /// No description provided for @needTwoWallets.
  ///
  /// In en, this message translates to:
  /// **'You need at least 2 wallets to transfer.'**
  String get needTwoWallets;

  /// No description provided for @walletsMustDiffer.
  ///
  /// In en, this message translates to:
  /// **'Source and destination wallets must be different.'**
  String get walletsMustDiffer;

  /// No description provided for @transferTitle.
  ///
  /// In en, this message translates to:
  /// **'Transfer Between Wallets'**
  String get transferTitle;

  /// No description provided for @transferShort.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get transferShort;

  /// No description provided for @noCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'No Category'**
  String get noCategoryLabel;

  /// No description provided for @editTransferTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Transfer'**
  String get editTransferTitle;

  /// No description provided for @fromWalletLabel.
  ///
  /// In en, this message translates to:
  /// **'From Wallet'**
  String get fromWalletLabel;

  /// No description provided for @toWalletLabel.
  ///
  /// In en, this message translates to:
  /// **'To Wallet'**
  String get toWalletLabel;

  /// No description provided for @transferAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Transfer Amount'**
  String get transferAmountLabel;

  /// No description provided for @transferButton.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get transferButton;

  /// No description provided for @savingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Savings'**
  String get savingsTitle;

  /// No description provided for @addSavingsGoal.
  ///
  /// In en, this message translates to:
  /// **'Create savings goal'**
  String get addSavingsGoal;

  /// No description provided for @savingsGoalTitle.
  ///
  /// In en, this message translates to:
  /// **'New Savings Goal'**
  String get savingsGoalTitle;

  /// No description provided for @savingsTargetLabel.
  ///
  /// In en, this message translates to:
  /// **'Target Amount'**
  String get savingsTargetLabel;

  /// No description provided for @savingsNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get savingsNoteLabel;

  /// No description provided for @savingsRemainingLabel.
  ///
  /// In en, this message translates to:
  /// **'Remaining: {value}'**
  String savingsRemainingLabel(Object value);

  /// No description provided for @savingsAddDepositTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Savings'**
  String get savingsAddDepositTitle;

  /// No description provided for @savingsDepositAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get savingsDepositAmountLabel;

  /// No description provided for @savingsEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Savings Goal'**
  String get savingsEditTitle;

  /// No description provided for @savingsDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Savings Goal'**
  String get savingsDeleteTitle;

  /// No description provided for @savingsDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'This goal will be deleted permanently. Continue?'**
  String get savingsDeleteMessage;

  /// No description provided for @savingsNeedWallet.
  ///
  /// In en, this message translates to:
  /// **'Add a wallet first.'**
  String get savingsNeedWallet;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @dailyNotificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily Reminder'**
  String get dailyNotificationTitle;

  /// No description provided for @dailyNotificationLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get dailyNotificationLoading;

  /// No description provided for @dailyNotificationTime.
  ///
  /// In en, this message translates to:
  /// **'Reminder at {time}'**
  String dailyNotificationTime(Object time);

  /// No description provided for @changeReminderTime.
  ///
  /// In en, this message translates to:
  /// **'Change Reminder Time'**
  String get changeReminderTime;

  /// No description provided for @languageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageLabel;

  /// No description provided for @currencyDefaultLabel.
  ///
  /// In en, this message translates to:
  /// **'Default Currency'**
  String get currencyDefaultLabel;

  /// No description provided for @securityLabel.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get securityLabel;

  /// No description provided for @appLockTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter PIN'**
  String get appLockTitle;

  /// No description provided for @biometricTitle.
  ///
  /// In en, this message translates to:
  /// **'Use Biometrics'**
  String get biometricTitle;

  /// No description provided for @biometricPrompt.
  ///
  /// In en, this message translates to:
  /// **'Enable biometrics for faster unlock?'**
  String get biometricPrompt;

  /// No description provided for @categoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categoriesTitle;

  /// No description provided for @categoriesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage categories & keywords'**
  String get categoriesSubtitle;

  /// No description provided for @insightsTitle.
  ///
  /// In en, this message translates to:
  /// **'Insights'**
  String get insightsTitle;

  /// No description provided for @insightsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Charts & trends'**
  String get insightsSubtitle;

  /// No description provided for @backupTitle.
  ///
  /// In en, this message translates to:
  /// **'Encrypted Backup'**
  String get backupTitle;

  /// No description provided for @backupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Save backup file on device'**
  String get backupSubtitle;

  /// No description provided for @restoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore Backup'**
  String get restoreTitle;

  /// No description provided for @restoreSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pick an encrypted backup file'**
  String get restoreSubtitle;

  /// No description provided for @backupSaved.
  ///
  /// In en, this message translates to:
  /// **'Backup saved: {path}'**
  String backupSaved(Object path);

  /// No description provided for @backupFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to create backup.'**
  String get backupFailed;

  /// No description provided for @restoreSuccess.
  ///
  /// In en, this message translates to:
  /// **'Restore completed.'**
  String get restoreSuccess;

  /// No description provided for @restoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Restore failed.'**
  String get restoreFailed;

  /// No description provided for @statusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get statusActive;

  /// No description provided for @statusInactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get statusInactive;

  /// No description provided for @optionalIfAvailable.
  ///
  /// In en, this message translates to:
  /// **'Optional if available'**
  String get optionalIfAvailable;

  /// No description provided for @onboardingTitle.
  ///
  /// In en, this message translates to:
  /// **'Manage your finances offline'**
  String get onboardingTitle;

  /// No description provided for @onboardingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Track income, expenses, savings, and wallets without internet.'**
  String get onboardingSubtitle;

  /// No description provided for @onboardingCard1Title.
  ///
  /// In en, this message translates to:
  /// **'Log daily transactions'**
  String get onboardingCard1Title;

  /// No description provided for @onboardingCard1Desc.
  ///
  /// In en, this message translates to:
  /// **'Fast input with keyword-based auto category.'**
  String get onboardingCard1Desc;

  /// No description provided for @onboardingCard2Title.
  ///
  /// In en, this message translates to:
  /// **'Track savings & wallets'**
  String get onboardingCard2Title;

  /// No description provided for @onboardingCard2Desc.
  ///
  /// In en, this message translates to:
  /// **'Multi-wallet and goal progress stay visible.'**
  String get onboardingCard2Desc;

  /// No description provided for @onboardingCard3Title.
  ///
  /// In en, this message translates to:
  /// **'Daily reminder'**
  String get onboardingCard3Title;

  /// No description provided for @onboardingCard3Desc.
  ///
  /// In en, this message translates to:
  /// **'Set a reminder time so you never forget.'**
  String get onboardingCard3Desc;

  /// No description provided for @onboardingStart.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get onboardingStart;

  /// No description provided for @onboardingSetupPin.
  ///
  /// In en, this message translates to:
  /// **'Set PIN & Biometrics'**
  String get onboardingSetupPin;

  /// No description provided for @setPinTitle.
  ///
  /// In en, this message translates to:
  /// **'Set PIN'**
  String get setPinTitle;

  /// No description provided for @appLockSubtitle.
  ///
  /// In en, this message translates to:
  /// **'To keep your financial data secure.'**
  String get appLockSubtitle;

  /// No description provided for @pinLabel.
  ///
  /// In en, this message translates to:
  /// **'PIN'**
  String get pinLabel;

  /// No description provided for @confirmPinLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm PIN'**
  String get confirmPinLabel;

  /// No description provided for @unlockButton.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get unlockButton;

  /// No description provided for @biometricButton.
  ///
  /// In en, this message translates to:
  /// **'Use Biometrics'**
  String get biometricButton;

  /// No description provided for @pinWrong.
  ///
  /// In en, this message translates to:
  /// **'Wrong PIN'**
  String get pinWrong;

  /// No description provided for @pinTooShort.
  ///
  /// In en, this message translates to:
  /// **'PIN must be at least 4 digits.'**
  String get pinTooShort;

  /// No description provided for @pinMismatch.
  ///
  /// In en, this message translates to:
  /// **'PINs do not match.'**
  String get pinMismatch;

  /// No description provided for @biometricFailed.
  ///
  /// In en, this message translates to:
  /// **'Biometric failed'**
  String get biometricFailed;

  /// No description provided for @categoriesEmpty.
  ///
  /// In en, this message translates to:
  /// **'Add a category'**
  String get categoriesEmpty;

  /// No description provided for @categoryTypeExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get categoryTypeExpense;

  /// No description provided for @categoryTypeIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get categoryTypeIncome;

  /// No description provided for @keywordLabel.
  ///
  /// In en, this message translates to:
  /// **'Keywords (comma separated)'**
  String get keywordLabel;

  /// No description provided for @nameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get nameLabel;

  /// No description provided for @deleteCategoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Category'**
  String get deleteCategoryTitle;

  /// No description provided for @deleteCategoryMessage.
  ///
  /// In en, this message translates to:
  /// **'Category {name} will be deleted permanently.'**
  String deleteCategoryMessage(Object name);

  /// No description provided for @insightTrendTitle.
  ///
  /// In en, this message translates to:
  /// **'Income vs Expense (6 months)'**
  String get insightTrendTitle;

  /// No description provided for @insightCategoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Spending by Category'**
  String get insightCategoryTitle;

  /// No description provided for @insightNoTrend.
  ///
  /// In en, this message translates to:
  /// **'No trend data yet.'**
  String get insightNoTrend;

  /// No description provided for @insightNoCategory.
  ///
  /// In en, this message translates to:
  /// **'No category data yet.'**
  String get insightNoCategory;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @commonEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get commonEdit;

  /// No description provided for @commonAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get commonAdd;

  /// No description provided for @commonYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get commonYes;

  /// No description provided for @commonNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get commonNo;

  /// No description provided for @commonStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get commonStart;

  /// No description provided for @commonContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get commonContinue;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'id'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'id':
      return AppLocalizationsId();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
