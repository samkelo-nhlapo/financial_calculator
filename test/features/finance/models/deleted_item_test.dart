import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:financial_calculator/features/finance/models/category.dart';
import 'package:financial_calculator/features/finance/models/deleted_item.dart';
import 'package:financial_calculator/features/finance/models/expense_item.dart';
import 'package:financial_calculator/features/finance/models/saving_item.dart';
import 'package:financial_calculator/features/finance/models/transaction_item.dart';

void main() {
  group('DeletedItem Model', () {
    // We'll create some sample items to use in our tests.
    final sampleIncome = TransactionItem(
      id: 'income1',
      name: 'Salary',
      amount: 5000,
      icon: Icons.work,
      createdAt: DateTime(2024, 1, 1),
    );

    final sampleExpense = ExpenseItem(
      id: 'expense1',
      name: 'Rent',
      monthlyPayment: 1500,
      icon: Icons.house,
      createdAt: DateTime(2024, 2, 1),
    );

    final sampleSaving = SavingItem(
      id: 'saving1',
      name: 'Vacation',
      monthlyContribution: 200,
      icon: Icons.beach_access,
      createdAt: DateTime(2024, 3, 1),
    );

    // This test handles the most complex case: serializing and deserializing
    // a DeletedItem that contains another complex item (an ExpenseItem).
    test('should correctly perform toJson and fromJson round-trip for an Expense', () {
      // 1. ARRANGE: Create a DeletedItem wrapping the sample expense.
      final originalDeletedItem = DeletedItem(
        item: sampleExpense,
        category: Category.expense,
        deletedAt: DateTime(2024, 11, 8),
      );

      // 2. ACT: Convert the model to JSON, then immediately back to a model.
      final json = originalDeletedItem.toJson();
      final newDeletedItem = DeletedItem.fromJson(json);

      // 3. ASSERT:
      // The outer properties of the DeletedItem should match.
      expect(newDeletedItem.category, originalDeletedItem.category);
      expect(newDeletedItem.deletedAt, originalDeletedItem.deletedAt);

      // Crucially, check that the nested item was reconstructed as the correct type.
      expect(newDeletedItem.item, isA<ExpenseItem>());

      // Cast the item to check its inner properties.
      final reconstructedExpense = newDeletedItem.item as ExpenseItem;
      expect(reconstructedExpense.id, sampleExpense.id);
      expect(reconstructedExpense.name, sampleExpense.name);
      expect(reconstructedExpense.monthlyPayment, sampleExpense.monthlyPayment);
      expect(reconstructedExpense.createdAt, sampleExpense.createdAt);
    });

    test('should correctly perform round-trip for an Income item', () {
      // 1. ARRANGE
      final originalDeletedItem = DeletedItem(
        item: sampleIncome,
        category: Category.income,
        deletedAt: DateTime(2024, 11, 9),
      );

      // 2. ACT
      final json = originalDeletedItem.toJson();
      final newDeletedItem = DeletedItem.fromJson(json);

      // 3. ASSERT
      expect(newDeletedItem.category, Category.income);
      expect(newDeletedItem.item, isA<TransactionItem>());
      final reconstructedIncome = newDeletedItem.item as TransactionItem;
      expect(reconstructedIncome.name, 'Salary');
      expect(reconstructedIncome.id, 'income1');
    });

    test('should correctly perform round-trip for a Saving item', () {
      // 1. ARRANGE
      final originalDeletedItem = DeletedItem(
        item: sampleSaving,
        category: Category.saving,
        deletedAt: DateTime(2024, 11, 10),
      );

      // 2. ACT
      final json = originalDeletedItem.toJson();
      final newDeletedItem = DeletedItem.fromJson(json);

      // 3. ASSERT
      expect(newDeletedItem.category, Category.saving);
      expect(newDeletedItem.item, isA<SavingItem>());
      final reconstructedSaving = newDeletedItem.item as SavingItem;
      expect(reconstructedSaving.name, 'Vacation');
      expect(reconstructedSaving.id, 'saving1');
    });
  });
}
