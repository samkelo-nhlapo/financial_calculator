// lib/l10n/app_localizations.dart

import 'package:flutter/material.dart';

class AppLocalizations {
  AppLocalizations(this.locale);

  final Locale locale;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  // ... (all the string maps and getters remain the same) ...
  static const Map<String, Map<String, String>> _localizedValues = {
    'en': {
      'financialSummary': 'Financial Summary',
      'disposableIncome': 'Disposable Income',
      'income': 'Income',
      'expenses': 'Expenses',
      'savings': 'Savings',
      'addIncome': 'Add Income',
      'editIncome': 'Edit Income',
      'addExpense': 'Add Expense',
      'editExpense': 'Edit Expense',
      'addSavingPlan': 'Add Saving Plan',
      'editSavingPlan': 'Edit Saving Plan',
      'name': 'Name',
      'amount': 'Amount',
      'totalAmount': 'Total Amount',
      'monthlyCost': 'Monthly Cost',
      'monthlyPayment': 'Monthly Payment',
      'monthlyContribution': 'Monthly Contribution',
      'savingGoalAmount': 'Saving Goal Amount',
      'periodInMonths': 'Period (in months)',
      'payoffExpense': 'Payoff Expense?',
      'savingType': 'Saving Type',
      'goal': 'Goal',
      'period': 'Period',
      'cancel': 'Cancel',
      'save': 'Save',
      'retry': 'Retry',
      'undo': 'UNDO',
      'itemDeleted': 'Item deleted',
      'deletionHistory': 'Deletion History',
      'noDeletedItems': 'No recently deleted items.',
      'restoreItem': 'Restore Item',
      'deletePermanently': 'Delete Permanently',
      'shareSummary': 'Share Summary',
      'toggleTheme': 'Toggle Theme',
      'dataBackupWarning': 'Data is stored locally on this device.',
      'failedToLoadData': 'Failed to load your data. Please try again.',
      'couldNotSaveData': 'Could not save data. Changes may be lost.',
      // MANUAL FIX 1: Add the new string to the map here.
      'shareFailed': 'Could not open the share dialog.',

      // Validation Messages
      'errorEnterName': 'Please enter a name',
      'errorEnterAmount': 'Please enter an amount',
      'errorEnterContribution': 'Enter a contribution',
      'errorEnterTotal': 'Enter a total',
      'errorEnterGoal': 'Enter a valid goal',
      'errorEnterPeriod': 'Enter a valid period',
      'errorInvalidNumber': 'Please enter a valid number',
      'errorAmountPositive': 'Amount must be positive',
      'errorContributionPositive': 'Contribution must be positive',
      'errorGoalPositive': 'Goal must be positive',
      'errorPeriodPositive': 'Period must be positive',
    },
  };

  String _getString(String key) {
    return _localizedValues[locale.languageCode]![key] ?? key;
  }

  // --- Getters for all app strings ---
  String get financialSummary => _getString('financialSummary');
  String get disposableIncome => _getString('disposableIncome');
  String get income => _getString('income');
  String get expenses => _getString('expenses');
  String get savings => _getString('savings');
  String get addIncome => _getString('addIncome');
  String get editIncome => _getString('editIncome');
  String get addExpense => _getString('addExpense');
  String get editExpense => _getString('editExpense');
  String get addSavingPlan => _getString('addSavingPlan');
  String get editSavingPlan => _getString('editSavingPlan');
  String get name => _getString('name');
  String get amount => _getString('amount');
  String get totalAmount => _getString('totalAmount');
  String get monthlyCost => _getString('monthlyCost');
  String get monthlyPayment => _getString('monthlyPayment');
  String get monthlyContribution => _getString('monthlyContribution');
  String get savingGoalAmount => _getString('savingGoalAmount');
  String get periodInMonths => _getString('periodInMonths');
  String get payoffExpense => _getString('payoffExpense');
  String get savingType => _getString('savingType');
  String get goal => _getString('goal');
  String get period => _getString('period');
  String get cancel => _getString('cancel');
  String get save => _getString('save');
  String get retry => _getString('retry');
  String get undo => _getString('undo');
  String get itemDeleted => _getString('itemDeleted');
  String get deletionHistory => _getString('deletionHistory');
  String get noDeletedItems => _getString('noDeletedItems');
  String get restoreItem => _getString('restoreItem');
  String get deletePermanently => _getString('deletePermanently');
  String get shareSummary => _getString('shareSummary');
  String get toggleTheme => _getString('toggleTheme');
  String get dataBackupWarning => _getString('dataBackupWarning');
  String get failedToLoadData => _getString('failedToLoadData');
  String get couldNotSaveData => _getString('couldNotSaveData');
  // MANUAL FIX 2: Add the public getter for the new string here.
  String get shareFailed => _getString('shareFailed');

  String get errorEnterName => _getString('errorEnterName');
  String get errorEnterAmount => _getString('errorEnterAmount');
  String get errorEnterContribution => _getString('errorEnterContribution');
  String get errorEnterTotal => _getString('errorEnterTotal');
  String get errorEnterGoal => _getString('errorEnterGoal');
  String get errorEnterPeriod => _getString('errorEnterPeriod');
  String get errorInvalidNumber => _getString('errorInvalidNumber');
  String get errorAmountPositive => _getString('errorAmountPositive');
  String get errorContributionPositive => _getString('errorContributionPositive');
  String get errorGoalPositive => _getString('errorGoalPositive');
  String get errorPeriodPositive => _getString('errorPeriodPositive');
}

// FIX: Renamed class to make it public
class AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return ['en'].contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) {
    return Future.value(AppLocalizations(locale));
  }

  @override
  bool shouldReload(AppLocalizationsDelegate old) => false;
}
