// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'dart:async' as _i10;
import 'dart:collection' as _i4;
import 'dart:ui' as _i11;

import 'package:financial_calculator/core/services/app_review_service.dart'
    as _i3;
import 'package:financial_calculator/core/services/local_storage_service.dart'
    as _i2;
import 'package:financial_calculator/features/finance/models/deleted_item.dart'
    as _i9;
import 'package:financial_calculator/features/finance/models/expense_item.dart'
    as _i7;
import 'package:financial_calculator/features/finance/models/financial_model.dart'
    as _i5;
import 'package:financial_calculator/features/finance/models/saving_item.dart'
    as _i8;
import 'package:financial_calculator/features/finance/models/transaction_item.dart'
    as _i6;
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

class _FakeLocalStorageService_0 extends _i1.SmartFake
    implements _i2.LocalStorageService {
  _FakeLocalStorageService_0(
    Object parent,
    Invocation parentInvocation,
  ) : super(
          parent,
          parentInvocation,
        );
}

class _FakeAppReviewService_1 extends _i1.SmartFake
    implements _i3.AppReviewService {
  _FakeAppReviewService_1(
    Object parent,
    Invocation parentInvocation,
  ) : super(
          parent,
          parentInvocation,
        );
}

class _FakeUnmodifiableListView_2<E> extends _i1.SmartFake
    implements _i4.UnmodifiableListView<E> {
  _FakeUnmodifiableListView_2(
    Object parent,
    Invocation parentInvocation,
  ) : super(
          parent,
          parentInvocation,
        );
}

class MockFinanceModel extends _i1.Mock implements _i5.FinanceModel {
  MockFinanceModel() {
    _i1.throwOnMissingStub(this);
  }

  @override
  _i2.LocalStorageService get storageService => (super.noSuchMethod(
        Invocation.getter(#storageService),
        returnValue: _FakeLocalStorageService_0(
          this,
          Invocation.getter(#storageService),
        ),
      ) as _i2.LocalStorageService);

  @override
  _i3.AppReviewService get reviewService => (super.noSuchMethod(
        Invocation.getter(#reviewService),
        returnValue: _FakeAppReviewService_1(
          this,
          Invocation.getter(#reviewService),
        ),
      ) as _i3.AppReviewService);

  @override
  bool get isLoading => (super.noSuchMethod(
        Invocation.getter(#isLoading),
        returnValue: false,
      ) as bool);

  @override
  _i4.UnmodifiableListView<_i6.TransactionItem> get incomes =>
      (super.noSuchMethod(
        Invocation.getter(#incomes),
        returnValue: _FakeUnmodifiableListView_2<_i6.TransactionItem>(
          this,
          Invocation.getter(#incomes),
        ),
      ) as _i4.UnmodifiableListView<_i6.TransactionItem>);

  @override
  _i4.UnmodifiableListView<_i7.ExpenseItem> get expenses => (super.noSuchMethod(
        Invocation.getter(#expenses),
        returnValue: _FakeUnmodifiableListView_2<_i7.ExpenseItem>(
          this,
          Invocation.getter(#expenses),
        ),
      ) as _i4.UnmodifiableListView<_i7.ExpenseItem>);

  @override
  _i4.UnmodifiableListView<_i8.SavingItem> get savings => (super.noSuchMethod(
        Invocation.getter(#savings),
        returnValue: _FakeUnmodifiableListView_2<_i8.SavingItem>(
          this,
          Invocation.getter(#savings),
        ),
      ) as _i4.UnmodifiableListView<_i8.SavingItem>);

  @override
  _i4.UnmodifiableListView<_i9.DeletedItem> get deletedItems =>
      (super.noSuchMethod(
        Invocation.getter(#deletedItems),
        returnValue: _FakeUnmodifiableListView_2<_i9.DeletedItem>(
          this,
          Invocation.getter(#deletedItems),
        ),
      ) as _i4.UnmodifiableListView<_i9.DeletedItem>);

  @override
  bool get hasListeners => (super.noSuchMethod(
        Invocation.getter(#hasListeners),
        returnValue: false,
      ) as bool);

  @override
  _i10.Future<void> loadAllData() => (super.noSuchMethod(
        Invocation.method(
          #loadAllData,
          [],
        ),
        returnValue: _i10.Future<void>.value(),
        returnValueForMissingStub: _i10.Future<void>.value(),
      ) as _i10.Future<void>);

  @override
  _i10.Future<void> addIncome(_i6.TransactionItem? item) => (super.noSuchMethod(
        Invocation.method(
          #addIncome,
          [item],
        ),
        returnValue: _i10.Future<void>.value(),
        returnValueForMissingStub: _i10.Future<void>.value(),
      ) as _i10.Future<void>);

  @override
  _i10.Future<void> addExpense(_i7.ExpenseItem? item) => (super.noSuchMethod(
        Invocation.method(
          #addExpense,
          [item],
        ),
        returnValue: _i10.Future<void>.value(),
        returnValueForMissingStub: _i10.Future<void>.value(),
      ) as _i10.Future<void>);

  @override
  _i10.Future<void> addSaving(_i8.SavingItem? item) => (super.noSuchMethod(
        Invocation.method(
          #addSaving,
          [item],
        ),
        returnValue: _i10.Future<void>.value(),
        returnValueForMissingStub: _i10.Future<void>.value(),
      ) as _i10.Future<void>);

  @override
  _i10.Future<void> deleteIncome(_i6.TransactionItem? item) =>
      (super.noSuchMethod(
        Invocation.method(
          #deleteIncome,
          [item],
        ),
        returnValue: _i10.Future<void>.value(),
        returnValueForMissingStub: _i10.Future<void>.value(),
      ) as _i10.Future<void>);

  @override
  _i10.Future<void> deleteExpense(_i7.ExpenseItem? item) => (super.noSuchMethod(
        Invocation.method(
          #deleteExpense,
          [item],
        ),
        returnValue: _i10.Future<void>.value(),
        returnValueForMissingStub: _i10.Future<void>.value(),
      ) as _i10.Future<void>);

  @override
  _i10.Future<void> deleteSaving(_i8.SavingItem? item) => (super.noSuchMethod(
        Invocation.method(
          #deleteSaving,
          [item],
        ),
        returnValue: _i10.Future<void>.value(),
        returnValueForMissingStub: _i10.Future<void>.value(),
      ) as _i10.Future<void>);

  @override
  _i10.Future<void> restoreItem(_i9.DeletedItem? deletedItem) =>
      (super.noSuchMethod(
        Invocation.method(
          #restoreItem,
          [deletedItem],
        ),
        returnValue: _i10.Future<void>.value(),
        returnValueForMissingStub: _i10.Future<void>.value(),
      ) as _i10.Future<void>);

  @override
  void addListener(_i11.VoidCallback? listener) => super.noSuchMethod(
        Invocation.method(
          #addListener,
          [listener],
        ),
        returnValueForMissingStub: null,
      );

  @override
  void removeListener(_i11.VoidCallback? listener) => super.noSuchMethod(
        Invocation.method(
          #removeListener,
          [listener],
        ),
        returnValueForMissingStub: null,
      );

  @override
  void dispose() => super.noSuchMethod(
        Invocation.method(
          #dispose,
          [],
        ),
        returnValueForMissingStub: null,
      );

  @override
  void notifyListeners() => super.noSuchMethod(
        Invocation.method(
          #notifyListeners,
          [],
        ),
        returnValueForMissingStub: null,
      );
}
