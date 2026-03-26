// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'dart:async' as _i3;

import 'package:financial_calculator/core/services/app_review_service.dart'
    as _i8;
import 'package:financial_calculator/core/services/local_storage_service.dart'
    as _i2;
import 'package:financial_calculator/features/finance/models/deleted_item.dart'
    as _i7;
import 'package:financial_calculator/features/finance/models/expense_item.dart'
    as _i5;
import 'package:financial_calculator/features/finance/models/monthly_history.dart'
    as _i9;
import 'package:financial_calculator/features/finance/models/saving_item.dart'
    as _i6;
import 'package:financial_calculator/features/finance/models/transaction_item.dart'
    as _i4;
import 'package:mockito/mockito.dart' as _i1;

// ignore_for_file: type=lint
// ignore_for_file: avoid_redundant_argument_values
// ignore_for_file: avoid_setters_without_getters
// ignore_for_file: comment_references
// ignore_for_file: deprecated_member_use
// ignore_for_file: deprecated_member_use_from_same_package
// ignore_for_file: implementation_imports
// ignore_for_file: invalid_use_of_visible_for_testing_member
// ignore_for_file: must_be_immutable
// ignore_for_file: prefer_const_constructors
// ignore_for_file: unnecessary_parenthesis
// ignore_for_file: camel_case_types
// ignore_for_file: subtype_of_sealed_class
// ignore_for_file: invalid_use_of_internal_member

class MockLocalStorageService extends _i1.Mock
    implements _i2.LocalStorageService {
  MockLocalStorageService() {
    _i1.throwOnMissingStub(this);
  }

  @override
  _i3.Future<void> saveData({
    required List<_i4.TransactionItem>? incomes,
    required List<_i5.ExpenseItem>? expenses,
    required List<_i6.SavingItem>? savings,
    required List<_i7.DeletedItem>? recentlyDeleted,
  }) =>
      (super.noSuchMethod(
        Invocation.method(
          #saveData,
          [],
          {
            #incomes: incomes,
            #expenses: expenses,
            #savings: savings,
            #recentlyDeleted: recentlyDeleted,
          },
        ),
        returnValue: _i3.Future<void>.value(),
        returnValueForMissingStub: _i3.Future<void>.value(),
      ) as _i3.Future<void>);

  @override
  _i3.Future<Map<String, List<dynamic>>> loadData() => (super.noSuchMethod(
        Invocation.method(
          #loadData,
          [],
        ),
        returnValue: _i3.Future<Map<String, List<dynamic>>>.value(
            <String, List<dynamic>>{}),
      ) as _i3.Future<Map<String, List<dynamic>>>);

  @override
  _i3.Future<List<_i9.MonthlyHistorySnapshot>> loadMonthlyHistorySnapshots() =>
      (super.noSuchMethod(
        Invocation.method(
          #loadMonthlyHistorySnapshots,
          [],
        ),
        returnValue: _i3.Future<List<_i9.MonthlyHistorySnapshot>>.value(
          <_i9.MonthlyHistorySnapshot>[],
        ),
      ) as _i3.Future<List<_i9.MonthlyHistorySnapshot>>);

  @override
  _i3.Future<void> saveMonthlyHistorySnapshots(
          List<_i9.MonthlyHistorySnapshot>? snapshots) =>
      (super.noSuchMethod(
        Invocation.method(
          #saveMonthlyHistorySnapshots,
          [snapshots],
        ),
        returnValue: _i3.Future<void>.value(),
        returnValueForMissingStub: _i3.Future<void>.value(),
      ) as _i3.Future<void>);

  @override
  _i3.Future<DateTime?> loadActiveFinanceMonth() => (super.noSuchMethod(
        Invocation.method(
          #loadActiveFinanceMonth,
          [],
        ),
        returnValue: _i3.Future<DateTime?>.value(),
      ) as _i3.Future<DateTime?>);

  @override
  _i3.Future<void> saveActiveFinanceMonth(DateTime? month) =>
      (super.noSuchMethod(
        Invocation.method(
          #saveActiveFinanceMonth,
          [month],
        ),
        returnValue: _i3.Future<void>.value(),
        returnValueForMissingStub: _i3.Future<void>.value(),
      ) as _i3.Future<void>);
}

class MockAppReviewService extends _i1.Mock implements _i8.AppReviewService {
  MockAppReviewService() {
    _i1.throwOnMissingStub(this);
  }

  @override
  _i3.Future<void> incrementAndRequestReview() => (super.noSuchMethod(
        Invocation.method(
          #incrementAndRequestReview,
          [],
        ),
        returnValue: _i3.Future<void>.value(),
        returnValueForMissingStub: _i3.Future<void>.value(),
      ) as _i3.Future<void>);

  @override
  _i3.Future<void> openStoreListing() => (super.noSuchMethod(
        Invocation.method(
          #openStoreListing,
          [],
        ),
        returnValue: _i3.Future<void>.value(),
        returnValueForMissingStub: _i3.Future<void>.value(),
      ) as _i3.Future<void>);
}
