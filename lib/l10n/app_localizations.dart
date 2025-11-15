import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'package:financial_calculator/core/utils/currency_helper.dart';

abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  static const List<Locale> supportedLocales = <Locale>[
    Locale('en')
  ];

  // Gets the currency symbol based in device local
  String get currencySymbol {
    return CurrencyHelper.getCurrencySymbol(localeName);
  }

  // Formats an amount with the appropriate currency symbol and formatting
  String formatCurrency(double amount){
    return CurrencyHelper.formatAmount(amount, localeName);
  }

  static String get deviceLocalString{
    return ui.PlatformDispatcher.instance.locale.toString();
  }

  String get financialSummary;

  String get dataBackupWarning;

  String get shareSummary;

  String get deletionHistory;

  String get income;

  String get expenses;

  String get savings;

  String get disposableIncome;

  String get itemDeleted;

  String get undo;

  String get couldNotSaveData;

  String get failedToLoadData;

  String get retry;

  String get addIncome;

  String get editIncome;

  String get name;

  String get amount;

  String get errorEnterName;

  String get errorEnterAmount;

  String get errorInvalidNumber;

  String get errorAmountPositive;

  String get cancel;

  String get save;

  String get addExpense;

  String get editExpense;

  String get payoffExpense;

  String get totalAmount;

  String get monthlyPayment;

  String get monthlyCost;

  String get errorEnterTotal;

  String get addSavingPlan;

  String get editSavingPlan;

  String get savingType;

  String get goal;

  String get period;

  String get monthlyContribution;

  String get errorEnterContribution;

  String get errorContributionPositive;

  String get savingGoalAmount;

  String get errorEnterGoal;

  String get errorGoalPositive;

  String get periodInMonths;

  String get errorEnterPeriod;

  String get errorPeriodPositive;

  String get permanentDelete;

  String get history;

  String get noDeletedItems;

  String get deletedOn;

  String get shareFailed;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  switch (locale.languageCode) {
    case 'en': return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
