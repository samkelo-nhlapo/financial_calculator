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
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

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
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en')
  ];

  /// The title of the financial summary screen.
  ///
  /// In en, this message translates to:
  /// **'Financial Summary'**
  String get financialSummary;

  /// A warning message about local data backup.
  ///
  /// In en, this message translates to:
  /// **'This app stores data locally. Remember to back up your data.'**
  String get dataBackupWarning;

  /// The label for the share summary action.
  ///
  /// In en, this message translates to:
  /// **'Share Summary'**
  String get shareSummary;

  /// The title of the deletion history screen.
  ///
  /// In en, this message translates to:
  /// **'Deletion History'**
  String get deletionHistory;

  /// The label for the income category.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get income;

  /// The label for the expenses category.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get expenses;

  /// The label for the savings category.
  ///
  /// In en, this message translates to:
  /// **'Savings'**
  String get savings;

  /// The label for the disposable income.
  ///
  /// In en, this message translates to:
  /// **'Disposable Income'**
  String get disposableIncome;

  /// A message indicating that an item has been deleted.
  ///
  /// In en, this message translates to:
  /// **'Item Deleted'**
  String get itemDeleted;

  /// The label for the undo action.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// An error message indicating that data could not be saved.
  ///
  /// In en, this message translates to:
  /// **'Could not save data.'**
  String get couldNotSaveData;

  /// An error message indicating that data could not be loaded.
  ///
  /// In en, this message translates to:
  /// **'Failed to load data. Please check storage and try again.'**
  String get failedToLoadData;

  /// The label for the retry action.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// The title for the add income dialog.
  ///
  /// In en, this message translates to:
  /// **'Add Income'**
  String get addIncome;

  /// The title for the edit income dialog.
  ///
  /// In en, this message translates to:
  /// **'Edit Income'**
  String get editIncome;

  /// The label for a name input field.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// The label for an amount input field.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amount;

  /// An error message for a missing name.
  ///
  /// In en, this message translates to:
  /// **'Please enter a name.'**
  String get errorEnterName;

  /// An error message for a missing amount.
  ///
  /// In en, this message translates to:
  /// **'Please enter an amount.'**
  String get errorEnterAmount;

  /// An error message for an invalid number.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid number.'**
  String get errorInvalidNumber;

  /// An error message for a non-positive amount.
  ///
  /// In en, this message translates to:
  /// **'Amount must be positive.'**
  String get errorAmountPositive;

  /// The label for the cancel button.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// The label for the save button.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// The title for the add expense dialog.
  ///
  /// In en, this message translates to:
  /// **'Add Expense'**
  String get addExpense;

  /// The title for the edit expense dialog.
  ///
  /// In en, this message translates to:
  /// **'Edit Expense'**
  String get editExpense;

  /// The label for the payoff expense switch.
  ///
  /// In en, this message translates to:
  /// **'Is this a payoff expense?'**
  String get payoffExpense;

  /// The label for the total amount input field.
  ///
  /// In en, this message translates to:
  /// **'Total Amount'**
  String get totalAmount;

  /// The label for the monthly payment input field.
  ///
  /// In en, this message translates to:
  /// **'Monthly Payment'**
  String get monthlyPayment;

  /// The label for the monthly cost input field.
  ///
  /// In en, this message translates to:
  /// **'Monthly Cost'**
  String get monthlyCost;

  /// An error message for a missing total amount.
  ///
  /// In en, this message translates to:
  /// **'Please enter a total amount.'**
  String get errorEnterTotal;

  /// The title for the add saving plan dialog.
  ///
  /// In en, this message translates to:
  /// **'Add Saving Plan'**
  String get addSavingPlan;

  /// The title for the edit saving plan dialog.
  ///
  /// In en, this message translates to:
  /// **'Edit Saving Plan'**
  String get editSavingPlan;

  /// The label for the saving type input field.
  ///
  /// In en, this message translates to:
  /// **'Saving Type'**
  String get savingType;

  /// The label for the goal saving type.
  ///
  /// In en, this message translates to:
  /// **'Goal'**
  String get goal;

  /// The label for the period saving type.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get period;

  /// The label for the monthly contribution input field.
  ///
  /// In en, this message translates to:
  /// **'Monthly Contribution'**
  String get monthlyContribution;

  /// An error message for a missing contribution amount.
  ///
  /// In en, this message translates to:
  /// **'Please enter a contribution amount.'**
  String get errorEnterContribution;

  /// An error message for a non-positive contribution amount.
  ///
  /// In en, this message translates to:
  /// **'Contribution must be positive.'**
  String get errorContributionPositive;

  /// The label for the saving goal amount input field.
  ///
  /// In en, this message translates to:
  /// **'Saving Goal Amount'**
  String get savingGoalAmount;

  /// An error message for a missing goal amount.
  ///
  /// In en, this message translates to:
  /// **'Please enter a goal amount.'**
  String get errorEnterGoal;

  /// An error message for a non-positive goal amount.
  ///
  /// In en, this message translates to:
  /// **'Goal amount must be positive.'**
  String get errorGoalPositive;

  /// The label for the period in months input field.
  ///
  /// In en, this message translates to:
  /// **'Period (in months)'**
  String get periodInMonths;

  /// An error message for a missing period.
  ///
  /// In en, this message translates to:
  /// **'Please enter a period.'**
  String get errorEnterPeriod;

  /// An error message for a non-positive period.
  ///
  /// In en, this message translates to:
  /// **'Period must be positive.'**
  String get errorPeriodPositive;

  /// The label for the permanent delete action.
  ///
  /// In en, this message translates to:
  /// **'Delete Permanently'**
  String get permanentDelete;

  /// The title for the history screen.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get history;

  /// A message indicating that there are no deleted items.
  ///
  /// In en, this message translates to:
  /// **'No recently deleted items.'**
  String get noDeletedItems;

  /// A label indicating when an item was deleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted on'**
  String get deletedOn;

  /// An error message indicating that sharing failed.
  ///
  /// In en, this message translates to:
  /// **'Could not share summary.'**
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


  // Lookup logic when only language code is specified.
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
