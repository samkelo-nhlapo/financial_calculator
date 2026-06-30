import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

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
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// No description provided for @addExpense.
  ///
  /// In en, this message translates to:
  /// **'Add Expense'**
  String get addExpense;

  /// No description provided for @addIncome.
  ///
  /// In en, this message translates to:
  /// **'Add Income'**
  String get addIncome;

  /// No description provided for @addSavingPlan.
  ///
  /// In en, this message translates to:
  /// **'Add Saving Plan'**
  String get addSavingPlan;

  /// No description provided for @amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amount;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @calculator.
  ///
  /// In en, this message translates to:
  /// **'Calculator'**
  String get calculator;

  /// No description provided for @closeAction.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get closeAction;

  /// No description provided for @couldNotSaveData.
  ///
  /// In en, this message translates to:
  /// **'Could not save data.'**
  String get couldNotSaveData;

  /// No description provided for @dataBackupWarning.
  ///
  /// In en, this message translates to:
  /// **'This app stores data locally. Remember to back up your data.'**
  String get dataBackupWarning;

  /// No description provided for @deletedOn.
  ///
  /// In en, this message translates to:
  /// **'Deleted on'**
  String get deletedOn;

  /// No description provided for @deletionHistory.
  ///
  /// In en, this message translates to:
  /// **'Deletion History'**
  String get deletionHistory;

  /// No description provided for @disposableIncome.
  ///
  /// In en, this message translates to:
  /// **'Disposable Income'**
  String get disposableIncome;

  /// No description provided for @editExpense.
  ///
  /// In en, this message translates to:
  /// **'Edit Expense'**
  String get editExpense;

  /// No description provided for @editIncome.
  ///
  /// In en, this message translates to:
  /// **'Edit Income'**
  String get editIncome;

  /// No description provided for @editSavingPlan.
  ///
  /// In en, this message translates to:
  /// **'Edit Saving Plan'**
  String get editSavingPlan;

  /// No description provided for @errorAmountPositive.
  ///
  /// In en, this message translates to:
  /// **'Amount must be positive.'**
  String get errorAmountPositive;

  /// No description provided for @errorEnterAmount.
  ///
  /// In en, this message translates to:
  /// **'Please enter an amount.'**
  String get errorEnterAmount;

  /// No description provided for @errorEnterContribution.
  ///
  /// In en, this message translates to:
  /// **'Please enter a contribution amount.'**
  String get errorEnterContribution;

  /// No description provided for @errorEnterGoal.
  ///
  /// In en, this message translates to:
  /// **'Please enter a goal amount.'**
  String get errorEnterGoal;

  /// No description provided for @errorEnterName.
  ///
  /// In en, this message translates to:
  /// **'Please enter a name.'**
  String get errorEnterName;

  /// No description provided for @errorEnterPeriod.
  ///
  /// In en, this message translates to:
  /// **'Please enter a period.'**
  String get errorEnterPeriod;

  /// No description provided for @errorEnterTotal.
  ///
  /// In en, this message translates to:
  /// **'Please enter a total amount.'**
  String get errorEnterTotal;

  /// No description provided for @errorGoalPositive.
  ///
  /// In en, this message translates to:
  /// **'Goal amount must be positive.'**
  String get errorGoalPositive;

  /// No description provided for @errorInvalidNumber.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid number.'**
  String get errorInvalidNumber;

  /// No description provided for @errorPeriodPositive.
  ///
  /// In en, this message translates to:
  /// **'Period must be positive.'**
  String get errorPeriodPositive;

  /// No description provided for @errorContributionPositive.
  ///
  /// In en, this message translates to:
  /// **'Contribution must be positive.'**
  String get errorContributionPositive;

  /// No description provided for @errorSelectDate.
  ///
  /// In en, this message translates to:
  /// **'Please select a date for the recurring item.'**
  String get errorSelectDate;

  /// No description provided for @expenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get expenses;

  /// No description provided for @expenseCategory.
  ///
  /// In en, this message translates to:
  /// **'Expense category'**
  String get expenseCategory;

  /// No description provided for @expenseCategoryGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get expenseCategoryGeneral;

  /// No description provided for @expenseCategoryHousing.
  ///
  /// In en, this message translates to:
  /// **'Housing'**
  String get expenseCategoryHousing;

  /// No description provided for @expenseCategoryUtilities.
  ///
  /// In en, this message translates to:
  /// **'Utilities'**
  String get expenseCategoryUtilities;

  /// No description provided for @expenseCategoryInternet.
  ///
  /// In en, this message translates to:
  /// **'Internet'**
  String get expenseCategoryInternet;

  /// No description provided for @expenseCategoryGroceries.
  ///
  /// In en, this message translates to:
  /// **'Groceries'**
  String get expenseCategoryGroceries;

  /// No description provided for @expenseCategoryTransport.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get expenseCategoryTransport;

  /// No description provided for @expenseCategoryHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get expenseCategoryHealth;

  /// No description provided for @expenseCategoryInsurance.
  ///
  /// In en, this message translates to:
  /// **'Insurance'**
  String get expenseCategoryInsurance;

  /// No description provided for @expenseCategoryDebt.
  ///
  /// In en, this message translates to:
  /// **'Debt'**
  String get expenseCategoryDebt;

  /// No description provided for @expenseCategoryEducation.
  ///
  /// In en, this message translates to:
  /// **'Education'**
  String get expenseCategoryEducation;

  /// No description provided for @expenseCategoryEntertainment.
  ///
  /// In en, this message translates to:
  /// **'Entertainment'**
  String get expenseCategoryEntertainment;

  /// No description provided for @expenseCategorySubscriptions.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions'**
  String get expenseCategorySubscriptions;

  /// No description provided for @failedToLoadData.
  ///
  /// In en, this message translates to:
  /// **'Failed to load data. Please check storage and try again.'**
  String get failedToLoadData;

  /// No description provided for @financialSummary.
  ///
  /// In en, this message translates to:
  /// **'Financial Summary'**
  String get financialSummary;

  /// No description provided for @firstIncomeDate.
  ///
  /// In en, this message translates to:
  /// **'First Income Date'**
  String get firstIncomeDate;

  /// No description provided for @frequency.
  ///
  /// In en, this message translates to:
  /// **'Frequency'**
  String get frequency;

  /// No description provided for @goal.
  ///
  /// In en, this message translates to:
  /// **'Goal'**
  String get goal;

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get history;

  /// No description provided for @income.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get income;

  /// No description provided for @itemDeleted.
  ///
  /// In en, this message translates to:
  /// **'Item Deleted'**
  String get itemDeleted;

  /// No description provided for @monthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get monthly;

  /// No description provided for @monthlyContribution.
  ///
  /// In en, this message translates to:
  /// **'Monthly Contribution'**
  String get monthlyContribution;

  /// No description provided for @monthlyCost.
  ///
  /// In en, this message translates to:
  /// **'Monthly Cost'**
  String get monthlyCost;

  /// No description provided for @monthlyPayment.
  ///
  /// In en, this message translates to:
  /// **'Monthly Payment'**
  String get monthlyPayment;

  /// No description provided for @monthlyExpenses.
  ///
  /// In en, this message translates to:
  /// **'Monthly expenses'**
  String get monthlyExpenses;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @noDeletedItems.
  ///
  /// In en, this message translates to:
  /// **'No recently deleted items.'**
  String get noDeletedItems;

  /// No description provided for @overview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get overview;

  /// No description provided for @payoffExpense.
  ///
  /// In en, this message translates to:
  /// **'Is this a payoff expense?'**
  String get payoffExpense;

  /// No description provided for @payoffExpenses.
  ///
  /// In en, this message translates to:
  /// **'Payoff expenses'**
  String get payoffExpenses;

  /// No description provided for @period.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get period;

  /// No description provided for @periodInMonths.
  ///
  /// In en, this message translates to:
  /// **'Period (in months)'**
  String get periodInMonths;

  /// No description provided for @permanentDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete Permanently'**
  String get permanentDelete;

  /// No description provided for @recurringIncome.
  ///
  /// In en, this message translates to:
  /// **'Recurring Income'**
  String get recurringIncome;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @savingGoalAmount.
  ///
  /// In en, this message translates to:
  /// **'Saving Goal Amount'**
  String get savingGoalAmount;

  /// No description provided for @savingType.
  ///
  /// In en, this message translates to:
  /// **'Saving Type'**
  String get savingType;

  /// No description provided for @savings.
  ///
  /// In en, this message translates to:
  /// **'Savings'**
  String get savings;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @security.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get security;

  /// No description provided for @secureAppOnStartup.
  ///
  /// In en, this message translates to:
  /// **'Secure App on Startup'**
  String get secureAppOnStartup;

  /// No description provided for @secureAppSubtitleAvailable.
  ///
  /// In en, this message translates to:
  /// **'Use fingerprint, face, or PIN to unlock'**
  String get secureAppSubtitleAvailable;

  /// No description provided for @secureAppSubtitleUnavailable.
  ///
  /// In en, this message translates to:
  /// **'No device security found'**
  String get secureAppSubtitleUnavailable;

  /// No description provided for @displayAndGeneral.
  ///
  /// In en, this message translates to:
  /// **'Display & General'**
  String get displayAndGeneral;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @currentTheme.
  ///
  /// In en, this message translates to:
  /// **'Current: {themeMode}'**
  String currentTheme(Object themeMode);

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @defaultCurrency.
  ///
  /// In en, this message translates to:
  /// **'Default Currency'**
  String get defaultCurrency;

  /// No description provided for @systemDefaultCurrency.
  ///
  /// In en, this message translates to:
  /// **'System Default'**
  String get systemDefaultCurrency;

  /// No description provided for @systemDefaultCurrencyWithCode.
  ///
  /// In en, this message translates to:
  /// **'System Default ({currencyCode})'**
  String systemDefaultCurrencyWithCode(Object currencyCode);

  /// No description provided for @selectCurrency.
  ///
  /// In en, this message translates to:
  /// **'Select Currency'**
  String get selectCurrency;

  /// No description provided for @currencySaved.
  ///
  /// In en, this message translates to:
  /// **'Currency saved: {currencyLabel}.'**
  String currencySaved(Object currencyLabel);

  /// No description provided for @notificationsAndReminders.
  ///
  /// In en, this message translates to:
  /// **'Notifications & Reminders'**
  String get notificationsAndReminders;

  /// No description provided for @recurringIncomeReminder.
  ///
  /// In en, this message translates to:
  /// **'Recurring Income Reminder'**
  String get recurringIncomeReminder;

  /// No description provided for @reminderDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Set Reminder'**
  String get reminderDialogTitle;

  /// No description provided for @reminderDaysBefore.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{1 day before} other{{days} days before}}'**
  String reminderDaysBefore(int days);

  /// No description provided for @reminderDaysBeforePayday.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{1 day before you get paid} other{{days} days before you get paid}}'**
  String reminderDaysBeforePayday(int days);

  /// No description provided for @reminderSaved.
  ///
  /// In en, this message translates to:
  /// **'Reminder saved: {reminderText}.'**
  String reminderSaved(Object reminderText);

  /// No description provided for @dataManagement.
  ///
  /// In en, this message translates to:
  /// **'Data Management'**
  String get dataManagement;

  /// No description provided for @exportBackup.
  ///
  /// In en, this message translates to:
  /// **'Export Backup'**
  String get exportBackup;

  /// No description provided for @exportBackupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create a JSON copy of your finance data and settings.'**
  String get exportBackupSubtitle;

  /// No description provided for @restoreBackup.
  ///
  /// In en, this message translates to:
  /// **'Restore Backup'**
  String get restoreBackup;

  /// No description provided for @restoreBackupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Replace current data and settings from a backup file.'**
  String get restoreBackupSubtitle;

  /// No description provided for @backupExported.
  ///
  /// In en, this message translates to:
  /// **'Backup file created.'**
  String get backupExported;

  /// No description provided for @encryptedBackupExported.
  ///
  /// In en, this message translates to:
  /// **'Encrypted backup file created.'**
  String get encryptedBackupExported;

  /// No description provided for @backupExportFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not create backup file: {error}'**
  String backupExportFailed(Object error);

  /// No description provided for @backupRestored.
  ///
  /// In en, this message translates to:
  /// **'Backup restored successfully.'**
  String get backupRestored;

  /// No description provided for @backupRestoredDetails.
  ///
  /// In en, this message translates to:
  /// **'Restored backup from {exportedAt} with {itemCount} active items.'**
  String backupRestoredDetails(Object exportedAt, int itemCount);

  /// No description provided for @backupRestoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not restore backup: {error}'**
  String backupRestoreFailed(Object error);

  /// No description provided for @backupRestoreFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore failed'**
  String get backupRestoreFailedTitle;

  /// No description provided for @backupDecryptionFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Decryption failed'**
  String get backupDecryptionFailedTitle;

  /// No description provided for @backupDecryptionFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not decrypt backup. Check the passphrase and try again.'**
  String get backupDecryptionFailed;

  /// No description provided for @backupPassphraseRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Passphrase required'**
  String get backupPassphraseRequiredTitle;

  /// No description provided for @backupPreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Preview Backup'**
  String get backupPreviewTitle;

  /// No description provided for @backupPreviewMessage.
  ///
  /// In en, this message translates to:
  /// **'Review this backup before replacing your current data and settings.'**
  String get backupPreviewMessage;

  /// No description provided for @backupPreviewFormat.
  ///
  /// In en, this message translates to:
  /// **'Format'**
  String get backupPreviewFormat;

  /// No description provided for @backupPreviewEncrypted.
  ///
  /// In en, this message translates to:
  /// **'Encrypted'**
  String get backupPreviewEncrypted;

  /// No description provided for @backupPreviewPlain.
  ///
  /// In en, this message translates to:
  /// **'Plain JSON'**
  String get backupPreviewPlain;

  /// No description provided for @backupPreviewExportedAt.
  ///
  /// In en, this message translates to:
  /// **'Exported'**
  String get backupPreviewExportedAt;

  /// No description provided for @backupPreviewAppVersion.
  ///
  /// In en, this message translates to:
  /// **'App Version'**
  String get backupPreviewAppVersion;

  /// No description provided for @backupPreviewSchemaVersion.
  ///
  /// In en, this message translates to:
  /// **'Schema'**
  String get backupPreviewSchemaVersion;

  /// No description provided for @backupPreviewRestoreAction.
  ///
  /// In en, this message translates to:
  /// **'Restore Now'**
  String get backupPreviewRestoreAction;

  /// No description provided for @restoreBackupTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore Backup?'**
  String get restoreBackupTitle;

  /// No description provided for @restoreBackupMessage.
  ///
  /// In en, this message translates to:
  /// **'This will replace your current data and saved settings. This action cannot be undone.'**
  String get restoreBackupMessage;

  /// No description provided for @protectBackupTitle.
  ///
  /// In en, this message translates to:
  /// **'Protect Backup'**
  String get protectBackupTitle;

  /// No description provided for @protectBackupMessage.
  ///
  /// In en, this message translates to:
  /// **'Enter a passphrase to encrypt this backup, or leave it blank to export plain JSON.'**
  String get protectBackupMessage;

  /// No description provided for @enterBackupPassphraseTitle.
  ///
  /// In en, this message translates to:
  /// **'Encrypted Backup'**
  String get enterBackupPassphraseTitle;

  /// No description provided for @enterBackupPassphraseMessage.
  ///
  /// In en, this message translates to:
  /// **'Enter the passphrase for this backup file.'**
  String get enterBackupPassphraseMessage;

  /// No description provided for @backupPassphraseLabel.
  ///
  /// In en, this message translates to:
  /// **'Backup Passphrase'**
  String get backupPassphraseLabel;

  /// No description provided for @confirmBackupPassphraseLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm Passphrase'**
  String get confirmBackupPassphraseLabel;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @backupPassphraseRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a passphrase.'**
  String get backupPassphraseRequired;

  /// No description provided for @backupPassphraseTooShort.
  ///
  /// In en, this message translates to:
  /// **'Passphrase must be at least {minimumLength} characters.'**
  String backupPassphraseTooShort(int minimumLength);

  /// No description provided for @backupPassphrasesDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passphrases do not match.'**
  String get backupPassphrasesDoNotMatch;

  /// No description provided for @continueAction.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueAction;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @selectDate.
  ///
  /// In en, this message translates to:
  /// **'Select a date'**
  String get selectDate;

  /// No description provided for @shareFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not share summary.'**
  String get shareFailed;

  /// No description provided for @shareSummary.
  ///
  /// In en, this message translates to:
  /// **'Share Summary'**
  String get shareSummary;

  /// No description provided for @shareReport.
  ///
  /// In en, this message translates to:
  /// **'Share Report'**
  String get shareReport;

  /// No description provided for @shareUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Sharing unavailable'**
  String get shareUnavailableTitle;

  /// No description provided for @reportShareText.
  ///
  /// In en, this message translates to:
  /// **'Here is my financial summary report.'**
  String get reportShareText;

  /// No description provided for @generatingPdfReport.
  ///
  /// In en, this message translates to:
  /// **'Generating PDF report...'**
  String get generatingPdfReport;

  /// No description provided for @shareUnavailableOnPlatform.
  ///
  /// In en, this message translates to:
  /// **'Sharing is not available on this platform.'**
  String get shareUnavailableOnPlatform;

  /// No description provided for @reportEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing to export'**
  String get reportEmptyTitle;

  /// No description provided for @reportEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Add income, expenses, or savings before exporting a report.'**
  String get reportEmptyMessage;

  /// No description provided for @reportExportFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Report export failed'**
  String get reportExportFailedTitle;

  /// No description provided for @errorGeneratingOrSharingPdf.
  ///
  /// In en, this message translates to:
  /// **'Error generating or sharing PDF: {error}'**
  String errorGeneratingOrSharingPdf(Object error);

  /// No description provided for @totalAmount.
  ///
  /// In en, this message translates to:
  /// **'Total Amount'**
  String get totalAmount;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @weekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get weekly;

  /// No description provided for @daily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get daily;

  /// No description provided for @darkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark Mode'**
  String get darkMode;

  /// No description provided for @reminderSetForItem.
  ///
  /// In en, this message translates to:
  /// **'Reminder set for \'{itemName}\'.'**
  String reminderSetForItem(Object itemName);

  /// No description provided for @reminderCouldNotScheduleForItem.
  ///
  /// In en, this message translates to:
  /// **'Could not schedule a reminder for \'{itemName}\'.'**
  String reminderCouldNotScheduleForItem(Object itemName);

  /// No description provided for @reminderFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to set reminder: {error}'**
  String reminderFailed(Object error);

  /// No description provided for @reminderNotScheduledTitle.
  ///
  /// In en, this message translates to:
  /// **'Reminder not scheduled'**
  String get reminderNotScheduledTitle;

  /// No description provided for @reminderFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Reminder failed'**
  String get reminderFailedTitle;

  /// No description provided for @authenticationFailed.
  ///
  /// In en, this message translates to:
  /// **'Authentication failed. Please try again.'**
  String get authenticationFailed;

  /// No description provided for @authenticateFinanceReason.
  ///
  /// In en, this message translates to:
  /// **'Please authenticate to access your finances'**
  String get authenticateFinanceReason;

  /// No description provided for @securingSession.
  ///
  /// In en, this message translates to:
  /// **'Securing Session...'**
  String get securingSession;

  /// No description provided for @retryLogin.
  ///
  /// In en, this message translates to:
  /// **'Retry Login'**
  String get retryLogin;

  /// No description provided for @deletedItems.
  ///
  /// In en, this message translates to:
  /// **'Deleted Items'**
  String get deletedItems;

  /// No description provided for @monthlyHistory.
  ///
  /// In en, this message translates to:
  /// **'Monthly History'**
  String get monthlyHistory;

  /// No description provided for @monthActivity.
  ///
  /// In en, this message translates to:
  /// **'Month Activity'**
  String get monthActivity;

  /// No description provided for @allActivity.
  ///
  /// In en, this message translates to:
  /// **'All activity'**
  String get allActivity;

  /// No description provided for @activeFinanceMonth.
  ///
  /// In en, this message translates to:
  /// **'Active finance month'**
  String get activeFinanceMonth;

  /// No description provided for @activeFinanceMonthDescription.
  ///
  /// In en, this message translates to:
  /// **'Close this month to lock its totals and carry recurring income, expenses, and savings into the next month.'**
  String get activeFinanceMonthDescription;

  /// No description provided for @closedMonthSnapshot.
  ///
  /// In en, this message translates to:
  /// **'Closed month snapshot'**
  String get closedMonthSnapshot;

  /// No description provided for @closedMonthSnapshotDescription.
  ///
  /// In en, this message translates to:
  /// **'This month has been closed and now stays frozen as part of your history.'**
  String get closedMonthSnapshotDescription;

  /// No description provided for @closeMonth.
  ///
  /// In en, this message translates to:
  /// **'Close Month'**
  String get closeMonth;

  /// No description provided for @closeMonthTitle.
  ///
  /// In en, this message translates to:
  /// **'Close current month?'**
  String get closeMonthTitle;

  /// No description provided for @closeMonthConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Close {currentMonth} and open {nextMonth}? Recurring income, expenses, and savings will continue into the new month.'**
  String closeMonthConfirmation(Object currentMonth, Object nextMonth);

  /// No description provided for @monthClosedMessage.
  ///
  /// In en, this message translates to:
  /// **'{closedMonth} closed. {nextMonth} is now active.'**
  String monthClosedMessage(Object closedMonth, Object nextMonth);

  /// No description provided for @jumpToMonth.
  ///
  /// In en, this message translates to:
  /// **'Jump to month'**
  String get jumpToMonth;

  /// No description provided for @noHistoryForMonth.
  ///
  /// In en, this message translates to:
  /// **'No income, expenses, or savings were active in this month.'**
  String get noHistoryForMonth;

  /// No description provided for @nextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get nextMonth;

  /// No description provided for @previousMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get previousMonth;

  /// No description provided for @recurringLabel.
  ///
  /// In en, this message translates to:
  /// **'Recurring'**
  String get recurringLabel;

  /// No description provided for @recycleBinEmpty.
  ///
  /// In en, this message translates to:
  /// **'The recycle bin is empty.'**
  String get recycleBinEmpty;

  /// No description provided for @backToOverview.
  ///
  /// In en, this message translates to:
  /// **'Back to overview'**
  String get backToOverview;

  /// No description provided for @restore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restore;

  /// No description provided for @itemRestored.
  ///
  /// In en, this message translates to:
  /// **'\"{itemName}\" restored.'**
  String itemRestored(Object itemName);

  /// No description provided for @noItemsInCategory.
  ///
  /// In en, this message translates to:
  /// **'No items in this category.'**
  String get noItemsInCategory;

  /// No description provided for @general.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get general;

  /// No description provided for @goalBased.
  ///
  /// In en, this message translates to:
  /// **'Goal-Based'**
  String get goalBased;

  /// No description provided for @notSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get notSet;

  /// No description provided for @monthsToGoal.
  ///
  /// In en, this message translates to:
  /// **'{months, plural, =1{1 month to reach goal} other{{months} months to reach goal}}'**
  String monthsToGoal(int months);

  /// No description provided for @requiredPerMonth.
  ///
  /// In en, this message translates to:
  /// **'{amount} / month required'**
  String requiredPerMonth(Object amount);

  /// No description provided for @goalWillBe.
  ///
  /// In en, this message translates to:
  /// **'Goal will be {amount}'**
  String goalWillBe(Object amount);

  /// No description provided for @addSaving.
  ///
  /// In en, this message translates to:
  /// **'Add Saving'**
  String get addSaving;

  /// No description provided for @editSaving.
  ///
  /// In en, this message translates to:
  /// **'Edit Saving'**
  String get editSaving;

  /// No description provided for @pdfReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Financial Summary Report'**
  String get pdfReportTitle;

  /// No description provided for @pdfGeneratedOn.
  ///
  /// In en, this message translates to:
  /// **'Generated on {date}'**
  String pdfGeneratedOn(Object date);

  /// No description provided for @pdfCurrencyLabel.
  ///
  /// In en, this message translates to:
  /// **'Currency: {currency}'**
  String pdfCurrencyLabel(Object currency);

  /// No description provided for @incomeItems.
  ///
  /// In en, this message translates to:
  /// **'Income Items'**
  String get incomeItems;

  /// No description provided for @expenseItems.
  ///
  /// In en, this message translates to:
  /// **'Expense Items'**
  String get expenseItems;

  /// No description provided for @savingItems.
  ///
  /// In en, this message translates to:
  /// **'Saving Items'**
  String get savingItems;

  /// No description provided for @totalIncome.
  ///
  /// In en, this message translates to:
  /// **'Total Income'**
  String get totalIncome;

  /// No description provided for @totalExpenses.
  ///
  /// In en, this message translates to:
  /// **'Total Expenses'**
  String get totalExpenses;

  /// No description provided for @totalSavings.
  ///
  /// In en, this message translates to:
  /// **'Total Savings'**
  String get totalSavings;

  /// No description provided for @noItems.
  ///
  /// In en, this message translates to:
  /// **'No items'**
  String get noItems;

  /// No description provided for @recentlyDeletedItems.
  ///
  /// In en, this message translates to:
  /// **'Recently Deleted Items'**
  String get recentlyDeletedItems;

  /// No description provided for @categoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get categoryLabel;

  /// No description provided for @payoffLabel.
  ///
  /// In en, this message translates to:
  /// **'Payoff'**
  String get payoffLabel;

  /// No description provided for @noMonthlyExpenses.
  ///
  /// In en, this message translates to:
  /// **'No monthly expenses yet.'**
  String get noMonthlyExpenses;

  /// No description provided for @noPayoffExpenses.
  ///
  /// In en, this message translates to:
  /// **'No payoff expenses yet.'**
  String get noPayoffExpenses;

  /// No description provided for @notificationUpcomingIncomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Upcoming Income'**
  String get notificationUpcomingIncomeTitle;

  /// No description provided for @notificationIncomeDueTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Your recurring income \'{incomeName}\' is due tomorrow.'**
  String notificationIncomeDueTomorrow(Object incomeName);

  /// No description provided for @notificationIncomeDueInDays.
  ///
  /// In en, this message translates to:
  /// **'Your recurring income \'{incomeName}\' is due in {days} days.'**
  String notificationIncomeDueInDays(Object incomeName, int days);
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
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
