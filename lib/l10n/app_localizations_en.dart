// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get addExpense => 'Add Expense';

  @override
  String get addIncome => 'Add Income';

  @override
  String get addSavingPlan => 'Add Saving Plan';

  @override
  String get amount => 'Amount';

  @override
  String get cancel => 'Cancel';

  @override
  String get calculator => 'Calculator';

  @override
  String get closeAction => 'Close';

  @override
  String get couldNotSaveData => 'Could not save data.';

  @override
  String get dataBackupWarning =>
      'This app stores data locally. Remember to back up your data.';

  @override
  String get deletedOn => 'Deleted on';

  @override
  String get deletionHistory => 'Deletion History';

  @override
  String get disposableIncome => 'Disposable Income';

  @override
  String get editExpense => 'Edit Expense';

  @override
  String get editIncome => 'Edit Income';

  @override
  String get editSavingPlan => 'Edit Saving Plan';

  @override
  String get errorAmountPositive => 'Amount must be positive.';

  @override
  String get errorEnterAmount => 'Please enter an amount.';

  @override
  String get errorEnterContribution => 'Please enter a contribution amount.';

  @override
  String get errorEnterGoal => 'Please enter a goal amount.';

  @override
  String get errorEnterName => 'Please enter a name.';

  @override
  String get errorEnterPeriod => 'Please enter a period.';

  @override
  String get errorEnterTotal => 'Please enter a total amount.';

  @override
  String get errorGoalPositive => 'Goal amount must be positive.';

  @override
  String get errorInvalidNumber => 'Please enter a valid number.';

  @override
  String get errorPeriodPositive => 'Period must be positive.';

  @override
  String get errorContributionPositive => 'Contribution must be positive.';

  @override
  String get errorSelectDate => 'Please select a date for the recurring item.';

  @override
  String get expenses => 'Expenses';

  @override
  String get expenseCategory => 'Expense category';

  @override
  String get expenseCategoryGeneral => 'General';

  @override
  String get expenseCategoryHousing => 'Housing';

  @override
  String get expenseCategoryUtilities => 'Utilities';

  @override
  String get expenseCategoryInternet => 'Internet';

  @override
  String get expenseCategoryGroceries => 'Groceries';

  @override
  String get expenseCategoryTransport => 'Transport';

  @override
  String get expenseCategoryHealth => 'Health';

  @override
  String get expenseCategoryInsurance => 'Insurance';

  @override
  String get expenseCategoryDebt => 'Debt';

  @override
  String get expenseCategoryEducation => 'Education';

  @override
  String get expenseCategoryEntertainment => 'Entertainment';

  @override
  String get expenseCategorySubscriptions => 'Subscriptions';

  @override
  String get failedToLoadData =>
      'Failed to load data. Please check storage and try again.';

  @override
  String get financialSummary => 'Financial Summary';

  @override
  String get firstIncomeDate => 'First Income Date';

  @override
  String get frequency => 'Frequency';

  @override
  String get goal => 'Goal';

  @override
  String get history => 'History';

  @override
  String get income => 'Income';

  @override
  String get itemDeleted => 'Item Deleted';

  @override
  String get monthly => 'Monthly';

  @override
  String get monthlyContribution => 'Monthly Contribution';

  @override
  String get monthlyCost => 'Monthly Cost';

  @override
  String get monthlyPayment => 'Monthly Payment';

  @override
  String get monthlyExpenses => 'Monthly expenses';

  @override
  String get name => 'Name';

  @override
  String get noDeletedItems => 'No recently deleted items.';

  @override
  String get overview => 'Overview';

  @override
  String get payoffExpense => 'Is this a payoff expense?';

  @override
  String get payoffExpenses => 'Payoff expenses';

  @override
  String get period => 'Period';

  @override
  String get periodInMonths => 'Period (in months)';

  @override
  String get permanentDelete => 'Delete Permanently';

  @override
  String get recurringIncome => 'Recurring Income';

  @override
  String get retry => 'Retry';

  @override
  String get save => 'Save';

  @override
  String get savingGoalAmount => 'Saving Goal Amount';

  @override
  String get savingType => 'Saving Type';

  @override
  String get savings => 'Savings';

  @override
  String get settings => 'Settings';

  @override
  String get security => 'Security';

  @override
  String get secureAppOnStartup => 'Secure App on Startup';

  @override
  String get secureAppSubtitleAvailable =>
      'Use fingerprint, face, or PIN to unlock';

  @override
  String get secureAppSubtitleUnavailable => 'No device security found';

  @override
  String get displayAndGeneral => 'Display & General';

  @override
  String get theme => 'Theme';

  @override
  String currentTheme(Object themeMode) {
    return 'Current: $themeMode';
  }

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeSystem => 'System';

  @override
  String get defaultCurrency => 'Default Currency';

  @override
  String get systemDefaultCurrency => 'System Default';

  @override
  String systemDefaultCurrencyWithCode(Object currencyCode) {
    return 'System Default ($currencyCode)';
  }

  @override
  String get selectCurrency => 'Select Currency';

  @override
  String currencySaved(Object currencyLabel) {
    return 'Currency saved: $currencyLabel.';
  }

  @override
  String get notificationsAndReminders => 'Notifications & Reminders';

  @override
  String get recurringIncomeReminder => 'Recurring Income Reminder';

  @override
  String get reminderDialogTitle => 'Set Reminder';

  @override
  String reminderDaysBefore(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days before',
      one: '1 day before',
    );
    return '$_temp0';
  }

  @override
  String reminderDaysBeforePayday(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days before you get paid',
      one: '1 day before you get paid',
    );
    return '$_temp0';
  }

  @override
  String reminderSaved(Object reminderText) {
    return 'Reminder saved: $reminderText.';
  }

  @override
  String get dataManagement => 'Data Management';

  @override
  String get exportBackup => 'Export Backup';

  @override
  String get exportBackupSubtitle =>
      'Create a JSON copy of your finance data and settings.';

  @override
  String get restoreBackup => 'Restore Backup';

  @override
  String get restoreBackupSubtitle =>
      'Replace current data and settings from a backup file.';

  @override
  String get backupExported => 'Backup file created.';

  @override
  String get encryptedBackupExported => 'Encrypted backup file created.';

  @override
  String backupExportFailed(Object error) {
    return 'Could not create backup file: $error';
  }

  @override
  String get backupRestored => 'Backup restored successfully.';

  @override
  String backupRestoredDetails(Object exportedAt, int itemCount) {
    return 'Restored backup from $exportedAt with $itemCount active items.';
  }

  @override
  String backupRestoreFailed(Object error) {
    return 'Could not restore backup: $error';
  }

  @override
  String get backupRestoreFailedTitle => 'Restore failed';

  @override
  String get backupDecryptionFailedTitle => 'Decryption failed';

  @override
  String get backupDecryptionFailed =>
      'Could not decrypt backup. Check the passphrase and try again.';

  @override
  String get backupPassphraseRequiredTitle => 'Passphrase required';

  @override
  String get backupPreviewTitle => 'Preview Backup';

  @override
  String get backupPreviewMessage =>
      'Review this backup before replacing your current data and settings.';

  @override
  String get backupPreviewFormat => 'Format';

  @override
  String get backupPreviewEncrypted => 'Encrypted';

  @override
  String get backupPreviewPlain => 'Plain JSON';

  @override
  String get backupPreviewExportedAt => 'Exported';

  @override
  String get backupPreviewAppVersion => 'App Version';

  @override
  String get backupPreviewSchemaVersion => 'Schema';

  @override
  String get backupPreviewRestoreAction => 'Restore Now';

  @override
  String get restoreBackupTitle => 'Restore Backup?';

  @override
  String get restoreBackupMessage =>
      'This will replace your current data and saved settings. This action cannot be undone.';

  @override
  String get protectBackupTitle => 'Protect Backup';

  @override
  String get protectBackupMessage =>
      'Enter a passphrase to encrypt this backup, or leave it blank to export plain JSON.';

  @override
  String get enterBackupPassphraseTitle => 'Encrypted Backup';

  @override
  String get enterBackupPassphraseMessage =>
      'Enter the passphrase for this backup file.';

  @override
  String get backupPassphraseLabel => 'Backup Passphrase';

  @override
  String get confirmBackupPassphraseLabel => 'Confirm Passphrase';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get backupPassphraseRequired => 'Enter a passphrase.';

  @override
  String backupPassphraseTooShort(int minimumLength) {
    return 'Passphrase must be at least $minimumLength characters.';
  }

  @override
  String get backupPassphrasesDoNotMatch => 'Passphrases do not match.';

  @override
  String get continueAction => 'Continue';

  @override
  String get about => 'About';

  @override
  String get selectDate => 'Select a date';

  @override
  String get shareFailed => 'Could not share summary.';

  @override
  String get shareSummary => 'Share Summary';

  @override
  String get shareReport => 'Share Report';

  @override
  String get shareUnavailableTitle => 'Sharing unavailable';

  @override
  String get reportShareText => 'Here is my financial summary report.';

  @override
  String get generatingPdfReport => 'Generating PDF report...';

  @override
  String get shareUnavailableOnPlatform =>
      'Sharing is not available on this platform.';

  @override
  String get reportEmptyTitle => 'Nothing to export';

  @override
  String get reportEmptyMessage =>
      'Add income, expenses, or savings before exporting a report.';

  @override
  String get reportExportFailedTitle => 'Report export failed';

  @override
  String errorGeneratingOrSharingPdf(Object error) {
    return 'Error generating or sharing PDF: $error';
  }

  @override
  String get totalAmount => 'Total Amount';

  @override
  String get undo => 'Undo';

  @override
  String get weekly => 'Weekly';

  @override
  String get daily => 'Daily';

  @override
  String get darkMode => 'Dark Mode';

  @override
  String reminderSetForItem(Object itemName) {
    return 'Reminder set for \'$itemName\'.';
  }

  @override
  String reminderCouldNotScheduleForItem(Object itemName) {
    return 'Could not schedule a reminder for \'$itemName\'.';
  }

  @override
  String reminderFailed(Object error) {
    return 'Failed to set reminder: $error';
  }

  @override
  String get reminderNotScheduledTitle => 'Reminder not scheduled';

  @override
  String get reminderFailedTitle => 'Reminder failed';

  @override
  String get authenticationFailed => 'Authentication failed. Please try again.';

  @override
  String get authenticateFinanceReason =>
      'Please authenticate to access your finances';

  @override
  String get securingSession => 'Securing Session...';

  @override
  String get retryLogin => 'Retry Login';

  @override
  String get deletedItems => 'Deleted Items';

  @override
  String get monthlyHistory => 'Monthly History';

  @override
  String get monthActivity => 'Month Activity';

  @override
  String get allActivity => 'All activity';

  @override
  String get activeFinanceMonth => 'Active finance month';

  @override
  String get activeFinanceMonthDescription =>
      'Close this month to lock its totals and carry recurring income, expenses, and savings into the next month.';

  @override
  String get closedMonthSnapshot => 'Closed month snapshot';

  @override
  String get closedMonthSnapshotDescription =>
      'This month has been closed and now stays frozen as part of your history.';

  @override
  String get closeMonth => 'Close Month';

  @override
  String get closeMonthTitle => 'Close current month?';

  @override
  String closeMonthConfirmation(Object currentMonth, Object nextMonth) {
    return 'Close $currentMonth and open $nextMonth? Recurring income, expenses, and savings will continue into the new month.';
  }

  @override
  String monthClosedMessage(Object closedMonth, Object nextMonth) {
    return '$closedMonth closed. $nextMonth is now active.';
  }

  @override
  String get jumpToMonth => 'Jump to month';

  @override
  String get noHistoryForMonth =>
      'No income, expenses, or savings were active in this month.';

  @override
  String get nextMonth => 'Next month';

  @override
  String get previousMonth => 'Previous month';

  @override
  String get recurringLabel => 'Recurring';

  @override
  String get recycleBinEmpty => 'The recycle bin is empty.';

  @override
  String get backToOverview => 'Back to overview';

  @override
  String get restore => 'Restore';

  @override
  String itemRestored(Object itemName) {
    return '\"$itemName\" restored.';
  }

  @override
  String get noItemsInCategory => 'No items in this category.';

  @override
  String get general => 'General';

  @override
  String get goalBased => 'Goal-Based';

  @override
  String get notSet => 'Not set';

  @override
  String monthsToGoal(int months) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: '$months months to reach goal',
      one: '1 month to reach goal',
    );
    return '$_temp0';
  }

  @override
  String requiredPerMonth(Object amount) {
    return '$amount / month required';
  }

  @override
  String goalWillBe(Object amount) {
    return 'Goal will be $amount';
  }

  @override
  String get addSaving => 'Add Saving';

  @override
  String get editSaving => 'Edit Saving';

  @override
  String get pdfReportTitle => 'Financial Summary Report';

  @override
  String pdfGeneratedOn(Object date) {
    return 'Generated on $date';
  }

  @override
  String pdfCurrencyLabel(Object currency) {
    return 'Currency: $currency';
  }

  @override
  String get incomeItems => 'Income Items';

  @override
  String get expenseItems => 'Expense Items';

  @override
  String get savingItems => 'Saving Items';

  @override
  String get totalIncome => 'Total Income';

  @override
  String get totalExpenses => 'Total Expenses';

  @override
  String get totalSavings => 'Total Savings';

  @override
  String get noItems => 'No items';

  @override
  String get recentlyDeletedItems => 'Recently Deleted Items';

  @override
  String get categoryLabel => 'Category';

  @override
  String get payoffLabel => 'Payoff';

  @override
  String get noMonthlyExpenses => 'No monthly expenses yet.';

  @override
  String get noPayoffExpenses => 'No payoff expenses yet.';

  @override
  String get notificationUpcomingIncomeTitle => 'Upcoming Income';

  @override
  String notificationIncomeDueTomorrow(Object incomeName) {
    return 'Your recurring income \'$incomeName\' is due tomorrow.';
  }

  @override
  String notificationIncomeDueInDays(Object incomeName, int days) {
    return 'Your recurring income \'$incomeName\' is due in $days days.';
  }
}
